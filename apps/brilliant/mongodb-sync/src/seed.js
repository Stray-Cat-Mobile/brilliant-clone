import fs from "node:fs";
import path from "node:path";
import { MongoSyncStore } from "./store.js";

/**
 * Optional CLI seed script to push a JSON file of courses into MongoDB.
 * Usage:
 *   MONGODB_URI="mongodb+srv://..." node src/seed.js path/to/courses.json
 * Note: The iOS app can also push its built-in 8 Vietnamese STEM courses directly
 * via "Đẩy bài học lên MongoDB" in Hồ sơ mèo -> Đồng bộ MongoDB.
 */
async function main() {
  const inputFile = process.argv[2];
  if (!inputFile) {
    console.error("Usage: node src/seed.js <courses.json>");
    process.exit(1);
  }
  const absPath = path.resolve(inputFile);
  const parsed = JSON.parse(fs.readFileSync(absPath, "utf-8"));
  const courses = Array.isArray(parsed) ? parsed : parsed.courses;
  if (!Array.isArray(courses) || courses.length === 0) {
    console.error("JSON file must contain an array of courses or { courses: [...] }");
    process.exit(1);
  }

  const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017";
  const dbName = process.env.MONGODB_DB_NAME || "sakura_neko_brain";
  const store = new MongoSyncStore({ uri, dbName });
  await store.connect();
  try {
    const res = await store.upsertCourses(courses);
    console.log("Seeded MongoDB courses:", res);
  } finally {
    await store.close();
  }
}

main().catch((err) => {
  console.error("Seed failed:", err);
  process.exit(1);
});
