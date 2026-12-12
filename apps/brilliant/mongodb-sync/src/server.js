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

export function createSyncServer({ store, apiKey = "" }) {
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
        sendJson(res, status.ok ? 200 : 503, status);
        return;
      }

      if (!isAuthorized(req, apiKey)) {
        sendJson(res, 401, { error: "Unauthorized: invalid or missing API key" });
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

  const store = new MongoSyncStore({ uri, dbName });
  await store.connect();
  console.log(`[mongodb-sync] Connected to MongoDB database '${dbName}'`);

  const server = createSyncServer({ store, apiKey });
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
