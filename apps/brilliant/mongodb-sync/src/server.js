import http from "node:http";
import { URL } from "node:url";
import { MongoSyncStore } from "./store.js";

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

function isAuthorized(req, requiredApiKey) {
  if (!requiredApiKey) return true;
  const headerKey = req.headers["x-api-key"];
  const authHeader = req.headers["authorization"] || "";
  const bearer = authHeader.toLowerCase().startsWith("bearer ")
    ? authHeader.slice(7).trim()
    : "";
  return headerKey === requiredApiKey || bearer === requiredApiKey;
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
  const resp = await fetcher(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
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

export function createSyncServer({
  store,
  apiKey = "",
  geminiApiKey = "",
  geminiModel = "gemini-2.5-flash",
  geminiFetcher = fetch,
}) {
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
        const body = await readJsonBody(req);
        const subject = String(body.subject || "Khoa học Tự nhiên");
        const title = String(body.title || "");
        const questionPrompt = String(body.prompt || "");
        const baseExplanation = String(body.explanation || "");
        const userAnswer = String(body.userAnswer || "");
        const correctAnswer = String(body.correctAnswer || "");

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
        const body = await readJsonBody(req);
        const subject = String(body.subject || "Tổng hợp Toán Lý Hoá Sinh");
        const count = Math.min(6, Math.max(1, Number(body.count || 4)));

        const aiPrompt = [
          `Tạo đúng ${count} câu hỏi trắc nghiệm luyện trí não ngắn gọn bằng tiếng Việt cho chủ đề: ${subject}.`,
          "Trả về JSON array hợp lệ theo schema:",
          '[{"id":"ai-1","title":"Tiêu đề ngắn","prompt":"Nội dung câu hỏi","visualDiagramText":null,"hint":"Gợi ý ngắn","explanation":"Giải thích đáp án đúng","options":[{"id":"a","text":"Lựa chọn A","isCorrect":false},{"id":"b","text":"Lựa chọn B","isCorrect":true},{"id":"c","text":"Lựa chọn C","isCorrect":false},{"id":"d","text":"Lựa chọn D","isCorrect":false}]}]',
          "Mỗi câu phải có đúng 4 options và đúng 1 option có isCorrect=true.",
        ].join("\n");

        const rawJson = await callGemini({
          apiKey: geminiApiKey,
          model: geminiModel,
          prompt: aiPrompt,
          expectJson: true,
          fetcher: geminiFetcher,
        });
        const steps = JSON.parse(rawJson);
        if (!Array.isArray(steps) || steps.length === 0) {
          sendJson(res, 502, { error: "Invalid quiz steps returned by Gemini" });
          return;
        }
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
        const slug = decodeURIComponent(courseMatch[1]);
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
        const syncUserId = decodeURIComponent(userMatch[1]).trim();
        if (!syncUserId) {
          sendJson(res, 400, { error: "Missing syncUserId" });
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
          const body = await readJsonBody(req);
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
  const geminiApiKey = (process.env.GEMINI_API_KEY || "").trim();
  const geminiModel = (process.env.GEMINI_MODEL || "gemini-2.5-flash").trim();

  const store = new MongoSyncStore({ uri, dbName });
  await store.connect();
  console.log(`[mongodb-sync] Connected to MongoDB database '${dbName}'`);

  const server = createSyncServer({ store, apiKey, geminiApiKey, geminiModel });
  server.listen(port, host, () => {
    console.log(`[mongodb-sync] Listening on http://${host}:${port}`);
  });

  const shutdown = async () => {
    console.log("[mongodb-sync] Shutting down...");
    server.close();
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
