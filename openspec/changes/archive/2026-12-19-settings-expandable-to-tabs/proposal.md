# Proposal

## Why

The main Settings view currently uses expandable/collapsible sections for each settings category (Public Profile, General, Commercial Apiaries, Varroa Monitoring, Mating Apiaries, Queen Rearing). This pattern is inconsistent with other views in the application (Commercial Hive Detail, Commercial Apiary, Mating Apiary) which use a tab bar for navigation between settings and other content. Converting to tabs will provide a consistent UX across the application, better discoverability of settings categories, and improved mobile usability (no horizontal overflow, consistent 44px touch targets).

## What Changes

- Replace expandable sections in the main Settings view with a tab bar at the top
- Each current section becomes a tab: Public Profile, General, Commercial Apiaries, Varroa Monitoring, Mating Apiaries, Queen Rearing
- Tab bar follows the same pattern as `ustawienia-pasiek-i-trutowisk-zakladki` and `commercial-hive-detail-tabs` specs:
  - Session-only tab state (resets on re-entry)
  - Keyboard accessible with `aria-selected`/`role="tab"`
  - Responsive wrapping on narrow screens (≤375px)
  - 44px minimum touch targets
  - Dark mode support
  - PL/EN translations for all tab labels
- Default active tab: "Public Profile" (first tab)
- Each tab content renders the corresponding section's current form content
- Remove expand/collapse toggle icons and `expandedSettingsSections` model field
- Update tests to verify tab behavior

## Capabilities

### Modified Capabilities

- `ui-ux-settings`: The requirements for expandable sections will change to tab-based navigation. The delta spec will specify the new tab bar behavior, responsive requirements, and accessibility requirements replacing the current expandable section requirements.

## Impact

**Affected code:**
- `frontend/src/Views/Settings.elm` - Main view implementation
- `frontend/src/Update/Settings.elm` - Update messages for tab switching
- `frontend/src/Types/Core.elm` - Model changes (remove `expandedSettingsSections`, add `activeSettingsTab`)
- `frontend/src/I18n/Settings.elm` - Add tab label translations
- `frontend/tests/SettingsTabsTest.elm` - New test suite for tab behavior (replace or extend existing)

**Dependencies:**
- Follows patterns established in `ustawienia-pasiek-i-trutowisk-zakladki` and `commercial-hive-detail-tabs`
- Uses existing `Ui` components and styling conventions
- No Firestore/schema changes required