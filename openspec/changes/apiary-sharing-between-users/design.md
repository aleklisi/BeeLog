# Design

## Context

See `proposal.md` and `specs/apiary-sharing/spec.md`. Firestore rules currently authorize an apiary through its owner. Sharing must extend that boundary to apiary children and preserve private collaborator lists. The existing email allowlist may independently restrict all signed-in access.

## Goals / Non-Goals

**Goals:** Add owner-managed editor/viewer access, discover shared apiaries, and ensure Firestore remains the authoritative permission check.

**Non-Goals:** Email delivery, admin UI, sharing individual hives, ownership transfer, or UID-based identity mapping.

## Decisions

- Store collaborators under `pasieczyska/{apiaryId}/collaborators/{normalizedEmail}`. The email key supports the current Google identity and collection-group discovery; use `trim` plus lowercase consistently.
- Treat ownership as full access, editors as read/write for apiary content but not destructive or collaborator-management actions, and viewers as read-only. Only owners manage the full collaborator list; each collaborator may read only their own record and may remove it to leave.
- Enforce authorization in Firestore rules for the apiary and its child collections. Check null token email. Integrate the allowlist as an additional gate without auto-adding invitees.
- Discover shared apiaries with a `collaborators` collection-group query by normalized email and the required collection-group index; merge results with owned apiaries and deduplicate.
- Enforce the 10-person limit in UI/JS before writes for MVP. Firestore rules cannot count a subcollection safely without a counter field; accept the concurrent-invite race as a limitation rather than broadening the specified schema in this change.
- Do not show account-active status because reading other users' records would violate the privacy boundary. Explain that access is available on the invitee's next login.
- Permit editors to change the apiary name and order, but not apiary type, deletion, or collaborators. Do not transfer ownership. Email changes require a new invitation.

## Risks / Trade-offs

- **Email change disconnects the old collaborator key** → owner removes the old email and invites the new one.
- **Concurrent invitations can exceed the UI-enforced limit** → keep the limit visible and surface write errors; a transactional count is a separate schema decision.
- **Rule changes can accidentally broaden child access** → test owner/editor/viewer/outsider against every protected subcollection before rollout.
- **Allowlist and sharing rollouts are coupled** → provision invitees in the allowlist first when it is enabled.
