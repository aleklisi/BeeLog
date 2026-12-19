# Tasks

## 1. Model & Types

- [x] 1.1 Add `SettingsTab` union type to `Types/Core.elm` and replace `expandedSettingsSections : List SettingsSection` with `activeSettingsTab : SettingsTab` in Model. Verify: `make elm_test` compiles.
- [x] 1.2 Initialize `activeSettingsTab = TabPublicProfile` in `init` function (Types/Core.elm or Main.elm). Verify: Settings view opens on Public Profile tab.
- [x] 1.3 Add reset logic for `activeSettingsTab` when navigating to Settings view (in Update.elm navigation handler). Verify: Re-entering Settings resets to Public Profile tab.

## 2. Translations

- [x] 2.1 Add tab label translations to `I18n/Settings.elm` for PL and EN:
  - `tabPublicProfile`: "Profil publiczny" / "Public Profile"
  - `tabGeneral`: "Ogólne" / "General"
  - `tabCommercialApiaries`: "Pasieczyska towarowe" / "Commercial Apiaries"
  - `tabVarroaMonitoring`: "Monitorowanie warrozy" / "Varroa Monitoring"
  - `tabMatingApiaries`: "Trutowiska" / "Mating Apiaries"
  - `tabQueenRearing`: "Hodowla matek" / "Queen Rearing"
  Verify: `make elm_test` compiles; no missing translation warnings.

## 3. Messages

- [x] 3.1 Add `SwitchSettingsTab SettingsTab` message to `Update/Settings.elm` (or main Msg type). Remove `ToggleSettingsSection` if unused. Verify: `make elm_test` compiles.
- [x] 3.2 Add update case for `SwitchSettingsTab` setting `model.activeSettingsTab`. Verify: Tab switching works in REPL/manual test.

## 4. View - Tab Bar Component

- [x] 4.1 Create `settingsTabBar` function in `Views/Settings.elm` rendering:
  - `<div role="tablist" class="flex flex-wrap gap-2">`
  - One `<button role="tab" aria-selected=... class="settings-tab px-4 py-2 min-h-[44px]">` per tab
  - Active tab styled distinctly (e.g., `bg-blue-600 text-white` vs `bg-gray-100 dark:bg-gray-800`)
  - `onClick (SwitchSettingsTab tab)` handlers
  - `data-testid` attributes matching pattern: `settings-tab-public-profile`, etc.
  Verify: Tab bar renders with 6 tabs, correct labels, active state.
- [x] 4.2 Apply responsive styling: flex-wrap, min-width: 0, min-height: 44px, dark mode colors. Verify: At 375px, tabs wrap to multiple rows without horizontal overflow; touch targets ≥44px.
- [x] 4.3 Apply keyboard accessibility: visible focus ring, Enter/Space activation (native button behavior). Verify: Tab through tabs with keyboard, Enter activates.

## 5. View - Content Rendering

- [x] 5.2 Replace expandable section rendering with `case model.activeSettingsTab of` rendering only active tab's content. Reuse existing section content functions (`publicProfileSettings`, general settings, etc.). Verify: Each tab shows correct content; inactive tabs' content not in DOM.
- [x] 5.3 Remove `isExpanded`, `sectionToggleIcon`, `sectionHeader` helper functions (no longer needed). Verify: `make elm_test` compiles; no dead code warnings.
- [x] 5.4 Remove `expandedSettingsSections` references from view. Verify: Clean compile.

## 6. Tests

- [x] 6.1 Update `frontend/tests/SettingsTabsTest.elm` (or create new test file) with tests for:
  - Default tab is "Profil publiczny"
  - Tab order: Public Profile, General, Commercial Apiaries, Varroa Monitoring, Mating Apiaries, Queen Rearing
  - Tab labels in PL and EN
  - Clicking tab shows only that content
  - Switching tabs preserves no Firestore/localStorage writes (session-only)
  - Re-entering Settings resets to Public Profile
  - Responsive: tabs wrap at 375px, touch targets ≥44px
  - Accessibility: role="tablist", role="tab", aria-selected, keyboard navigation
  Verify: `make elm_test` passes all new tests.
- [x] 6.2 Remove/update old expandable section tests. Verify: No failing tests.

## 7. Integration & Verification

- [x] 7.1 Run full test suite: `make test_all`. Verify: All tests pass (elm_test, e2e_test, test_openspec).
- [x] 7.2 Manual verification: Open Settings view, check all 6 tabs work, content correct, responsive at 375px and 1280px, dark mode, PL/EN. Verify: All specs scenarios satisfied.

## Workflow follow-up

- [x] Archive the change after implementation is complete and tests pass.
- [x] Update CHANGELOG.md with the change summary.
- [x] Review README.md for any needed updates.