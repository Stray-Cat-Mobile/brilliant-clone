import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createSyncServer } from "../src/server.js";
import { InMemorySyncStore, MongoSyncStore } from "../src/store.js";
import { mergeStreakStats, mergeUserSyncRecord } from "../src/merge.js";

async function startTestServer(apiKey = "") {
  const store = new InMemorySyncStore();
  const server = createSyncServer({ store, apiKey });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const addr = server.address();
  const baseUrl = `http://127.0.0.1:${addr.port}`;
  return { server, store, baseUrl };
}

test("mergeUserSyncRecord merges XP, completed nodes, subjectStats, and streaks without data loss", () => {
  const existing = {
    syncUserId: "meo-sakura-01",
    deviceId: "ios-a",
    user: { firstName: "Mèo A", totalXP: 120, hasUnlockedLeagues: true, xpNeededToJoinLeagues: 0 },
    streakStats: {
      currentStreakLength: 3,
      longestStreakDays: 5,
      historicLongestStreakDays: 5,
      problemsAttemptedToday: 4,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: false,
      recentDays: [{ id: "d1", shortLabel: "T2", completed: true, isFreezeUsed: false, isToday: false }],
    },
    completedLessonsCount: 2,
    completedNodeKeys: ["toan-tu-duy-nhanh/logic-so-hoc/can-bang-an-so"],
    courseProgress: {
      "toan-tu-duy-nhanh": { percentComplete: 0.25, completedNodeSlugs: ["can-bang-an-so"] },
    },
    subjectStats: {
      "Toán học": { correctCount: 4, totalAnswered: 5 },
      "Vật lý": { correctCount: 1, totalAnswered: 2 },
    },
    bestCombo: 4,
    clientUpdatedAt: "2026-12-12T10:00:00.000Z",
    revision: 1,
  };

  const incoming = {
    syncUserId: "meo-sakura-01",
    deviceId: "ios-b",
    user: { firstName: "Mèo Sakura", totalXP: 80, hasUnlockedLeagues: false, xpNeededToJoinLeagues: 10 },
    streakStats: {
      currentStreakLength: 4,
      longestStreakDays: 4,
      historicLongestStreakDays: 6,
      problemsAttemptedToday: 8,
      numAvailableStreakCharges: 2,
      canIncreaseStreak: true,
      recentDays: [
        { id: "d1", shortLabel: "T2", completed: false, isFreezeUsed: false, isToday: false },
        { id: "d2", shortLabel: "T3", completed: true, isFreezeUsed: false, isToday: true },
      ],
    },
    completedLessonsCount: 3,
    completedNodeKeys: ["vat-ly-vui/co-hoc/chuyen-dong-thang"],
    courseProgress: {
      "vat-ly-vui": { percentComplete: 0.5, completedNodeSlugs: ["chuyen-dong-thang"] },
    },
    subjectStats: {
      "Toán học": { correctCount: 2, totalAnswered: 3 },
      "Hoá học": { correctCount: 3, totalAnswered: 3 },
    },
    bestCombo: 6,
    clientUpdatedAt: "2026-12-12T12:00:00.000Z",
  };

  const merged = mergeUserSyncRecord(existing, incoming, "2026-12-12T12:01:00.000Z");

  assert.equal(merged.user.firstName, "Mèo Sakura"); // newer clientUpdatedAt wins profile
  assert.equal(merged.user.totalXP, 120); // max XP preserved
  assert.equal(merged.bestCombo, 6);
  assert.equal(merged.completedLessonsCount, 3);
  assert.deepEqual(merged.completedNodeKeys, [
    "toan-tu-duy-nhanh/logic-so-hoc/can-bang-an-so",
    "vat-ly-vui/co-hoc/chuyen-dong-thang",
  ]);
  assert.equal(merged.streakStats.currentStreakLength, 4);
  assert.equal(merged.streakStats.historicLongestStreakDays, 6);
  assert.equal(merged.streakStats.recentDays[0].completed, true);
  assert.equal(merged.streakStats.recentDays[1].completed, true);
  assert.deepEqual(merged.subjectStats["Toán học"], { correctCount: 4, totalAnswered: 5 });
  assert.deepEqual(merged.subjectStats["Hoá học"], { correctCount: 3, totalAnswered: 3 });
  assert.equal(merged.revision, 2);
});

test("HTTP API syncs lessons and user progress end-to-end with optional API key", async (t) => {
  const { server, baseUrl } = await startTestServer("secret-neko-key");
  t.after(() => server.close());

  // 1. Health check does not leak auth failure
  const healthRes = await fetch(`${baseUrl}/health`);
  assert.equal(healthRes.status, 200);
  const healthJson = await healthRes.json();
  assert.equal(healthJson.ok, true);

  // 2. Unauthorized sync fails
  const unauthRes = await fetch(`${baseUrl}/api/v1/lessons/sync`);
  assert.equal(unauthRes.status, 401);

  const authHeaders = {
    "Content-Type": "application/json",
    Authorization: "Bearer secret-neko-key",
  };

  // 3. Seed courses
  const seedRes = await fetch(`${baseUrl}/api/v1/lessons/sync`, {
    method: "POST",
    headers: authHeaders,
    body: JSON.stringify({
      courses: [
        {
          id: "course-toan",
          slug: "toan-tu-duy-nhanh",
          title: "Toán Tư Duy Nhanh",
          category: "Toán học",
          chapters: [{ id: "ch1", number: 1, slug: "ch1", title: "Logic", description: "", nodes: [] }],
        },
      ],
    }),
  });
  assert.equal(seedRes.status, 200);
  const seedJson = await seedRes.json();
  assert.equal(seedJson.totalCourses, 1);

  // 4. Pull courses
  const pullRes = await fetch(`${baseUrl}/api/v1/lessons/sync`, { headers: authHeaders });
  assert.equal(pullRes.status, 200);
  const pullJson = await pullRes.json();
  assert.equal(pullJson.courses.length, 1);
  assert.equal(pullJson.courses[0].slug, "toan-tu-duy-nhanh");

  // 5. User sync missing -> 404
  const missingUser = await fetch(`${baseUrl}/api/v1/users/user-123/sync`, { headers: authHeaders });
  assert.equal(missingUser.status, 404);

  // 6. PUT user sync -> merges and persists
  const putRes = await fetch(`${baseUrl}/api/v1/users/user-123/sync`, {
    method: "PUT",
    headers: authHeaders,
    body: JSON.stringify({
      deviceId: "iphone-xs-max",
      user: { firstName: "Mèo Con", totalXP: 250 },
      completedLessonsCount: 4,
      completedNodeKeys: ["toan-tu-duy-nhanh/ch1/node-1"],
      bestCombo: 5,
      clientUpdatedAt: "2026-12-12T14:00:00.000Z",
    }),
  });
  assert.equal(putRes.status, 200);
  const putJson = await putRes.json();
  assert.equal(putJson.record.user.totalXP, 250);
  assert.equal(putJson.record.revision, 1);

  // 7. GET user sync -> returns persisted state
  const getRes = await fetch(`${baseUrl}/api/v1/users/user-123/sync`, { headers: authHeaders });
  assert.equal(getRes.status, 200);
  const getJson = await getRes.json();
  assert.equal(getJson.found, true);
  assert.equal(getJson.record.bestCombo, 5);

  // 8. DELETE user sync -> removes user record
  const delRes = await fetch(`${baseUrl}/api/v1/users/user-123/sync`, {
    method: "DELETE",
    headers: authHeaders,
  });
  assert.equal(delRes.status, 200);
  const afterDel = await fetch(`${baseUrl}/api/v1/users/user-123/sync`, { headers: authHeaders });
  assert.equal(afterDel.status, 404);
});

test("Gemini AI explain and generate-quiz routes work with mocked Gemini fetcher", async (t) => {
  const store = new InMemorySyncStore();
  const mockFetcher = async (url, init) => {
    const body = JSON.parse(init.body);
    const isJson = body.generationConfig?.responseMimeType === "application/json";
    const text = isJson
      ? JSON.stringify([
          {
            id: "ai-q1",
            title: "Phép nhân nhanh",
            prompt: "12 x 15 bằng bao nhiêu?",
            visualDiagramText: null,
            hint: "Tách 15 = 10 + 5",
            explanation: "12 x 10 + 12 x 5 = 120 + 60 = 180.",
            options: [
              { id: "a", text: "160", isCorrect: false },
              { id: "b", text: "180", isCorrect: true },
              { id: "c", text: "175", isCorrect: false },
              { id: "d", text: "190", isCorrect: false },
            ],
          },
        ])
      : "Meo~ Bạn lấy 12 x 10 = 120 rồi cộng thêm 12 x 5 = 60 nhé!";
    return {
      ok: true,
      status: 200,
      json: async () => ({
        candidates: [{ content: { parts: [{ text }] } }],
      }),
    };
  };

  const server = createSyncServer({
    store,
    geminiApiKey: "mock-gemini-key",
    geminiModel: "gemini-2.5-flash",
    geminiFetcher: mockFetcher,
  });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());

  const addr = server.address();
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  const explainRes = await fetch(`${baseUrl}/api/v1/ai/explain`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      subject: "Toán học",
      title: "Nhân nhẩm",
      prompt: "12 x 15 = ?",
      correctAnswer: "180",
    }),
  });
  assert.equal(explainRes.status, 200);
  const explainJson = await explainRes.json();
  assert.equal(explainJson.ok, true);
  assert.match(explainJson.answer, /180|120/);

  const quizRes = await fetch(`${baseUrl}/api/v1/ai/generate-quiz`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ subject: "Toán học", count: 1 }),
  });
  assert.equal(quizRes.status, 200);
  const quizJson = await quizRes.json();
  assert.equal(quizJson.ok, true);
  assert.equal(quizJson.steps.length, 1);
  assert.equal(quizJson.steps[0].options.filter((o) => o.isCorrect).length, 1);
});

test("Server strips markdown fences, enforces AI rate limits, and whitelists user fields", async (t) => {
  const store = new InMemorySyncStore();
  let mode = "fenced";
  const mockFetcher = async () => {
    const text =
      mode === "fenced"
        ? "```json\n" +
          JSON.stringify([
            {
              id: "ai-f1",
              title: "[Lý] Vận tốc",
              prompt: "Đi 60 km trong 2 giờ, vận tốc là?",
              hint: "v = s / t",
              explanation: "60 / 2 = 30 km/h.",
              options: [
                { id: "a", text: "20 km/h", isCorrect: false },
                { id: "b", text: "30 km/h", isCorrect: true },
              ],
            },
          ]) +
          "\n```"
        : "not json at all";
    return {
      ok: true,
      status: 200,
      json: async () => ({ candidates: [{ content: { parts: [{ text }] } }] }),
    };
  };

  const server = createSyncServer({
    store,
    geminiApiKey: "mock-key",
    geminiFetcher: mockFetcher,
    aiRateLimitPerMin: 2,
  });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());

  const baseUrl = `http://127.0.0.1:${server.address().port}`;

  // 1. Markdown-fenced JSON succeeds
  const res1 = await fetch(`${baseUrl}/api/v1/ai/generate-quiz`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ subject: "Vật lý", count: 1 }),
  });
  assert.equal(res1.status, 200);
  const json1 = await res1.json();
  assert.equal(json1.steps[0].id, "ai-f1");

  // 2. Malformed Gemini JSON returns 502 instead of crashing with 500
  mode = "invalid";
  const res2 = await fetch(`${baseUrl}/api/v1/ai/generate-quiz`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ subject: "Vật lý", count: 1 }),
  });
  assert.equal(res2.status, 502);

  // 3. 3rd AI call within 1 minute hits 429 rate limit
  const res3 = await fetch(`${baseUrl}/api/v1/ai/generate-quiz`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ subject: "Vật lý", count: 1 }),
  });
  assert.equal(res3.status, 429);

  // 4. Unexpected user keys are stripped by mergeUserSyncRecord whitelist
  const merged = mergeUserSyncRecord(null, {
    syncUserId: "u-safe",
    user: { firstName: "Mèo", totalXP: 10, injectedAdminFlag: true, $where: "bad" },
  });
  assert.equal(merged.user.firstName, "Mèo");
  assert.equal(merged.user.injectedAdminFlag, undefined);
  assert.equal(merged.user.$where, undefined);
});

test("Quiz normalizer fills missing non-optional fields and mergeStreakStats preserves day-2 rollover", async (t) => {
  const store = new InMemorySyncStore();
  const mockFetcher = async () => ({
    ok: true,
    status: 200,
    json: async () => ({
      candidates: [
        {
          content: {
            parts: [
              {
                text: JSON.stringify([
                  {
                    prompt: "2 + 2 = ?",
                    hint: null,
                    options: [{ text: "3" }, { text: "4", isCorrect: true }],
                  },
                ]),
              },
            ],
          },
        },
      ],
    }),
  });

  const server = createSyncServer({
    store,
    geminiApiKey: "mock-key",
    geminiFetcher: mockFetcher,
  });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());

  const baseUrl = `http://127.0.0.1:${server.address().port}`;
  const res = await fetch(`${baseUrl}/api/v1/ai/generate-quiz`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ subject: "Toán học", count: 1 }),
  });
  assert.equal(res.status, 200);
  const data = await res.json();
  const step = data.steps[0];
  assert.equal(typeof step.id, "string");
  assert.equal(typeof step.title, "string");
  assert.equal(typeof step.hint, "string");
  assert.equal(typeof step.explanation, "string");
  assert.equal(step.options[0].id, "opt-1-1");
  assert.equal(step.options[0].isCorrect, false);
  assert.equal(step.options[1].isCorrect, true);

  // Rollover merge check across week boundary
  const merged = mergeUserSyncRecord(
    {
      syncUserId: "u-roll",
      user: { totalXP: 50 },
      streakStats: {
        currentStreakLength: 3,
        longestStreakDays: 3,
        historicLongestStreakDays: 3,
        canIncreaseStreak: false,
        problemsAttemptedToday: 8,
        numAvailableStreakCharges: 1,
        lastLessonDay: "2026-12-13",
        lastRolloverDay: "2026-12-13",
        recentDays: [{ id: "sun", shortLabel: "CN", completed: true, isFreezeUsed: false, isToday: true }],
      },
      clientUpdatedAt: "2026-12-13T10:00:00.000Z",
      revision: 1,
    },
    {
      syncUserId: "u-roll",
      user: { totalXP: 50 },
      streakStats: {
        currentStreakLength: 0,
        longestStreakDays: 3,
        historicLongestStreakDays: 3,
        canIncreaseStreak: true,
        problemsAttemptedToday: 0,
        numAvailableStreakCharges: 0,
        lastLessonDay: "2026-12-12",
        lastRolloverDay: "2026-12-16",
        recentDays: [{ id: "sun", shortLabel: "CN", completed: false, isFreezeUsed: false, isToday: false }],
      },
      clientUpdatedAt: "2026-12-16T08:00:00.000Z",
    }
  );
  assert.equal(merged.streakStats.canIncreaseStreak, true);
  assert.equal(merged.streakStats.problemsAttemptedToday, 0);
  assert.equal(merged.streakStats.currentStreakLength, 0);
  assert.equal(merged.streakStats.recentDays[0].completed, false);
});

test("MongoSyncStore.upsertUserSync retries stale revision conflicts and returns 409 on persistent E11000", async () => {
  const store = new MongoSyncStore({ uri: "mongodb://unused", dbName: "test" });
  let reads = 0;
  let updates = 0;
  const insertedLogs = [];

  store.db = {
    collection(name) {
      if (name === "sync_logs") {
        return {
          insertOne: async (doc) => insertedLogs.push(doc),
        };
      }
      return {
        findOne: async () => {
          reads += 1;
          // Attempt 1 sees rev 1, attempt 2 sees rev 2
          return {
            syncUserId: "u-lock",
            user: { totalXP: reads === 1 ? 10 : 50 },
            revision: reads,
            clientUpdatedAt: "2026-12-17T00:00:00.000Z",
          };
        },
        updateOne: async (filter) => {
          updates += 1;
          if (filter.revision === 1) {
            return { matchedCount: 0, upsertedCount: 0 }; // simulate concurrent bump
          }
          return { matchedCount: 1, upsertedCount: 0 };
        },
      };
    },
  };

  const merged = await store.upsertUserSync("u-lock", {
    user: { totalXP: 20 },
    clientUpdatedAt: "2026-12-17T01:00:00.000Z",
  });
  assert.equal(updates, 2);
  assert.equal(merged.user.totalXP, 50);
  assert.equal(merged.revision, 3);
  assert.equal(insertedLogs.length, 1);

  // Persistent E11000 on initial insert throws statusCode 409 after 3 attempts
  store.db = {
    collection() {
      return {
        findOne: async () => null,
        updateOne: async () => {
          const err = new Error("duplicate key");
          err.code = 11000;
          throw err;
        },
      };
    },
  };

  await assert.rejects(
    () => store.upsertUserSync("u-dup", { user: { totalXP: 1 } }),
    (err) => err?.statusCode === 409
  );
});

test("mergeUserSyncRecord preserves newer lastLessonDay on same-day rollover", () => {
  const existing = {
    syncUserId: "u-same-day",
    deviceId: "ios-a",
    user: { firstName: "A", totalXP: 50 },
    streakStats: {
      currentStreakLength: 3,
      longestStreakDays: 3,
      historicLongestStreakDays: 3,
      problemsAttemptedToday: 5,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: false,
      lastLessonDay: "2026-12-17",
      lastRolloverDay: "2026-12-17",
      recentDays: [{ id: "d1", shortLabel: "T5", completed: true, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-17T08:00:00.000Z",
    revision: 1,
  };

  const incoming = {
    syncUserId: "u-same-day",
    deviceId: "ios-b",
    user: { firstName: "A", totalXP: 50 },
    streakStats: {
      currentStreakLength: 2,
      longestStreakDays: 2,
      historicLongestStreakDays: 2,
      problemsAttemptedToday: 0,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: true,
      lastLessonDay: "2026-12-16",
      lastRolloverDay: "2026-12-17",
      recentDays: [{ id: "d1", shortLabel: "T5", completed: false, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-17T09:00:00.000Z",
  };

  const merged = mergeUserSyncRecord(existing, incoming, "2026-12-17T09:01:00.000Z");
  assert.equal(merged.streakStats.lastRolloverDay, "2026-12-17");
  assert.equal(merged.streakStats.lastLessonDay, "2026-12-17");
  assert.equal(merged.streakStats.currentStreakLength, 3);
  assert.equal(merged.streakStats.recentDays[0].completed, true);
});

test("mergeUserSyncRecord preserves legacy streak and freezes when one side lacks lastRolloverDay", () => {
  const existingLegacy = {
    syncUserId: "u-legacy",
    deviceId: "ios-old",
    user: { firstName: "Legacy", totalXP: 200 },
    streakStats: {
      currentStreakLength: 4,
      longestStreakDays: 4,
      historicLongestStreakDays: 4,
      problemsAttemptedToday: 3,
      numAvailableStreakCharges: 2,
      canIncreaseStreak: false,
      recentDays: [{ id: "d1", shortLabel: "T5", completed: true, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-15T10:00:00.000Z",
    revision: 1,
  };

  const incomingFreshInstall = {
    syncUserId: "u-legacy",
    deviceId: "ios-new",
    user: { firstName: "Legacy", totalXP: 0 },
    streakStats: {
      currentStreakLength: 0,
      longestStreakDays: 0,
      historicLongestStreakDays: 0,
      problemsAttemptedToday: 0,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: true,
      lastRolloverDay: "2026-12-17",
      recentDays: [{ id: "d1", shortLabel: "T5", completed: false, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-17T10:00:00.000Z",
  };

  const merged = mergeUserSyncRecord(existingLegacy, incomingFreshInstall, "2026-12-17T10:01:00.000Z");
  assert.equal(merged.streakStats.lastRolloverDay, "2026-12-17");
  assert.equal(merged.streakStats.currentStreakLength, 4);
  assert.equal(merged.streakStats.numAvailableStreakCharges, 2);
  assert.equal(merged.streakStats.longestStreakDays, 4);
});

test("mergeUserSyncRecord preserves freeze-protected streak and consumes 1 charge across a 2-day gap", () => {
  const existing = {
    syncUserId: "u-freeze-gap",
    deviceId: "ios-a",
    user: { firstName: "Freeze", totalXP: 100 },
    streakStats: {
      currentStreakLength: 5,
      longestStreakDays: 5,
      historicLongestStreakDays: 5,
      problemsAttemptedToday: 4,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: false,
      lastLessonDay: "2026-12-15",
      lastRolloverDay: "2026-12-15",
      recentDays: [{ id: "d1", shortLabel: "T2", completed: true, isFreezeUsed: false, isToday: false }],
    },
    clientUpdatedAt: "2026-12-15T12:00:00.000Z",
    revision: 1,
  };

  const incoming = {
    syncUserId: "u-freeze-gap",
    deviceId: "ios-b",
    user: { firstName: "Freeze", totalXP: 0 },
    streakStats: {
      currentStreakLength: 0,
      longestStreakDays: 0,
      historicLongestStreakDays: 0,
      problemsAttemptedToday: 0,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: true,
      lastRolloverDay: "2026-12-17",
      recentDays: [{ id: "d3", shortLabel: "T4", completed: false, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-17T08:00:00.000Z",
  };

  const merged = mergeUserSyncRecord(existing, incoming, "2026-12-17T08:01:00.000Z");
  assert.equal(merged.streakStats.currentStreakLength, 5);
  assert.equal(merged.streakStats.numAvailableStreakCharges, 0);
  assert.equal(merged.streakStats.lastRolloverDay, "2026-12-17");
  assert.equal(merged.streakStats.lastLessonDay, "2026-12-15");
});

test("mergeUserSyncRecord does not refund spent freeze charge on same-day sync with fresh install", () => {
  const existingSpentFreeze = {
    syncUserId: "u-same-day-freeze",
    deviceId: "ios-a",
    user: { firstName: "FreezeSpent", totalXP: 100 },
    streakStats: {
      currentStreakLength: 5,
      longestStreakDays: 5,
      historicLongestStreakDays: 5,
      problemsAttemptedToday: 0,
      numAvailableStreakCharges: 0,
      canIncreaseStreak: true,
      lastLessonDay: "2026-12-15",
      lastRolloverDay: "2026-12-17",
      recentDays: [{ id: "d3", shortLabel: "T4", completed: false, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-17T08:00:00.000Z",
    revision: 2,
  };

  const incomingFresh = {
    syncUserId: "u-same-day-freeze",
    deviceId: "ios-fresh",
    user: { firstName: "FreezeSpent", totalXP: 0 },
    streakStats: {
      currentStreakLength: 0,
      longestStreakDays: 0,
      historicLongestStreakDays: 0,
      problemsAttemptedToday: 0,
      numAvailableStreakCharges: 1,
      canIncreaseStreak: true,
      lastRolloverDay: "2026-12-17",
      recentDays: [{ id: "d3", shortLabel: "T4", completed: false, isFreezeUsed: false, isToday: true }],
    },
    clientUpdatedAt: "2026-12-17T09:00:00.000Z",
  };

  const merged = mergeUserSyncRecord(existingSpentFreeze, incomingFresh, "2026-12-17T09:01:00.000Z");
  assert.equal(merged.streakStats.currentStreakLength, 5);
  assert.equal(merged.streakStats.numAvailableStreakCharges, 0);
  assert.equal(merged.streakStats.lastLessonDay, "2026-12-15");
});

test("shared streak merge cases match expected outcomes", () => {
  const dir = path.dirname(fileURLToPath(import.meta.url));
  const fixturePath = path.resolve(dir, "../../shared-streak-merge-cases.json");
  const cases = JSON.parse(fs.readFileSync(fixturePath, "utf-8"));
  assert.ok(cases.length >= 5);

  for (const tc of cases) {
    const toStreak = (s) => ({
      currentStreakLength: s.currentStreakLength,
      longestStreakDays: s.longestStreakDays,
      historicLongestStreakDays: s.historicLongestStreakDays,
      canIncreaseStreak: s.canIncreaseStreak,
      problemsAttemptedToday: s.problemsAttemptedToday,
      numAvailableStreakCharges: s.numAvailableStreakCharges,
      lastLessonDay: s.lastLessonDay ?? undefined,
      lastRolloverDay: s.lastRolloverDay ?? undefined,
      recentDays: [{ id: "sun", shortLabel: "CN", completed: s.sunCompleted, isFreezeUsed: false, isToday: false }],
    });
    const merged = mergeStreakStats(toStreak(tc.local), toStreak(tc.remote));
    assert.equal(merged.currentStreakLength, tc.expected.currentStreakLength, tc.name);
    assert.equal(merged.numAvailableStreakCharges, tc.expected.numAvailableStreakCharges, tc.name);
    assert.equal(merged.canIncreaseStreak, tc.expected.canIncreaseStreak, tc.name);
    assert.equal(merged.problemsAttemptedToday, tc.expected.problemsAttemptedToday, tc.name);
    assert.equal(merged.lastRolloverDay, tc.expected.lastRolloverDay, tc.name);
    assert.equal(merged.lastLessonDay ?? null, tc.expected.lastLessonDay, tc.name);
    assert.equal(merged.recentDays.find((d) => d.id === "sun")?.completed ?? false, tc.expected.sunCompleted, tc.name);
  }
});

test("server returns 400 for malformed URLs/payloads, 413 for oversized AI/user bodies, and handles forceReset/NaN safely", async (t) => {
  const { server, baseUrl } = await startTestServer("k-test");
  t.after(() => server.close());
  const headers = { "Content-Type": "application/json", Authorization: "Bearer k-test" };

  // 1. Malformed percent-encoding returns 400 instead of 500
  const badUserUrl = await fetch(`${baseUrl}/api/v1/users/%E0%A4%A/sync`, { headers });
  assert.equal(badUserUrl.status, 400);
  const badCourseUrl = await fetch(`${baseUrl}/api/v1/lessons/courses/%ZZ`, { headers });
  assert.equal(badCourseUrl.status, 400);

  // 2. Wrong-type user sync fields return 400
  const badShape = await fetch(`${baseUrl}/api/v1/users/u-bad/sync`, {
    method: "PUT",
    headers,
    body: JSON.stringify({ user: "not-an-object" }),
  });
  assert.equal(badShape.status, 400);

  const badNum = await fetch(`${baseUrl}/api/v1/users/u-bad/sync`, {
    method: "PUT",
    headers,
    body: JSON.stringify({ user: { totalXP: "abc" }, bestCombo: "xyz" }),
  });
  assert.equal(badNum.status, 400);

  // 3. Oversized (> 256 KB) AI and user payloads return 413
  const bigStr = "x".repeat(260 * 1024);
  const bigAi = await fetch(`${baseUrl}/api/v1/ai/explain`, {
    method: "POST",
    headers,
    body: JSON.stringify({ prompt: bigStr }),
  });
  assert.equal(bigAi.status, 413);
  const bigUser = await fetch(`${baseUrl}/api/v1/users/u-big/sync`, {
    method: "PUT",
    headers,
    body: JSON.stringify({ deviceId: bigStr }),
  });
  assert.equal(bigUser.status, 413);

  // 4. forceReset overwrites old progress and fills Swift-safe default user fields
  await fetch(`${baseUrl}/api/v1/users/u-reset/sync`, {
    method: "PUT",
    headers,
    body: JSON.stringify({
      user: { firstName: "Old", totalXP: 500 },
      completedLessonsCount: 8,
      completedNodeKeys: ["a/b/c"],
      bestCombo: 9,
      clientUpdatedAt: "2026-12-17T08:00:00.000Z",
    }),
  });
  const resetRes = await fetch(`${baseUrl}/api/v1/users/u-reset/sync`, {
    method: "PUT",
    headers,
    body: JSON.stringify({
      forceReset: true,
      user: { firstName: "Fresh", totalXP: 0 },
      completedLessonsCount: 0,
      completedNodeKeys: [],
      bestCombo: 0,
      clientUpdatedAt: "2026-12-17T09:00:00.000Z",
    }),
  });
  assert.equal(resetRes.status, 200);
  const resetJson = await resetRes.json();
  assert.equal(resetJson.record.user.firstName, "Fresh");
  assert.equal(resetJson.record.user.totalXP, 0);
  assert.equal(resetJson.record.completedLessonsCount, 0);
  assert.deepEqual(resetJson.record.completedNodeKeys, []);
  assert.equal(typeof resetJson.record.user.email, "string");
  assert.equal(typeof resetJson.record.user.isPremium, "boolean");

  // 5. Direct mergeUserSyncRecord never produces NaN/null on non-numeric strings
  const safeMerged = mergeUserSyncRecord(
    { syncUserId: "u-nan", user: { totalXP: 20 }, bestCombo: 4, revision: 1, clientUpdatedAt: "2026-12-17T00:00:00Z" },
    { syncUserId: "u-nan", user: { totalXP: "abc" }, bestCombo: "xyz", clientUpdatedAt: "2026-12-17T01:00:00Z" }
  );
  assert.equal(safeMerged.user.totalXP, 20);
  assert.equal(safeMerged.bestCombo, 4);
  assert.ok(Number.isFinite(safeMerged.user.totalXP));
});

test("MongoSyncStore.upsertUserSync does not retry or fail committed write if sync_logs insert fails", async () => {
  const store = new MongoSyncStore({ uri: "mongodb://unused", dbName: "test" });
  let userUpdates = 0;
  let logAttempts = 0;
  const origErr = console.error;
  console.error = () => {};
  try {
    store.db = {
      collection(name) {
        if (name === "users") {
          return {
            findOne: async () => null,
            updateOne: async () => {
              userUpdates += 1;
              return { matchedCount: 0, upsertedCount: 1 };
            },
          };
        }
        return {
          insertOne: async () => {
            logAttempts += 1;
            const err = new Error("log duplicate");
            err.code = 11000;
            throw err;
          },
        };
      },
    };
    const saved = await store.upsertUserSync("u-log-fail", { user: { totalXP: 10 } });
    assert.equal(saved.revision, 1);
    assert.equal(userUpdates, 1);
    assert.equal(logAttempts, 1);
  } finally {
    console.error = origErr;
  }
});

test("timing-safe auth checks wrong Bearer, valid/wrong X-API-Key, and mergeUserSyncRecord populates Swift-safe defaults and resets streakStats", async (t) => {
  const { server, baseUrl } = await startTestServer("exact-key-12");
  t.after(() => server.close());

  const wrongSameLen = await fetch(`${baseUrl}/api/v1/lessons/sync`, {
    headers: { Authorization: "Bearer exact-key-99" },
  });
  assert.equal(wrongSameLen.status, 401);

  const wrongDiffLen = await fetch(`${baseUrl}/api/v1/lessons/sync`, {
    headers: { Authorization: "Bearer short" },
  });
  assert.equal(wrongDiffLen.status, 401);

  const wrongHeaderKey = await fetch(`${baseUrl}/api/v1/lessons/sync`, {
    headers: { "X-API-Key": "nope" },
  });
  assert.equal(wrongHeaderKey.status, 401);

  const validHeaderKey = await fetch(`${baseUrl}/api/v1/lessons/sync`, {
    headers: { "X-API-Key": "exact-key-12" },
  });
  assert.equal(validHeaderKey.status, 200);

  // Partial new record has complete Swift-decodable defaults
  const fresh = mergeUserSyncRecord(null, { syncUserId: "u-partial", user: { totalXP: 10 } });
  assert.equal(fresh.nuxChoices.topic, "topic-math");
  assert.ok(Array.isArray(fresh.nuxChoices.interests));
  assert.equal(fresh.streakStats.currentStreakLength, 0);
  assert.equal(fresh.streakStats.maxNumStreakCharges, 3);
  assert.ok(Array.isArray(fresh.streakStats.recentDays));
  assert.equal(fresh.notificationPreferences.reminderHour, 19);

  // forceReset without streakStats clears existing streak instead of keeping it
  const reset = mergeUserSyncRecord(
    {
      syncUserId: "u-partial",
      user: { totalXP: 100 },
      streakStats: { currentStreakLength: 9, longestStreakDays: 9 },
      revision: 3,
    },
    { syncUserId: "u-partial", forceReset: true, user: { totalXP: 0 } }
  );
  assert.equal(reset.streakStats.currentStreakLength, 0);
  assert.equal(reset.streakStats.longestStreakDays, 0);

  // Partial update on existing record fills Swift-safe defaults without leaking cleared optional persona
  const updated = mergeUserSyncRecord(
    {
      syncUserId: "u-partial",
      user: { totalXP: 10 },
      nuxChoices: { persona: "student-persona", topic: "topic-math" },
      notificationPreferences: {},
      streakStats: {},
      clientUpdatedAt: "2026-12-17T08:00:00.000Z",
      revision: 1,
    },
    {
      syncUserId: "u-partial",
      user: { totalXP: 20 },
      nuxChoices: { topic: "topic-science" },
      notificationPreferences: { reminderHour: 8 },
      clientUpdatedAt: "2026-12-17T09:00:00.000Z",
    }
  );
  assert.equal(updated.nuxChoices.topic, "topic-science");
  assert.equal(updated.nuxChoices.persona, undefined);
  assert.ok(Array.isArray(updated.nuxChoices.interests));
  assert.equal(updated.notificationPreferences.reminderHour, 8);
  assert.equal(updated.notificationPreferences.reminderMinute, 0);
  assert.equal(updated.streakStats.maxNumStreakCharges, 3);
  assert.ok(Array.isArray(updated.streakStats.recentDays));
});
