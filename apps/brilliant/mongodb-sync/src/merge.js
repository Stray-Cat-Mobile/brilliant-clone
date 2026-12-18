/**
 * Conflict-safe merge & normalization helpers for Sakura Neko Brain MongoDB sync.
 * Keeps lesson catalogs up-to-date and merges user XP, streaks, completed nodes,
 * and subject stats across devices without data loss.
 */

export function parseIsoDateMs(value) {
  if (!value) return 0;
  const ms = Date.parse(value);
  return Number.isFinite(ms) ? ms : 0;
}

export function normalizeCompletedKeys(keys) {
  if (!Array.isArray(keys)) return [];
  const seen = new Set();
  for (const k of keys) {
    if (typeof k === "string") {
      const trimmed = k.trim();
      if (trimmed) seen.add(trimmed);
    }
  }
  return Array.from(seen).sort();
}

export function mergeSubjectStats(existing = {}, incoming = {}) {
  const merged = {};
  const allSubjects = new Set([
    ...Object.keys(existing || {}),
    ...Object.keys(incoming || {}),
  ]);

  for (const subject of allSubjects) {
    const a = existing?.[subject] || { correctCount: 0, totalAnswered: 0 };
    const b = incoming?.[subject] || { correctCount: 0, totalAnswered: 0 };
    const totalAnswered = Math.max(
      Number(a.totalAnswered || 0),
      Number(b.totalAnswered || 0)
    );
    const correctCount = Math.min(
      totalAnswered,
      Math.max(Number(a.correctCount || 0), Number(b.correctCount || 0))
    );
    merged[subject] = { correctCount, totalAnswered };
  }
  return merged;
}

export function mergeStreakStats(existing, incoming) {
  if (!existing) return incoming || null;
  if (!incoming) return existing;

  const existingDays = Array.isArray(existing.recentDays) ? existing.recentDays : [];
  const incomingDays = Array.isArray(incoming.recentDays) ? incoming.recentDays : [];
  const incomingById = new Map(incomingDays.map((d) => [d.id, d]));

  const mergedDays = existingDays.map((d) => {
    const other = incomingById.get(d.id);
    if (!other) return d;
    return {
      ...d,
      ...other,
      completed: Boolean(d.completed || other.completed),
      isFreezeUsed: Boolean(d.isFreezeUsed || other.isFreezeUsed),
    };
  });

  // Add any days present in incoming that were not in existing
  const existingIds = new Set(existingDays.map((d) => d.id));
  for (const d of incomingDays) {
    if (!existingIds.has(d.id)) {
      mergedDays.push(d);
    }
  }

  return {
    ...existing,
    ...incoming,
    currentStreakLength: Math.max(
      Number(existing.currentStreakLength || 0),
      Number(incoming.currentStreakLength || 0)
    ),
    longestStreakDays: Math.max(
      Number(existing.longestStreakDays || 0),
      Number(incoming.longestStreakDays || 0)
    ),
    historicLongestStreakDays: Math.max(
      Number(existing.historicLongestStreakDays || 0),
      Number(incoming.historicLongestStreakDays || 0)
    ),
    problemsAttemptedToday: Math.max(
      Number(existing.problemsAttemptedToday || 0),
      Number(incoming.problemsAttemptedToday || 0)
    ),
    numAvailableStreakCharges: Math.max(
      Number(existing.numAvailableStreakCharges || 0),
      Number(incoming.numAvailableStreakCharges || 0)
    ),
    canIncreaseStreak: Boolean(existing.canIncreaseStreak && incoming.canIncreaseStreak),
    recentDays: mergedDays,
  };
}

export function mergeCourseProgress(existing = {}, incoming = {}) {
  const merged = {};
  const slugs = new Set([
    ...Object.keys(existing || {}),
    ...Object.keys(incoming || {}),
  ]);

  for (const slug of slugs) {
    const a = existing?.[slug] || {};
    const b = incoming?.[slug] || {};
    const completedNodeSlugs = normalizeCompletedKeys([
      ...(Array.isArray(a.completedNodeSlugs) ? a.completedNodeSlugs : []),
      ...(Array.isArray(b.completedNodeSlugs) ? b.completedNodeSlugs : []),
    ]);
    const percentComplete = Math.max(
      Number(a.percentComplete || 0),
      Number(b.percentComplete || 0)
    );
    merged[slug] = {
      percentComplete,
      completedNodeSlugs,
    };
  }
  return merged;
}

const ALLOWED_USER_FIELDS = [
  "id",
  "username",
  "firstName",
  "lastName",
  "email",
  "age",
  "avatarColorScheme",
  "isPremium",
  "isProvisional",
  "isStaff",
  "enableSoundEffects",
  "enableHaptics",
  "hasUnlockedLeagues",
  "xpNeededToJoinLeagues",
  "welcomeToLeaguesDismissed",
  "totalXP",
];

function pickAllowedUserFields(raw) {
  if (!raw || typeof raw !== "object") return {};
  const picked = {};
  for (const key of ALLOWED_USER_FIELDS) {
    if (Object.prototype.hasOwnProperty.call(raw, key) && raw[key] !== undefined) {
      picked[key] = raw[key];
    }
  }
  return picked;
}

export function mergeUserSyncRecord(existing, incoming, nowIso = new Date().toISOString()) {
  if (!incoming || typeof incoming !== "object") {
    throw new Error("Invalid user sync payload");
  }

  if (incoming.forceReset === true || !existing) {
    const cleanUser = pickAllowedUserFields(incoming.user);
    return {
      syncUserId: incoming.syncUserId,
      deviceId: typeof incoming.deviceId === "string" ? incoming.deviceId : existing?.deviceId || "",
      user: cleanUser,
      nuxChoices: incoming.nuxChoices || existing?.nuxChoices || {},
      streakStats: incoming.streakStats || existing?.streakStats || {},
      completedLessonsCount: Number(incoming.completedLessonsCount || 0),
      completedNodeKeys: normalizeCompletedKeys(incoming.completedNodeKeys),
      courseProgress: mergeCourseProgress({}, incoming.courseProgress),
      enrolledLearningPathSlug: incoming.enrolledLearningPathSlug || "",
      subjectStats: incoming.subjectStats || {},
      bestCombo: Number(incoming.bestCombo || 0),
      notificationPreferences: incoming.notificationPreferences || existing?.notificationPreferences || {},
      clientUpdatedAt: incoming.clientUpdatedAt || nowIso,
      serverUpdatedAt: nowIso,
      revision: Number(existing?.revision || 0) + 1,
    };
  }

  const incomingNewer =
    parseIsoDateMs(incoming.clientUpdatedAt) >= parseIsoDateMs(existing.clientUpdatedAt);

  const primaryProfile = pickAllowedUserFields(incomingNewer ? incoming.user : existing.user);
  const secondaryProfile = pickAllowedUserFields(incomingNewer ? existing.user : incoming.user);

  const mergedUser = {
    ...secondaryProfile,
    ...primaryProfile,
    totalXP: Math.max(
      Number(existing.user?.totalXP || 0),
      Number(incoming.user?.totalXP || 0)
    ),
    hasUnlockedLeagues: Boolean(
      existing.user?.hasUnlockedLeagues || incoming.user?.hasUnlockedLeagues
    ),
    xpNeededToJoinLeagues: Math.min(
      Number(existing.user?.xpNeededToJoinLeagues ?? 0),
      Number(incoming.user?.xpNeededToJoinLeagues ?? 0)
    ),
  };

  return {
    syncUserId: existing.syncUserId || incoming.syncUserId,
    deviceId: incoming.deviceId || existing.deviceId || "",
    user: mergedUser,
    nuxChoices: incomingNewer
      ? incoming.nuxChoices || existing.nuxChoices
      : existing.nuxChoices || incoming.nuxChoices,
    streakStats: mergeStreakStats(existing.streakStats, incoming.streakStats),
    completedLessonsCount: Math.max(
      Number(existing.completedLessonsCount || 0),
      Number(incoming.completedLessonsCount || 0)
    ),
    completedNodeKeys: normalizeCompletedKeys([
      ...(existing.completedNodeKeys || []),
      ...(incoming.completedNodeKeys || []),
    ]),
    courseProgress: mergeCourseProgress(existing.courseProgress, incoming.courseProgress),
    enrolledLearningPathSlug: incomingNewer
      ? incoming.enrolledLearningPathSlug || existing.enrolledLearningPathSlug || ""
      : existing.enrolledLearningPathSlug || incoming.enrolledLearningPathSlug || "",
    subjectStats: mergeSubjectStats(existing.subjectStats, incoming.subjectStats),
    bestCombo: Math.max(
      Number(existing.bestCombo || 0),
      Number(incoming.bestCombo || 0)
    ),
    notificationPreferences: incomingNewer
      ? incoming.notificationPreferences || existing.notificationPreferences
      : existing.notificationPreferences || incoming.notificationPreferences,
    clientUpdatedAt: incomingNewer
      ? incoming.clientUpdatedAt || nowIso
      : existing.clientUpdatedAt || nowIso,
    serverUpdatedAt: nowIso,
    revision: Number(existing.revision || 0) + 1,
  };
}

export function sanitizeCourseDocument(course, nowIso = new Date().toISOString()) {
  if (!course || typeof course !== "object" || !course.slug) {
    throw new Error("Course document must include a valid slug");
  }
  return {
    id: course.id || `course-${course.slug}`,
    slug: String(course.slug),
    title: String(course.title || course.slug),
    subtitle: String(course.subtitle || ""),
    category: String(course.category || "Toán học"),
    difficultyAndCategoryName: String(course.difficultyAndCategoryName || ""),
    colorScheme: String(course.colorScheme || "pink"),
    imageName: String(course.imageName || "sparkles"),
    percentComplete: Number(course.percentComplete || 0),
    courseLengthDescription: String(course.courseLengthDescription || ""),
    isPremium: Boolean(course.isPremium),
    isNew: Boolean(course.isNew),
    isPopular: Boolean(course.isPopular),
    isFeatured: Boolean(course.isFeatured),
    isElective: Boolean(course.isElective),
    chapters: Array.isArray(course.chapters) ? course.chapters : [],
    updatedAt: course.updatedAt || nowIso,
  };
}
