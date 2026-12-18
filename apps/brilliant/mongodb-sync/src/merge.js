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
      0,
      finiteNum(a.totalAnswered, 0),
      finiteNum(b.totalAnswered, 0)
    );
    const correctCount = Math.min(
      totalAnswered,
      Math.max(0, finiteNum(a.correctCount, 0), finiteNum(b.correctCount, 0))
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
    const percentComplete = Math.min(
      1,
      Math.max(0, finiteNum(a.percentComplete, 0), finiteNum(b.percentComplete, 0))
    );
    merged[slug] = {
      percentComplete,
      completedNodeSlugs,
    };
  }
  return merged;
}

const DEFAULT_USER_FIELDS = {
  id: "",
  username: "",
  firstName: "Mèo Con",
  lastName: "",
  email: "",
  age: 18,
  avatarColorScheme: "pink",
  isPremium: true,
  isProvisional: false,
  isStaff: false,
  enableSoundEffects: true,
  enableHaptics: true,
  hasUnlockedLeagues: true,
  xpNeededToJoinLeagues: 0,
  welcomeToLeaguesDismissed: true,
  totalXP: 0,
};

const DEFAULT_NUX_CHOICES = {
  interests: [],
  topic: "topic-math",
  comfortLevel: "basic-algebra",
  dailyGoalMinutes: 10,
  habitTime: "Morning",
  recommendedLearningPathSlug: "toan-hoc",
  notificationsEnabled: false,
};

const DEFAULT_STREAK_STATS = {
  currentStreakLength: 0,
  longestStreakDays: 0,
  historicLongestStreakDays: 0,
  canIncreaseStreak: true,
  canShowStreakAnimation: false,
  numAvailableStreakCharges: 1,
  maxNumStreakCharges: 3,
  streakGoalLength: 3,
  problemsAttemptedToday: 0,
  problemsRequiredToday: 3,
  streakChargeEndstateDisplay: true,
  recentDays: [],
};

const DEFAULT_NOTIFICATION_PREFERENCES = {
  streakReminderEnabled: true,
  streakAlertEnabled: true,
  leaguesUpdatesEnabled: true,
  leaguesAlertsEnabled: true,
  weeklyUpdatesEnabled: true,
  reminderHour: 19,
  reminderMinute: 0,
};

function isPlainObject(value) {
  return Boolean(value && typeof value === "object" && !Array.isArray(value));
}

function finiteNum(value, fallback = 0) {
  const n = Number(value);
  return Number.isFinite(n) ? n : fallback;
}

function pickAllowedUserFields(raw) {
  if (!isPlainObject(raw)) return {};
  const picked = {};
  for (const key of Object.keys(DEFAULT_USER_FIELDS)) {
    if (!Object.prototype.hasOwnProperty.call(raw, key) || raw[key] === undefined) {
      continue;
    }
    const expected = typeof DEFAULT_USER_FIELDS[key];
    const val = raw[key];
    if (expected === "string" && typeof val === "string") {
      picked[key] = val;
    } else if (expected === "boolean" && typeof val === "boolean") {
      picked[key] = val;
    } else if (expected === "number") {
      const n = Number(val);
      if (Number.isFinite(n)) {
        picked[key] = Math.max(0, n);
      }
    }
  }
  return picked;
}

export function validateUserSyncPayload(payload) {
  if (!isPlainObject(payload)) {
    throw Object.assign(new Error("Invalid user sync payload"), { statusCode: 400 });
  }
  const objectFields = ["user", "nuxChoices", "streakStats", "courseProgress", "subjectStats", "notificationPreferences"];
  for (const field of objectFields) {
    if (payload[field] !== undefined && payload[field] !== null && !isPlainObject(payload[field])) {
      throw Object.assign(new Error(`Field '${field}' must be an object`), { statusCode: 400 });
    }
  }
  if (payload.completedNodeKeys !== undefined && !Array.isArray(payload.completedNodeKeys)) {
    throw Object.assign(new Error("Field 'completedNodeKeys' must be an array"), { statusCode: 400 });
  }
  if (payload.user) {
    for (const key of ["totalXP", "age", "xpNeededToJoinLeagues"]) {
      if (payload.user[key] !== undefined && !Number.isFinite(Number(payload.user[key]))) {
        throw Object.assign(new Error(`Field 'user.${key}' must be a finite number`), { statusCode: 400 });
      }
    }
  }
  for (const key of ["completedLessonsCount", "bestCombo"]) {
    if (payload[key] !== undefined && !Number.isFinite(Number(payload[key]))) {
      throw Object.assign(new Error(`Field '${key}' must be a finite number`), { statusCode: 400 });
    }
  }
  if (payload.subjectStats) {
    for (const [subject, stat] of Object.entries(payload.subjectStats)) {
      if (!isPlainObject(stat)) {
        throw Object.assign(new Error(`subjectStats['${subject}'] must be an object`), { statusCode: 400 });
      }
    }
  }
}

export function mergeUserSyncRecord(existing, incoming, nowIso = new Date().toISOString()) {
  if (!isPlainObject(incoming)) {
    throw Object.assign(new Error("Invalid user sync payload"), { statusCode: 400 });
  }

  if (incoming.forceReset === true || !existing) {
    const cleanUser = {
      ...DEFAULT_USER_FIELDS,
      ...pickAllowedUserFields(incoming.user),
    };
    return {
      syncUserId: incoming.syncUserId,
      deviceId: typeof incoming.deviceId === "string" ? incoming.deviceId : existing?.deviceId || "",
      user: cleanUser,
      nuxChoices: {
        ...DEFAULT_NUX_CHOICES,
        ...(isPlainObject(incoming.nuxChoices) ? incoming.nuxChoices : {}),
      },
      streakStats: {
        ...DEFAULT_STREAK_STATS,
        ...(isPlainObject(incoming.streakStats) ? incoming.streakStats : {}),
      },
      completedLessonsCount: Math.max(0, finiteNum(incoming.completedLessonsCount, 0)),
      completedNodeKeys: normalizeCompletedKeys(incoming.completedNodeKeys),
      courseProgress: mergeCourseProgress({}, isPlainObject(incoming.courseProgress) ? incoming.courseProgress : {}),
      enrolledLearningPathSlug: typeof incoming.enrolledLearningPathSlug === "string" ? incoming.enrolledLearningPathSlug : "",
      subjectStats: isPlainObject(incoming.subjectStats) ? mergeSubjectStats({}, incoming.subjectStats) : {},
      bestCombo: Math.max(0, finiteNum(incoming.bestCombo, 0)),
      notificationPreferences: {
        ...DEFAULT_NOTIFICATION_PREFERENCES,
        ...(isPlainObject(incoming.notificationPreferences) ? incoming.notificationPreferences : {}),
      },
      clientUpdatedAt: typeof incoming.clientUpdatedAt === "string" && incoming.clientUpdatedAt ? incoming.clientUpdatedAt : nowIso,
      serverUpdatedAt: nowIso,
      revision: finiteNum(existing?.revision, 0) + 1,
    };
  }

  const incomingNewer =
    parseIsoDateMs(incoming.clientUpdatedAt) >= parseIsoDateMs(existing.clientUpdatedAt);

  const primaryProfile = pickAllowedUserFields(incomingNewer ? incoming.user : existing.user);
  const secondaryProfile = pickAllowedUserFields(incomingNewer ? existing.user : incoming.user);

  const mergedUser = {
    ...DEFAULT_USER_FIELDS,
    ...secondaryProfile,
    ...primaryProfile,
    totalXP: Math.max(
      0,
      finiteNum(existing.user?.totalXP, 0),
      finiteNum(incoming.user?.totalXP, 0)
    ),
    hasUnlockedLeagues: Boolean(
      existing.user?.hasUnlockedLeagues || incoming.user?.hasUnlockedLeagues
    ),
    xpNeededToJoinLeagues: Math.max(
      0,
      Math.min(
        finiteNum(existing.user?.xpNeededToJoinLeagues, 0),
        finiteNum(incoming.user?.xpNeededToJoinLeagues, 0)
      )
    ),
  };

  const chosenNux = incomingNewer
    ? (isPlainObject(incoming.nuxChoices) ? incoming.nuxChoices : existing.nuxChoices)
    : (isPlainObject(existing.nuxChoices) ? existing.nuxChoices : incoming.nuxChoices);
  const chosenNotif = incomingNewer
    ? (isPlainObject(incoming.notificationPreferences) ? incoming.notificationPreferences : existing.notificationPreferences)
    : (isPlainObject(existing.notificationPreferences) ? existing.notificationPreferences : incoming.notificationPreferences);
  const mergedStreak = mergeStreakStats(existing.streakStats, isPlainObject(incoming.streakStats) ? incoming.streakStats : null);

  return {
    syncUserId: existing.syncUserId || incoming.syncUserId,
    deviceId: typeof incoming.deviceId === "string" && incoming.deviceId ? incoming.deviceId : existing.deviceId || "",
    user: mergedUser,
    nuxChoices: {
      ...DEFAULT_NUX_CHOICES,
      ...(isPlainObject(chosenNux) ? chosenNux : {}),
    },
    streakStats: {
      ...DEFAULT_STREAK_STATS,
      ...(isPlainObject(mergedStreak) ? mergedStreak : {}),
    },
    completedLessonsCount: Math.max(
      0,
      finiteNum(existing.completedLessonsCount, 0),
      finiteNum(incoming.completedLessonsCount, 0)
    ),
    completedNodeKeys: normalizeCompletedKeys([
      ...(existing.completedNodeKeys || []),
      ...(Array.isArray(incoming.completedNodeKeys) ? incoming.completedNodeKeys : []),
    ]),
    courseProgress: mergeCourseProgress(existing.courseProgress, isPlainObject(incoming.courseProgress) ? incoming.courseProgress : {}),
    enrolledLearningPathSlug: incomingNewer
      ? (typeof incoming.enrolledLearningPathSlug === "string" && incoming.enrolledLearningPathSlug ? incoming.enrolledLearningPathSlug : existing.enrolledLearningPathSlug || "")
      : (existing.enrolledLearningPathSlug || (typeof incoming.enrolledLearningPathSlug === "string" ? incoming.enrolledLearningPathSlug : "")),
    subjectStats: mergeSubjectStats(existing.subjectStats, isPlainObject(incoming.subjectStats) ? incoming.subjectStats : {}),
    bestCombo: Math.max(
      0,
      finiteNum(existing.bestCombo, 0),
      finiteNum(incoming.bestCombo, 0)
    ),
    notificationPreferences: {
      ...DEFAULT_NOTIFICATION_PREFERENCES,
      ...(isPlainObject(chosenNotif) ? chosenNotif : {}),
    },
    clientUpdatedAt: incomingNewer
      ? (typeof incoming.clientUpdatedAt === "string" && incoming.clientUpdatedAt ? incoming.clientUpdatedAt : nowIso)
      : (existing.clientUpdatedAt || nowIso),
    serverUpdatedAt: nowIso,
    revision: finiteNum(existing.revision, 0) + 1,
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
