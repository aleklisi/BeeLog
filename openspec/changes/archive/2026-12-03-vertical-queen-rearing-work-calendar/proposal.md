# Proposal: Vertical Queen Rearing Work Calendar Layout

## Why

Currently, the queen-rearing work calendar displays the week view with days in a horizontal arrangement. This can be cramped and difficult to navigate or read on mobile devices or smaller viewports when multiple tasks fall on the same day. Shifting to a vertical layout—where consecutive days are displayed vertically (one below another) and tasks for each day are listed as a vertical stack (one event under another)—improves readability, scannability, and mobile usability.

## What Changes

- Modify the Queen Rearing Work Calendar week view (`QueenRearing.elm`) to display days in a vertical stack (top to bottom) rather than horizontally.
- Update the layout of daily tasks/events within each day container to be a vertical list (one event under another).
- Ensure styling (`styles.css`) supports responsive, clean vertical alignment of days and tasks.

## Capabilities

### New Capabilities
- None

### Modified Capabilities
- `queen-rearing`: Update the work calendar view requirements to specify vertical day stacking and vertical task listing for week views.

## Impact

- Frontend Elm views (`frontend/src/Views/QueenRearing.elm`)
- Styling (`frontend/src/styles.css`)
- Unit tests (`frontend/tests/QueenRearingTest.elm`)
