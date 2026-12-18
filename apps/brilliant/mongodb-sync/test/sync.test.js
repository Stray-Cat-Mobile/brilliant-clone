import test from "node:test";
import assert from "node:assert/strict";
import { createSyncServer } from "../src/server.js";
import { InMemorySyncStore } from "../src/store.js";
import { mergeUserSyncRecord } from "../src/merge.js";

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
