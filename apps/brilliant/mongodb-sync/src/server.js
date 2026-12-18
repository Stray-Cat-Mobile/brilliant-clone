import crypto from "node:crypto";
import http from "node:http";
import { URL } from "node:url";
import { MongoSyncStore } from "./store.js";
import { validateUserSyncPayload } from "./merge.js";

function sendJson(res, statusCode, body) {
  const payload = JSON.stringify(body);
  res.writeHead(statusCode, {
    "Content-Type": "application/json; charset=utf-8",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET,POST,PUT,DELETE,OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type,Authorization,X-API-Key",
  });
  res.end(payload);
}

async function readJsonBody(req, maxBytes = 8 * 1024 * 1024) {
  const chunks = [];
  let total = 0;
  for await (const chunk of req) {
    total += chunk.length;
    if (total > maxBytes) {
      throw Object.assign(new Error("Payload too large"), { statusCode: 413 });
    }
    chunks.push(chunk);
  }
  const raw = Buffer.concat(chunks).toString("utf-8").trim();
  if (!raw) return {};
  try {
    return JSON.parse(raw);
  } catch {
    throw Object.assign(new Error("Invalid JSON body"), { statusCode: 400 });
  }
}

function decodePathSegment(raw) {
  try {
    return decodeURIComponent(raw);
  } catch {
    throw Object.assign(new Error("Invalid URL encoding"), { statusCode: 400 });
  }
}

function safeKeyEquals(candidate, expected) {
  if (typeof candidate !== "string" || !candidate) return false;
  const a = crypto.createHash("sha256").update(candidate).digest();
  const b = crypto.createHash("sha256").update(expected).digest();
  return crypto.timingSafeEqual(a, b);
}

function isAuthorized(req, requiredApiKey) {
  if (!requiredApiKey) return true;
  const headerKey = req.headers["x-api-key"];
  const authHeader = req.headers["authorization"] || "";
  const bearer = authHeader.toLowerCase().startsWith("bearer ")
    ? authHeader.slice(7).trim()
    : "";
  return safeKeyEquals(headerKey, requiredApiKey) || safeKeyEquals(bearer, requiredApiKey);
}

async function callGemini({
  apiKey,
  model = "gemini-2.5-flash",
  prompt,
  expectJson = false,
  fetcher = fetch,
}) {
  if (!apiKey) {
    throw Object.assign(new Error("GEMINI_API_KEY is not configured on server"), {
      statusCode: 503,
    });
  }
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent?key=${encodeURIComponent(apiKey)}`;
  const body = {
    contents: [{ role: "user", parts: [{ text: prompt }] }],
    generationConfig: expectJson
      ? { responseMimeType: "application/json", temperature: 0.7 }
      : { temperature: 0.6, maxOutputTokens: 600 },
  };
  let resp;
  try {
    resp = await fetcher(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(20000),
    });
  } catch (err) {
    throw Object.assign(new Error(err?.message || "Gemini request timed out"), {
      statusCode: 504,
    });
  }
  const data = await resp.json().catch(() => ({}));
  if (!resp.ok) {
    throw Object.assign(
      new Error(data?.error?.message || `Gemini HTTP ${resp.status}`),
      { statusCode: 502 }
    );
  }
  const text =
    data?.candidates?.[0]?.content?.parts
      ?.map((p) => p.text || "")
      .join("")
      .trim() || "";
  if (!text) {
    throw Object.assign(new Error("Empty response from Gemini"), { statusCode: 502 });
  }
  return text;
}

function parseQuizStepsFromGemini(rawText) {
  const cleaned = String(rawText || "")
    .trim()
    .replace(/^```json\s*/i, "")
    .replace(/^```\s*/i, "")
    .replace(/\s*```$/i, "")
    .trim();
  let parsed;
  try {
    parsed = JSON.parse(cleaned);
  } catch {
    throw Object.assign(new Error("Invalid JSON returned by Gemini"), { statusCode: 502 });
  }
  if (!Array.isArray(parsed)) {
    throw Object.assign(new Error("Invalid quiz steps returned by Gemini"), { statusCode: 502 });
  }
  const valid = [];
  for (let i = 0; i < parsed.length; i++) {
    const s = parsed[i];
    if (!s || typeof s.prompt !== "string" || s.prompt.trim().length === 0 || !Array.isArray(s.options)) {
      continue;
    }
    const normalizedOptions = [];
    for (let j = 0; j < s.options.length; j++) {
      const o = s.options[j];
      if (!o || typeof o.text !== "string" || o.text.trim().length === 0) {
        continue;
      }
      normalizedOptions.push({
        id: typeof o.id === "string" && o.id.trim() ? o.id.trim() : `opt-${i + 1}-${j + 1}`,
        text: o.text.trim(),
        isCorrect: o.isCorrect === true,
      });
    }
    if (normalizedOptions.length < 2 || !normalizedOptions.some((o) => o.isCorrect)) {
      continue;
    }
    valid.push({
      id: typeof s.id === "string" && s.id.trim() ? s.id.trim() : `ai-${i + 1}`,
      title: typeof s.title === "string" && s.title.trim() ? s.title.trim() : `[Toán] Câu hỏi #${i + 1}`,
      prompt: s.prompt.trim(),
      visualDiagramText: typeof s.visualDiagramText === "string" ? s.visualDiagramText : null,
      hint: typeof s.hint === "string" && s.hint.trim() ? s.hint.trim() : "Đọc kỹ dữ kiện đề bài nhé!",
      explanation:
        typeof s.explanation === "string" && s.explanation.trim()
          ? s.explanation.trim()
          : "Xem lại đáp án đúng ở trên nhé!",
      options: normalizedOptions,
    });
  }
  if (valid.length === 0) {
    throw Object.assign(new Error("No valid quiz questions returned by Gemini"), { statusCode: 502 });
  }
  return valid;
}

export function createSyncServer({
  store,
  apiKey = "",
  geminiApiKey = "",
  geminiModel = "gemini-2.5-flash",
  geminiFetcher = fetch,
  aiRateLimitPerMin = 30,
  trustProxy = process.env.TRUST_PROXY === "true",
  maxRateBuckets = 2000,
}) {
  const aiRateBuckets = new Map();

  function checkAiRateLimit(req) {
    const rawForwarded = trustProxy ? String(req.headers["x-forwarded-for"] || "") : "";
    const clientIp =
      (rawForwarded ? rawForwarded.split(",").pop()?.trim() : "") ||
      req.socket?.remoteAddress ||
      "unknown";
    const now = Date.now();

    // Prune expired entries from the front of insertion-ordered Map in O(1) amortized
    for (const [k, v] of aiRateBuckets) {
      if (v.resetAt <= now) {
        aiRateBuckets.delete(k);
      } else {
        break;
      }
    }

    const current = aiRateBuckets.get(clientIp);
    if (!current || current.resetAt <= now) {
      if (!current && aiRateBuckets.size >= maxRateBuckets) {
        const oldestKey = aiRateBuckets.keys().next().value;
        if (oldestKey !== undefined) aiRateBuckets.delete(oldestKey);
      }
      aiRateBuckets.delete(clientIp);
      aiRateBuckets.set(clientIp, { count: 1, resetAt: now + 60_000 });
      return true;
    }
    if (current.count >= aiRateLimitPerMin) {
      return false;
    }
    current.count += 1;
    return true;
  }

  return http.createServer(async (req, res) => {
    try {
      if (req.method === "OPTIONS") {
        sendJson(res, 204, {});
        return;
      }

      const url = new URL(req.url || "/", "http://localhost");
      const pathname = url.pathname.replace(/\/+$/, "") || "/";

      if (req.method === "GET" && pathname === "/health") {
        const status = await store.health();
        sendJson(res, status.ok ? 200 : 503, {
          ...status,
          geminiConfigured: Boolean(geminiApiKey),
        });
        return;
      }

      if (!isAuthorized(req, apiKey)) {
        sendJson(res, 401, { error: "Unauthorized: invalid or missing API key" });
        return;
      }

      // POST /api/v1/ai/explain -> Gemini AI step-by-step explanation
      if (req.method === "POST" && pathname === "/api/v1/ai/explain") {
        if (!checkAiRateLimit(req)) {
          sendJson(res, 429, { error: "Too many AI requests, please wait a moment" });
          return;
        }
        const body = await readJsonBody(req, 256 * 1024);
        const subject = String(body.subject || "Khoa học Tự nhiên").slice(0, 100);
        const title = String(body.title || "").slice(0, 200);
        const questionPrompt = String(body.prompt || "").slice(0, 1000);
        const baseExplanation = String(body.explanation || "").slice(0, 1000);
        const userAnswer = String(body.userAnswer || "").slice(0, 300);
        const correctAnswer = String(body.correctAnswer || "").slice(0, 300);

        const aiPrompt = [
          "Bạn là Mèo Sakura — gia sư luyện trí não thân thiện, vui tươi bằng tiếng Việt.",
          `Môn: ${subject}. Bài: ${title}.`,
          `Câu hỏi: ${questionPrompt}`,
          userAnswer ? `Đáp án học viên chọn: ${userAnswer}` : "",
          correctAnswer ? `Đáp án đúng: ${correctAnswer}` : "",
          baseExplanation ? `Gợi ý gốc: ${baseExplanation}` : "",
          "Hãy giải thích ngắn gọn (3-5 câu), dễ hiểu, từng bước logic và khích lệ nhẹ nhàng bằng tiếng Việt.",
        ]
          .filter(Boolean)
          .join("\n");

        const answer = await callGemini({
          apiKey: geminiApiKey,
          model: geminiModel,
          prompt: aiPrompt,
          expectJson: false,
          fetcher: geminiFetcher,
        });
        sendJson(res, 200, { ok: true, answer });
        return;
      }

      // POST /api/v1/ai/generate-quiz -> Gemini AI generates fresh STEM brain-training steps
      if (req.method === "POST" && pathname === "/api/v1/ai/generate-quiz") {
        if (!checkAiRateLimit(req)) {
          sendJson(res, 429, { error: "Too many AI requests, please wait a moment" });
          return;
        }
        const body = await readJsonBody(req, 256 * 1024);
        const subject = String(body.subject || "Tổng hợp Toán Lý Hoá Sinh").slice(0, 150);
        const count = Math.min(6, Math.max(1, Number(body.count || 4)));

        const aiPrompt = [
          `Tạo đúng ${count} câu hỏi trắc nghiệm luyện trí não ngắn gọn bằng tiếng Việt cho chủ đề: ${subject}.`,
          "Bắt buộc bắt đầu trường title bằng đúng 1 trong 4 nhãn: [Toán], [Lý], [Hoá], hoặc [Sinh].",
          "Trả về JSON array hợp lệ theo schema:",
          '[{"id":"ai-1","title":"[Toán] Tiêu đề ngắn","prompt":"Nội dung câu hỏi","visualDiagramText":null,"hint":"Gợi ý ngắn","explanation":"Giải thích đáp án đúng","options":[{"id":"a","text":"Lựa chọn A","isCorrect":false},{"id":"b","text":"Lựa chọn B","isCorrect":true},{"id":"c","text":"Lựa chọn C","isCorrect":false},{"id":"d","text":"Lựa chọn D","isCorrect":false}]}]',
          "Mỗi câu phải có đúng 4 options và đúng 1 option có isCorrect=true.",
        ].join("\n");

        const rawJson = await callGemini({
          apiKey: geminiApiKey,
          model: geminiModel,
          prompt: aiPrompt,
          expectJson: true,
          fetcher: geminiFetcher,
        });
        const steps = parseQuizStepsFromGemini(rawJson);
        sendJson(res, 200, { ok: true, steps });
        return;
      }

      // GET /api/v1/lessons/sync -> fetch all courses & interactive lessons
      if (req.method === "GET" && pathname === "/api/v1/lessons/sync") {
        const result = await store.listCourses();
        sendJson(res, 200, {
          ok: true,
          courses: result.courses,
          total: result.total,
          updatedAt: result.updatedAt,
        });
        return;
      }

      // POST /api/v1/lessons/sync or /api/v1/lessons/seed -> upsert courses catalog
      if (
        req.method === "POST" &&
        (pathname === "/api/v1/lessons/sync" || pathname === "/api/v1/lessons/seed")
      ) {
        const body = await readJsonBody(req);
        const courses = Array.isArray(body.courses) ? body.courses : [];
        if (courses.length === 0) {
          sendJson(res, 400, { error: "Request body must include non-empty 'courses' array" });
          return;
        }
        const summary = await store.upsertCourses(courses);
        sendJson(res, 200, { ok: true, ...summary });
        return;
      }

      // GET /api/v1/lessons/courses/:slug -> single course lookup
      const courseMatch = pathname.match(/^\/api\/v1\/lessons\/courses\/([^/]+)$/);
      if (req.method === "GET" && courseMatch) {
        const slug = decodePathSegment(courseMatch[1]);
        const course = await store.getCourseBySlug(slug);
        if (!course) {
          sendJson(res, 404, { error: "Course not found", slug });
          return;
        }
        sendJson(res, 200, { ok: true, course });
        return;
      }

      // /api/v1/users/:syncUserId/sync -> GET / PUT / DELETE user progress & profile
      const userMatch = pathname.match(/^\/api\/v1\/users\/([^/]+)\/sync$/);
      if (userMatch) {
        const syncUserId = decodePathSegment(userMatch[1]).trim();
        if (!syncUserId || syncUserId.length > 128 || /[$\\/\0]/.test(syncUserId)) {
          sendJson(res, 400, { error: "Invalid syncUserId" });
          return;
        }

        if (req.method === "GET") {
          const record = await store.getUserSync(syncUserId);
          if (!record) {
            sendJson(res, 404, { ok: false, found: false, syncUserId });
            return;
          }
          sendJson(res, 200, { ok: true, found: true, record });
          return;
        }

        if (req.method === "PUT" || req.method === "POST") {
          const body = await readJsonBody(req, 256 * 1024);
          validateUserSyncPayload(body);
          const merged = await store.upsertUserSync(syncUserId, body);
          sendJson(res, 200, { ok: true, merged: true, record: merged });
          return;
        }

        if (req.method === "DELETE") {
          const deleted = await store.deleteUserSync(syncUserId);
          sendJson(res, 200, { ok: true, ...deleted, syncUserId });
          return;
        }
      }

      sendJson(res, 404, { error: "Not found", path: pathname });
    } catch (err) {
      const code = err?.statusCode || 500;
      sendJson(res, code, { error: err?.message || "Internal server error" });
    }
  });
}

async function main() {
  const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017";
  const dbName = process.env.MONGODB_DB_NAME || "sakura_neko_brain";
  const port = Number(process.env.PORT || 3000);
  const host = process.env.HOST || "0.0.0.0";
  const apiKey = (process.env.SYNC_API_KEY || "").trim();
  const allowUnauthenticated = process.env.ALLOW_UNAUTHENTICATED === "true";
  const geminiApiKey = (process.env.GEMINI_API_KEY || "").trim();
  const geminiModel = (process.env.GEMINI_MODEL || "gemini-2.5-flash").trim();

  if (!apiKey && !allowUnauthenticated) {
    throw new Error("SYNC_API_KEY must be set (or set ALLOW_UNAUTHENTICATED=true for local dev only)");
  }

  const store = new MongoSyncStore({ uri, dbName });
  await store.connect();
  console.log(`[mongodb-sync] Connected to MongoDB database '${dbName}'`);

  const server = createSyncServer({ store, apiKey, geminiApiKey, geminiModel });
  server.listen(port, host, () => {
    console.log(`[mongodb-sync] Listening on http://${host}:${port}`);
  });

  const shutdown = async () => {
    console.log("[mongodb-sync] Shutting down...");
    const closed = new Promise((resolve) => server.close(resolve));
    server.closeIdleConnections?.();
    await closed;
    await store.close();
    process.exit(0);
  };
  process.on("SIGINT", shutdown);
  process.on("SIGTERM", shutdown);
}

if (import.meta.url === `file://${process.argv[1]}`) {
  main().catch((err) => {
    console.error("[mongodb-sync] Fatal startup error:", err);
    process.exit(1);
  });
}
