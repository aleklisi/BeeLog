# Design

## Context

See `proposal.md` — Why. The Queen Rearing view already has a client-side subview switcher backed by `queenRearingSubView` in `frontend/src/Types/Core.elm` and rendered in `frontend/src/Views/QueenRearing.elm`. The CSV export section is currently rendered above that switcher and above the batch detail branch, so it appears in every subview and in batch details. The export actions themselves are unchanged and live in `QueenRearing/Csv.elm` plus `Main.elm`.

## Goals / Non-Goals

**Goals:**

- Reuse the existing subview mechanism instead of introducing a new route or navigation entry.
- Move the complete export section (heading, description, both CSV actions, empty-state handling) into the new subview without changing export behavior.
- Keep the default subview and all other Queen Rearing actions unchanged.
- Preserve keyboard access, dark mode, i18n, and the existing `data-testid` contract for the CSV buttons.

**Non-Goals:**

- Persisting the selected subview, deep-linking directly to the export subview, or changing URL/back-button behavior.
- Changing CSV content, file names, generation logic, or download mechanics.
- Moving the per-batch Trello export or the „Zasoby” / „Wydajność” header actions.

## Decisions

- **Extend the existing enum instead of adding a new view.** Add `QRSubViewExport` to `QueenRearingSubView`; the switcher then remains a single component with four mutually exclusive buttons. A separate `QueenRearingExportView` would duplicate navigation state and conflict with the existing pattern.
- **Extract the export markup into a local `exportSection`.** Follow the existing `calendarSection` and `analyticsSection` pattern in `Views/QueenRearing.elm`, then render it only for `QRSubViewExport`. Today the markup is inline before the `detailId` case; moving it into the case removes it from batch details automatically.
- **Place the button after „Zestawienia”.** The request explicitly adds a fourth button; appending preserves the established order and avoids shifting existing muscle memory.
- **Keep `qr-export-series` and `qr-export-resources` identifiers.** Existing E2E tests and accessibility hooks rely on them; only their containing subview changes.
- **Track the selection in `SetQueenRearingSubView`.** Add a `QRSubViewExport -> trackFeatureUsedCmd "queen_rearing" "view_export"` branch, matching `view_calendar` and `view_analytics`. Tracking on selection (not on page load) keeps the event tied to an explicit user action.
- **Update E2E navigation rather than export assertions.** Tests must click `qr-view-export` before interacting with the CSV buttons; assertions about downloads and disabled states stay valid. Add coverage that the export section is absent from other subviews and from batch details.

## Risks / Trade-offs

- **Existing E2E tests assume export is immediately visible** → Update the navigation steps and add an explicit absence assertion so the move is verified, not just tolerated.
- **Four buttons may wrap on narrow screens** → Reuse the existing `flex` switcher classes; verify wrapping in the mobile E2E viewport without adding horizontal scrolling.
- **Users may look for export in the old place** → The new button is labeled „Eksport” and uses the existing subview styling; no data or capability is lost.
- **Each subview click can emit telemetry** → This matches the existing `view_calendar` / `view_analytics` behavior; no new deduplication is introduced.

## Migration Plan

No data migration. Deploying the UI change is sufficient; existing CSVs and Firestore data are untouched. Rollback means moving the export section back above the switcher and removing the enum variant, button, and telemetry branch.
