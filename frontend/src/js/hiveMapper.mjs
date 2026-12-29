export function mapHiveDoc(docSnap, apiaryId, baseUrl) {
    const data = docSnap.data();
    return {
        id: docSnap.id,
        apiaryId: apiaryId,
        name: data.name || "",
        hiveType: data.hiveType || "korpusowy",
        frameType: data.frameType || "Wielkopolska",
        broodFrameType: data.broodFrameType || "Wielkopolska",
        broodFrameCount: data.broodFrameCount !== undefined ? data.broodFrameCount : 10,
        maxBroodFrames: data.maxBroodFrames !== undefined ? data.maxBroodFrames : 24,
        hasSuper: data.hasSuper === true || data.hasSuper === 'true',
        superFrameType: data.superFrameType || "Wielkopolska 1/2",
        superCount: data.superCount !== undefined ? data.superCount : 1,
        superFrameCount: data.superFrameCount !== undefined ? data.superFrameCount : 10,
        maxSuperFrames: data.maxSuperFrames !== undefined ? data.maxSuperFrames : 18,
        nfcLink: data.nfcLink || data.nfcTagId || (baseUrl + '#hive/' + apiaryId + '/' + docSnap.id),
        queen: data.queen || { hasOpalit: false, color: "biały", number: "" },
        pollenTrap: data.pollenTrap || "brak",
        pollenTrapSince: data.pollenTrapSince || "",
        lastPollenCollectionDate: data.lastPollenCollectionDate || "",
        order: data.order !== undefined ? data.order : 0,
        korpusy: data.korpusy || [{ id: "1", hasQueen: false, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
        usesWorkFrame: data.usesWorkFrame === true || data.usesWorkFrame === 'true',
        workFrameEnabledAt: data.workFrameEnabledAt || "",
        lastWorkFrameSection: data.lastWorkFrameSection !== undefined ? data.lastWorkFrameSection : 0,
        lastWorkFrameCutDate: data.lastWorkFrameCutDate || "",
        breedingEvaluationEnabled: data.breedingEvaluationEnabled === true || data.breedingEvaluationEnabled === 'true',
        varroaMonitoringEnabled: data.varroaMonitoringEnabled === true || data.varroaMonitoringEnabled === 'true',
        isActive: data.isActive !== false
    };
}
