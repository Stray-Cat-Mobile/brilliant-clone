import { mergeUserSyncRecord, sanitizeCourseDocument } from "./merge.js";

/**
 * MongoDB-backed persistence store for lessons/courses and user learning state.
 * Collections:
 *   - courses: STEM course & interactive lesson definitions (keyed by slug)
 *   - users: learner profile, XP, streaks, combo, subject stats, completed nodes (keyed by syncUserId)
 *   - sync_logs: lightweight audit trail of sync operations
 */
export class MongoSyncStore {
  constructor({ uri, dbName }) {
    this.uri = uri;
    this.dbName = dbName;
    this.client = null;
    this.db = null;
  }

  async connect() {
    const { MongoClient } = await import("mongodb");
    this.client = new MongoClient(this.uri, {
      maxPoolSize: 10,
      serverSelectionTimeoutMS: 8000,
    });
    await this.client.connect();
    this.db = this.client.db(this.dbName);
    await this.ensureIndexes();
  }

  async ensureIndexes() {
    const courses = this.db.collection("courses");
    const users = this.db.collection("users");
    const syncLogs = this.db.collection("sync_logs");

    await courses.createIndex({ slug: 1 }, { unique: true });
    await courses.createIndex({ updatedAt: -1 });
    await users.createIndex({ syncUserId: 1 }, { unique: true });
    await users.createIndex({ serverUpdatedAt: -1 });
    await syncLogs.createIndex({ createdAt: 1 }, { expireAfterSeconds: 60 * 60 * 24 * 30 });
  }

  async close() {
    if (this.client) {
      await this.client.close();
    }
  }

  async health() {
    if (!this.db) return { ok: false, backend: "mongodb" };
    await this.db.command({ ping: 1 });
    const [courseCount, userCount] = await Promise.all([
      this.db.collection("courses").countDocuments(),
      this.db.collection("users").countDocuments(),
    ]);
    return {
      ok: true,
      backend: "mongodb",
      database: this.dbName,
      courses: courseCount,
      users: userCount,
    };
  }

  async listCourses() {
    const docs = await this.db
      .collection("courses")
      .find({}, { projection: { _id: 0 } })
      .sort({ slug: 1 })
      .toArray();
    let latestUpdatedAt = null;
    for (const d of docs) {
      if (d.updatedAt && (!latestUpdatedAt || d.updatedAt > latestUpdatedAt)) {
        latestUpdatedAt = d.updatedAt;
      }
    }
    return {
      courses: docs,
      total: docs.length,
      updatedAt: latestUpdatedAt || new Date().toISOString(),
    };
  }

  async getCourseBySlug(slug) {
    return this.db
      .collection("courses")
      .findOne({ slug }, { projection: { _id: 0 } });
  }

  async upsertCourses(rawCourses) {
    const nowIso = new Date().toISOString();
    const docs = rawCourses.map((c) => sanitizeCourseDocument(c, nowIso));
    if (docs.length === 0) {
      const current = await this.listCourses();
      return { upsertedCount: 0, totalCourses: current.total, updatedAt: nowIso };
    }

    const ops = docs.map((doc) => ({
      updateOne: {
        filter: { slug: doc.slug },
        update: { $set: doc },
        upsert: true,
      },
    }));

    const result = await this.db.collection("courses").bulkWrite(ops, { ordered: false });
    const totalCourses = await this.db.collection("courses").countDocuments();

    await this.db.collection("sync_logs").insertOne({
      action: "lessons_upsert",
      count: docs.length,
      createdAt: new Date(),
    });

    return {
      upsertedCount: result.upsertedCount + result.modifiedCount,
      totalCourses,
      updatedAt: nowIso,
    };
  }

  async getUserSync(syncUserId) {
    return this.db
      .collection("users")
      .findOne({ syncUserId }, { projection: { _id: 0 } });
  }

  async upsertUserSync(syncUserId, payload) {
    let saved = null;
    for (let attempt = 0; attempt < 3; attempt++) {
      const existing = await this.getUserSync(syncUserId);
      const merged = mergeUserSyncRecord(existing, { ...payload, syncUserId });
      const filter = existing
        ? { syncUserId, revision: existing.revision }
        : { syncUserId, revision: { $exists: false } };
      try {
        const res = await this.db.collection("users").updateOne(
          filter,
          { $set: merged },
          { upsert: !existing }
        );
        if (res.matchedCount > 0 || res.upsertedCount > 0) {
          saved = merged;
          break;
        }
      } catch (err) {
        if (err?.code !== 11000) {
          throw err;
        }
      }
    }
    if (!saved) {
      throw Object.assign(new Error("Concurrent sync conflict, please retry"), { statusCode: 409 });
    }
    try {
      await this.db.collection("sync_logs").insertOne({
        action: "user_sync",
        syncUserId,
        deviceId: saved.deviceId || "",
        revision: saved.revision,
        createdAt: new Date(),
      });
    } catch (err) {
      console.error("[mongodb-sync] Failed to record user_sync log:", err?.message || err);
    }
    return saved;
  }

  async deleteUserSync(syncUserId) {
    const res = await this.db.collection("users").deleteOne({ syncUserId });
    await this.db.collection("sync_logs").insertOne({
      action: "user_reset",
      syncUserId,
      createdAt: new Date(),
    });
    return { deleted: res.deletedCount > 0 };
  }
}

/**
 * In-memory store matching MongoSyncStore API for unit/integration tests and dry runs.
 */
export class InMemorySyncStore {
  constructor() {
    this.courses = new Map();
    this.users = new Map();
    this.logs = [];
  }

  async connect() {}
  async close() {}

  async health() {
    return {
      ok: true,
      backend: "memory",
      database: "memory",
      courses: this.courses.size,
      users: this.users.size,
    };
  }

  async listCourses() {
    const docs = Array.from(this.courses.values()).sort((a, b) =>
      a.slug.localeCompare(b.slug)
    );
    let latestUpdatedAt = null;
    for (const d of docs) {
      if (d.updatedAt && (!latestUpdatedAt || d.updatedAt > latestUpdatedAt)) {
        latestUpdatedAt = d.updatedAt;
      }
    }
    return {
      courses: docs,
      total: docs.length,
      updatedAt: latestUpdatedAt || new Date().toISOString(),
    };
  }

  async getCourseBySlug(slug) {
    return this.courses.get(slug) || null;
  }

  async upsertCourses(rawCourses) {
    const nowIso = new Date().toISOString();
    let count = 0;
    for (const c of rawCourses) {
      const doc = sanitizeCourseDocument(c, nowIso);
      this.courses.set(doc.slug, doc);
      count += 1;
    }
    this.logs.push({ action: "lessons_upsert", count, createdAt: nowIso });
    return {
      upsertedCount: count,
      totalCourses: this.courses.size,
      updatedAt: nowIso,
    };
  }

  async getUserSync(syncUserId) {
    return this.users.get(syncUserId) || null;
  }

  async upsertUserSync(syncUserId, payload) {
    const existing = this.users.get(syncUserId) || null;
    const merged = mergeUserSyncRecord(existing, { ...payload, syncUserId });
    this.users.set(syncUserId, merged);
    this.logs.push({
      action: "user_sync",
      syncUserId,
      revision: merged.revision,
      createdAt: merged.serverUpdatedAt,
    });
    return merged;
  }

  async deleteUserSync(syncUserId) {
    const existed = this.users.delete(syncUserId);
    this.logs.push({ action: "user_reset", syncUserId, createdAt: new Date().toISOString() });
    return { deleted: existed };
  }
}
