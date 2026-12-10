// Pure helpers for denormalized apiary counters.
//
// The same functions are used by the browser data layer (frontend/src/index.js)
// and by the Playwright specs, so the counter arithmetic can be verified
// without a running Firestore instance.

export const ULIK_STATES = [
  "bezmatek",
  "z_matecznikiem",
  "matka_wygryziona",
  "pnu",
  "matka_czerwi",
  "punc",
  "pusty_ulik"
];

export function emptySummary() {
  return { hiveCount: 0, ulikCount: 0, ulikStateCounts: {}, frameTypeCounts: {} };
}

function toInt(value) {
  const parsed = Number(value);
  return Number.isFinite(parsed) && parsed > 0 ? Math.floor(parsed) : 0;
}

function copyCounts(source) {
  if (!source || typeof source !== "object") return {};
  const result = {};
  Object.keys(source).forEach((key) => {
    if (key) result[key] = toInt(source[key]);
  });
  return result;
}

export function summaryFromDocument(data) {
  const source = data || {};
  return {
    hiveCount: toInt(source.hiveCount),
    ulikCount: toInt(source.ulikCount),
    ulikStateCounts: copyCounts(source.ulikStateCounts),
    frameTypeCounts: copyCounts(source.frameTypeCounts)
  };
}

export function hasSummaryCounters(data) {
  return Boolean(data) && (typeof data.hiveCount === "number" || typeof data.ulikCount === "number");
}

export function isMatingApiary(apiaryType) {
  return apiaryType === "trutowisko";
}

// Returns the summary counters that a child document contributes.
// `before` is the previous document data (or null on create), `after` is the
// new document data (or null on delete).
export function childContribution(apiaryType, before, after) {
  const doc = after || before || {};
  if (isMatingApiary(apiaryType) || doc.state !== undefined) {
    const state = doc.state || "bezmatek";
    return { kind: "ulik", state, frameType: "" };
  }
  return { kind: "hive", state: "", frameType: doc.frameType || "" };
}

export function deltaForChange(apiaryType, before, after) {
  const delta = { hiveCount: 0, ulikCount: 0, ulikStateCounts: {}, frameTypeCounts: {} };
  const previous = before ? childContribution(apiaryType, before, before) : null;
  const next = after ? childContribution(apiaryType, after, after) : null;

  if (previous && previous.kind === "ulik") {
    delta.ulikCount -= 1;
    delta.ulikStateCounts[previous.state] = (delta.ulikStateCounts[previous.state] || 0) - 1;
  } else if (previous && previous.kind === "hive") {
    delta.hiveCount -= 1;
    if (previous.frameType) {
      delta.frameTypeCounts[previous.frameType] = (delta.frameTypeCounts[previous.frameType] || 0) - 1;
    }
  }

  if (next && next.kind === "ulik") {
    delta.ulikCount += 1;
    delta.ulikStateCounts[next.state] = (delta.ulikStateCounts[next.state] || 0) + 1;
  } else if (next && next.kind === "hive") {
    delta.hiveCount += 1;
    if (next.frameType) {
      delta.frameTypeCounts[next.frameType] = (delta.frameTypeCounts[next.frameType] || 0) + 1;
    }
  }

  return delta;
}

export function deltaForMove(sourceApiaryType, targetApiaryType, child) {
  return {
    source: deltaForChange(sourceApiaryType, child, null),
    target: deltaForChange(targetApiaryType, null, child)
  };
}

export function applyDelta(summary, delta) {
  const base = summaryFromDocument(summary);
  const next = {
    hiveCount: Math.max(0, base.hiveCount + toInt(delta.hiveCount)),
    ulikCount: Math.max(0, base.ulikCount + toInt(delta.ulikCount)),
    ulikStateCounts: { ...base.ulikStateCounts },
    frameTypeCounts: { ...base.frameTypeCounts }
  };
  Object.keys(delta.ulikStateCounts || {}).forEach((state) => {
    next.ulikStateCounts[state] = Math.max(0, (next.ulikStateCounts[state] || 0) + delta.ulikStateCounts[state]);
  });
  Object.keys(delta.frameTypeCounts || {}).forEach((frameType) => {
    next.frameTypeCounts[frameType] = Math.max(0, (next.frameTypeCounts[frameType] || 0) + delta.frameTypeCounts[frameType]);
  });
  return next;
}

// Converts a delta into Firestore dot-path increments suitable for update().
export function deltaToIncrements(delta) {
  const updates = {};
  if (delta.hiveCount) updates.hiveCount = delta.hiveCount;
  if (delta.ulikCount) updates.ulikCount = delta.ulikCount;
  Object.keys(delta.ulikStateCounts || {}).forEach((state) => {
    if (delta.ulikStateCounts[state]) updates[`ulikStateCounts.${state}`] = delta.ulikStateCounts[state];
  });
  Object.keys(delta.frameTypeCounts || {}).forEach((frameType) => {
    if (delta.frameTypeCounts[frameType]) updates[`frameTypeCounts.${frameType}`] = delta.frameTypeCounts[frameType];
  });
  return updates;
}
