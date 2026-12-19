# Design

## Context

The current Settings view (`frontend/src/Views/Settings.elm`) uses expandable sections controlled by `model.expandedSettingsSections : List SettingsSection`. Each section has a header with a toggle icon (∨/∧) that triggers `ToggleSettingsSection` message. The sections are: `SectionPublicProfile`, `SectionOgolne`, `SectionPasieczyskaTowarowe`, `SectionMonitorowanieWarrozy`, `SectionTrutowiska`, `SectionQueenRearing`.

The tab pattern is already established in:
- `ustawienia-pasiek-i-trutowisk-zakladki` (commercial apiary & mating apiary views)
- `commercial-hive-detail-tabs` (commercial hive detail view)

These use a session-only `subView` field in Model (e.g., `commercialHiveSubView`, `matingApiarySubView`) with tab buttons having `role="tab"`, `aria-selected`, and responsive wrapping.

## Goals / Non-Goals

**Goals:**
- Replace expandable sections with a tab bar at the top of Settings view
- Follow existing tab patterns for accessibility, responsiveness, dark mode, i18n
- Keep tab state session-only (reset on re-entry)
- Default to "Public Profile" tab
- Reuse existing section content rendering functions

**Non-Goals:**
- No Firestore/schema changes
- No changes to Settings translations content (only add tab labels)
- No changes to other views' tab implementations
- No persistent tab state (localStorage, Firestore)

## Decisions

### 1. Model: Add `activeSettingsTab` field, remove `expandedSettingsSections`
- **Choice**: Add `activeSettingsTab : SettingsTab` to Model, remove `expandedSettingsSections : List SettingsSection`
- **Rationale**: Matches pattern in `commercialHiveSubView` / `matingApiarySubView`. Single active tab is simpler than tracking multiple expanded sections.
- **Alternative considered**: Keep both and migrate gradually. Rejected - adds complexity without benefit.

### 2. Tab type definition
```elm
type SettingsTab
    = TabPublicProfile
    | TabGeneral
    | TabCommercialApiaries
    | TabVarroaMonitoring
    | TabMatingApiaries
    | TabQueenRearing
```
- **Rationale**: Explicit union type matches `CHSubView` / `MatingSubView` patterns. Enables exhaustive matching in view and update.

### 3. Messages: Add `SwitchSettingsTab SettingsTab`
- **Choice**: Single message `SwitchSettingsTab SettingsTab` replaces `ToggleSettingsSection SettingsSection`
- **Rationale**: Simpler than separate toggle messages. Matches `ToggleCommercialSubView` / `ToggleMatingSubView`.

### 4. View: Tab bar component
- **Choice**: Create `settingsTabBar` function rendering `<div role="tablist">` with `<button role="tab" aria-selected=...>` elements
- **Rationale**: Reuses accessibility pattern from `ustawienia-pasiek-i-trutowisk-zakladki` tests. Wrap in flex container with `flex-wrap: wrap` for responsive behavior.

### 5. View: Conditional content rendering
- **Choice**: Use `case model.activeSettingsTab of` to render only active tab's content
- **Rationale**: Matches existing pattern. Avoids rendering all sections (performance, DOM size).

### 6. Translations: Add tab labels to `I18n.Settings`
- **Choice**: Add `tabPublicProfile`, `tabGeneral`, `tabCommercialApiaries`, `tabVarroaMonitoring`, `tabMatingApiaries`, `tabQueenRearing` to `SettingsTranslations`
- **Rationale**: Consistent with existing translation structure. Tab labels need PL/EN.

### 7. Default tab initialization
- **Choice**: Initialize `activeSettingsTab = TabPublicProfile` in `init` / when navigating to Settings
- **Rationale**: First tab as default matches commercial apiary ("Ule") and commercial hive ("Stan ula i notatki") patterns.

### 8. Reset on navigation
- **Choice**: Reset `activeSettingsTab = TabPublicProfile` when navigating TO Settings view (in `Update.Settings` or navigation handler)
- **Rationale**: Matches "session-only state with reset on re-entry" requirement from specs.

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Existing tests for expandable sections will break | Update `SettingsTabsTest.elm` with new tab tests; remove section expansion tests |
| `expandedSettingsSections` used elsewhere in Model/Update | Search codebase - only used in Settings view. Remove all references. |
| Tab bar overflow on very narrow screens | Use `flex-wrap: wrap`, `min-width: 0` on buttons, test at 320px |
| Missing translations for new tab labels | Add to `I18n.Settings` for both PL and EN before implementation |
| Keyboard navigation regression | Copy `role="tablist"`/`role="tab"`/`aria-selected` pattern from existing tab tests |