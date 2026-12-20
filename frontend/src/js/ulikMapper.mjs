export function mapUlikData(data, docId, apiaryId, baseUrl) {
    const chambers = data.chambers;
    return {
        id: docId,
        apiaryId: apiaryId,
        name: data.name || "",
        hiveType: data.hiveType || "Mini plus",
        hasQueen: !!data.hasQueen,
        queen: data.queen || { breedLine: "", hasOpalit: false, color: "", number: "" },
        state: data.state || "bezmatek",
        expectedHatchDate: data.expectedHatchDate || "",
        expectedMatingDate: data.expectedMatingDate || "",
        queenIntroducedAt: data.queenIntroducedAt || null,
        nfcLink: data.nfcLink || data.nfcTagId || (baseUrl + '#ulik/' + apiaryId + '/' + docId),
        order: data.order !== undefined ? data.order : 0,
        history: data.history || [],
        chambers,
        chambersCount: data.chambersCount !== undefined ? data.chambersCount : (Array.isArray(chambers) ? chambers.length : undefined)
    };
}

export function mapUlikDoc(docSnap, apiaryId, baseUrl) {
    return mapUlikData(docSnap.data(), docSnap.id, apiaryId, baseUrl);
}