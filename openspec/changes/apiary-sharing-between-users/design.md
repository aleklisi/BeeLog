# Design

## Context

See `proposal.md` and `specs/apiary-sharing/spec.md`. The application loads apiaries with one realtime query (`pasieczyska` where `adminId == uid`), then load hives/uliki from the top-level `hives` collection filtered by `apiaryId`. Hive subcollections (notes, history) authorize through the parent hive's `apiaryId`. Today every rules check resolves the apiary document with one `get()` (`ownsApiary`), so any sharing design must keep that cost flat.

Sharing writes no copies: an editor and the owner work on the same `hives` and `hives/{hiveId}/notes` documents. Only the authorization boundary changes.

The email allowlist may independently restrict all signed-in access.

## Goals / Non-Goals

**Goals:** owner-managed editor/viewer access, editors can edit every hive and ulik whose `apiaryId` belongs to the shared apiary, discovery of shared apiaries, and no measurable extra cost for users who neither share nor are invited.

**Non-Goals:** email delivery, admin UI, sharing individual hives, ownership transfer, UID-based identity mapping, new collections or indexes.

## Decisions

### Store membership on the apiary document

Add to `pasieczyska/{apiaryId}`:

- `memberEmails: array<string>` — normalized invitee emails (`trim` + lowercase), owner excluded, at most 10.
- `memberRoles: map<string, "editor" | "viewer">` — keys equal to `memberEmails`.

Missing fields mean "no collaborators", so existing apiaries need no migration. The owner stays in `adminId`.

Why not a subcollection: a `collaborators` subcollection costs one extra rules `get()` per apiary/hive/note request (including owner requests unless the rule branches short-circuit), N extra document reads to render the owner's list, a collection-group index, and a discovery collection-group query. The document fields cost none of these.

### Rules resolve at most one document per request

Apiary-document operations read the fields from `resource.data`/`request.resource.data` and need no `get()`. Operations on hives and hive subcollections resolve the apiary with one `get()`.

```
function normalizedEmail() {
  return request.auth != null && request.auth.token.email != null
    ? request.auth.token.email.lower() : null;
}
function apiaryData(apiaryId) {
  return get(/databases/$(database)/documents/pasieczyska/$(apiaryId)).data;
}
function isOwnerData(data) {
  return request.auth != null && data.adminId == request.auth.uid;
}
function roleFromData(data) {
  let email = normalizedEmail();
  let roles = data.get('memberRoles', {});
  return email != null && email in roles ? roles[email] : null;
}
function canReadData(data) {
  return isOwnerData(data) || roleFromData(data) in ['editor', 'viewer'];
}
function canEditData(data) {
  return isOwnerData(data) || roleFromData(data) == 'editor';
}
function isOwner(apiaryId) {
  return isOwnerData(apiaryData(apiaryId));
}
function memberRole(apiaryId) {
  return roleFromData(apiaryData(apiaryId));
}
function canReadApiary(apiaryId) {
  return isOwner(apiaryId) || memberRole(apiaryId) in ['editor', 'viewer'];
}
function canEditApiary(apiaryId) {
  return isOwner(apiaryId) || memberRole(apiaryId) == 'editor';
}
```

`get()` results are cached for the duration of one request, so child operations still make exactly one apiary document access call, as today.

- Apiary `read`: `canReadData(resource.data)`.
- Apiary `create`: authenticated user, `adminId == uid`, empty membership fields.
- Apiary `update`: `adminId` unchanged, plus either the owner (full update) or an editor limited by `affectedKeys().hasOnly(['name', 'hiveCount', 'ulikCount', 'ulikStateCounts', 'frameTypeCounts', 'summaryVersion', 'updatedAt'])` with membership fields unchanged. Membership validation for the owner: at most 10, unique, owner absent, `memberRoles.keys()` equal to `memberEmails`, roles in `['editor','viewer']`.
- Apiary `delete`: `isOwnerData(resource.data)`.
- `hives` create/read/update/delete: `canEditApiary` for writes, `canReadApiary` for reads, applied to `resource.data.apiaryId` and `request.resource.data.apiaryId` (moves require edit rights on source and target). Hive `adminId` must equal the apiary `adminId` and stay unchanged.
- `hives/{hiveId}/{allSubcollections=**}`: same read/write split resolved from the parent hive's `apiaryId`.
- Self-leave: a collaborator may update only `memberEmails`/`memberRoles`, removing exactly their own normalized email and no one else's.

### Discover shared apiaries with an automatic index

```
query(collection(db, 'pasieczyska'), where('memberEmails', 'array-contains', email))
```

No `orderBy`: results are sorted by `order` in JavaScript together with owned apiaries. This uses the automatic single-field array index, so `firestore.indexes.json` stays unchanged and the query cannot fall back to a collection scan.

Client aggregation:

- `ownedApiaries` from the existing listener and `sharedApiaries` from the new listener are merged by `id` (owned wins), each document gets `role = 'owner' | editor | viewer`, and the merged array is sent through the existing `apiariesReceived` port.
- The shared listener is created only for a signed-in user with an email. With zero shares the query returns no apiary documents.
- Shared apiaries reuse the stored summary counters. `fetchChildrenForApiary` is not called for them when counters exist, and `persistSummary` is skipped for read-only members.

### Membership writes

Invite, role change and removal run in one Firestore transaction that reads the latest apiary document and writes both `memberEmails` and `memberRoles`, so concurrent owner actions cannot leave the two fields inconsistent. Summary counters keep using `increment()`, so parallel hive edits by several editors never overwrite counts. Leaving an apiary is one `updateDoc` with `arrayRemove` and a deleted map key.

### UI

- The **Udostępnij** section appears in the apiary settings for the owner only: member list, add form with role select, role change and removal with confirmation.
- Non-owners see only their own role, the scope of access, and a leave action.
- Owner-only controls (delete apiary, type change, reordering, share settings) are hidden for shared apiaries. Reordering must send only owned apiaries.
- Sharing text explains that no email is sent and access starts at the invitee's next sign-in.

### Allowlist

The invite UI rejects an address that is not allowlisted when the allowlist state/address check can be performed (single `get` on `allowedEmails/{email}` once that capability exposes it). The binding control is the login gate from `allowed-emails-login-restriction`, which already denies data access to addresses outside the list. Rules do not iterate the member array to check the allowlist; this is recorded as a deliberate limitation.

## Performance analysis

| Concern | Today (owner only) | This design | Subcollection alternative |
| --- | --- | --- | --- |
| Rules document accesses per apiary document operation | 0 (`resource.data`) | 0 | 1 (collaborator doc) |
| Rules document accesses per hive operation | 1 (`get` apiary) | 1 | 2 |
| Rules document accesses per note/history operation | 2 (`get` hive + apiary) | 2 | 3 |
| Extra reads to render collaborator settings | n/a | 0 (fields already in the apiary doc) | N collaborator documents + list |
| Discovery cost | n/a | one `array-contains` query per session; no apiary documents returned when there are no shares | collection-group query + index |
| New indexes | none | none | collection-group index on `collaborators.email` |
| Migration | n/a | none (missing fields = no members) | optional backfill of existing apiaries |
| Shared list child reads | n/a | none while summary counters exist | none while counters exist |
| Realtime listeners | 1 (owned) | 1 owned + 1 shared, merged in JS | same as this design |

The only unavoidable addition is one extra realtime query per signed-in user. It is an index seek that returns no apiary documents for users without shares, so it adds no document payload and no per-hive listeners. Users who never share and are never invited keep the current rules cost exactly.

Document growth is bounded by the 10-member limit (well under 1 KiB), which is negligible against the 1 MiB document limit and the existing summary counters.

## Risks / Trade-offs

- **Member list is readable by collaborators.** Firestore has no field-level read rules. The UI hides other emails; the technical exposure is accepted in exchange for one `get()` and zero extra reads. It is explicitly recorded as a product decision.
- **Rules cannot validate all array entries.** The rules enforce the limit, uniqueness, owner absence, role values and array/map consistency, but not email syntax of every entry; the client normalizes and validates, and a malformed entry can never match a signed-in token.
- **Concurrent membership writes** could lose an invite if two owner sessions write the whole fields without a transaction; the transaction keeps the pair consistent.
- **Self-leave logic is easy to over-permit.** Rules tests must cover attempts to remove another member or modify other fields in the same update.
- **Editors could hit the summary write path.** `persistSummary` must be skipped for viewers and for users without edit rights so it does not produce permission-denied noise.
- **Allowlist invites are UI-gated, not rule-gated.** The login gate is authoritative; without an allowlist entry the invitee cannot reach any data.
- **Email changes disconnect the old member key** → owner removes the old address and invites the new one.
- **Shared apiaries are not reordered by the invitee.** Their order follows the owner's `order`; the reorder action stays owner-only.

## Rollout

1. Deploy rules and client together: the new rules accept existing documents (empty membership) and the new client hides member fields from users without shares.
2. No data backfill or index deployment is required.
3. Verify the owner/editor/viewer/outsider matrix with `make rules_test`, and discovery/merge with `make elm_test` and `make e2e_test`.
4. At archive time, edit the main `firestore-access-control` Purpose by hand: OpenSpec keeps the existing Purpose when a delta supplies a new one, so removing the stale "Collaborator sharing is not supported" sentence is a manual step.
