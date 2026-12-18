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

function parseDayKeyUtcMs(dayKey) {
  if (typeof dayKey !== "string") return null;
  const m = dayKey.match(/^(\d{4})-(\d{2})-(\d{2})$/);
  if (!m) return null;
  return Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3]));
}

function mondayWeekStartMs(dayKey) {
  const ms = parseDayKeyUtcMs(dayKey);
  if (ms === null) return null;
  const d = new Date(ms);
  const weekdayMon0 = (d.getUTCDay() + 6) % 7;
  return ms - weekdayMon0 * 86_400_000;
}

export function mergeStreakStats(existing, incoming) {
  if (!existing) return incoming || null;
  if (!incoming) return existing;

  const aRoll = typeof existing.lastRolloverDay === "string" ? existing.lastRolloverDay : "";
  const bRoll = typeof incoming.lastRolloverDay === "string" ? incoming.lastRolloverDay : "";
  const sameRolloverDay = aRoll === bRoll;

  const incomingHasNewerRollover = bRoll > aRoll;
  const newer = incomingHasNewerRollover ? incoming : existing;
  const older = incomingHasNewerRollover ? existing : incoming;

  const newerWeek = mondayWeekStartMs(newer.lastRolloverDay);
  const olderWeek = mondayWeekStartMs(older.lastRolloverDay);
  const sameWeek =
    sameRolloverDay ||
    (newerWeek !== null && olderWeek !== null && newerWeek === olderWeek);

  const newerDays = Array.isArray(newer.recentDays) ? newer.recentDays : [];
  const olderDays = Array.isArray(older.recentDays) ? older.recentDays : [];
  const olderById = new Map(olderDays.map((d) => [d.id, d]));

  let mergedDays = newerDays;
  if (sameWeek) {
    const newerIds = new Set(newerDays.map((d) => d.id));
    mergedDays = newerDays.map((d) => {
      const other = olderById.get(d.id);
      if (!other) return d;
      return {
        ...other,
        ...d,
        completed: Boolean(d.completed || other.completed),
        isFreezeUsed: Boolean(d.isFreezeUsed || other.isFreezeUsed),
      };
    });
    for (const d of olderDays) {
      if (!newerIds.has(d.id)) {
        mergedDays.push(d);
      }
    }
  }

  const aLesson = typeof existing.lastLessonDay === "string" ? existing.lastLessonDay : "";
  const bLesson = typeof incoming.lastLessonDay === "string" ? incoming.lastLessonDay : "";
  const latestLessonDay = aLesson >= bLesson ? aLesson : bLesson;

  if (sameRolloverDay) {
    const aCharges = Number(existing.numAvailableStreakCharges || 0);
    const bCharges = Number(incoming.numAvailableStreakCharges || 0);
    const aStreak = Number(existing.currentStreakLength || 0);
    const bStreak = Number(incoming.currentStreakLength || 0);
    let mergedCharges;
    if (aLesson !== bLesson) {
      mergedCharges = aLesson > bLesson ? aCharges : bCharges;
    } else if (aStreak !== bStreak) {
      mergedCharges = aStreak > bStreak ? aCharges : bCharges;
    } else {
      mergedCharges = Math.max(aCharges, bCharges);
    }

    const out = {
      ...existing,
      ...incoming,
      currentStreakLength: Math.max(aStreak, bStreak),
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
      numAvailableStreakCharges: mergedCharges,
      canIncreaseStreak: Boolean(existing.canIncreaseStreak && incoming.canIncreaseStreak),
      recentDays: mergedDays,
    };
    if (latestLessonDay) out.lastLessonDay = latestLessonDay;
    return out;
  }

  const olderIsLegacyPreRollover = !(
    typeof older.lastRolloverDay === "string" && older.lastRolloverDay.length > 0
  );
  const olderLessonSameAsNewerRoll =
    typeof older.lastLessonDay === "string" && older.lastLessonDay === newer.lastRolloverDay;
  const newerRollMs = parseDayKeyUtcMs(newer.lastRolloverDay);
  const olderLessonMs = parseDayKeyUtcMs(older.lastLessonDay);
  const olderLessonDeltaMs =
    newerRollMs !== null && olderLessonMs !== null ? newerRollMs - olderLessonMs : null;
  const olderLessonGreater =
    typeof older.lastLessonDay === "string" &&
    older.lastLessonDay > (typeof newer.lastLessonDay === "string" ? newer.lastLessonDay : "");
  const olderHasNewerActiveLesson =
    olderLessonGreater && olderLessonDeltaMs !== null && olderLessonDeltaMs <= 86_400_000;
  const olderHasFreezeProtectedStreak =
    olderLessonGreater &&
    olderLessonDeltaMs === 172_800_000 &&
    Number(older.currentStreakLength || 0) > 0 &&
    Number(older.numAvailableStreakCharges || 0) > 0;

  return {
    ...older,
    ...newer,
    currentStreakLength: olderIsLegacyPreRollover
      ? Math.max(Number(newer.currentStreakLength || 0), Number(older.currentStreakLength || 0))
      : olderHasNewerActiveLesson || olderHasFreezeProtectedStreak
        ? Number(older.currentStreakLength || 0)
        : Number(newer.currentStreakLength || 0),
    longestStreakDays: Math.max(
      Number(existing.longestStreakDays || 0),
      Number(incoming.longestStreakDays || 0)
    ),
    historicLongestStreakDays: Math.max(
      Number(existing.historicLongestStreakDays || 0),
      Number(incoming.historicLongestStreakDays || 0)
    ),
    problemsAttemptedToday: olderLessonSameAsNewerRoll
      ? Math.max(Number(newer.problemsAttemptedToday || 0), Number(older.problemsAttemptedToday || 0))
      : Number(newer.problemsAttemptedToday || 0),
    numAvailableStreakCharges: olderIsLegacyPreRollover
      ? Math.max(
          Number(newer.numAvailableStreakCharges || 0),
          Number(older.numAvailableStreakCharges || 0)
        )
      : olderHasNewerActiveLesson
        ? Number(older.numAvailableStreakCharges || 0)
        : olderHasFreezeProtectedStreak
          ? Number(older.numAvailableStreakCharges || 0) - 1
          : Number(newer.numAvailableStreakCharges || 0),
    canIncreaseStreak: olderLessonSameAsNewerRoll
      ? Boolean(newer.canIncreaseStreak && older.canIncreaseStreak)
      : Boolean(newer.canIncreaseStreak),
    lastLessonDay: latestLessonDay || undefined,
    lastRolloverDay: newer.lastRolloverDay,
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
