# Main Navigation Specification

## Purpose

Provides a consistent main menu for navigating BeeLog's primary views, settings, and sign-out while respecting each user's enabled modules.

## Requirements

### Requirement: Open and operate the main menu
The application SHALL provide a three-line menu button that opens and closes the primary navigation menu and is usable by keyboard and touch.

#### Scenario: Open and close the menu
- **WHEN** a signed-in user activates the menu button
- **THEN** the menu opens, exposes its navigation entries, and reports its expanded state; activating it again closes the menu

#### Scenario: Operate the menu with a keyboard
- **WHEN** a signed-in user navigates to the menu button with a keyboard and activates it
- **THEN** the menu opens and its entries can be reached and activated by keyboard

### Requirement: Show enabled primary views
The main menu SHALL show Queen Rearing, Mating Apiaries, and Commercial Apiaries only when the corresponding module is enabled for the signed-in user. Queen Rearing SHALL be shown only when the module is available and enabled.

#### Scenario: Show only enabled modules
- **GIVEN** mating and commercial apiaries are enabled and queen rearing is disabled
- **WHEN** the user opens the main menu
- **THEN** the menu shows Mating Apiaries and Commercial Apiaries and omits Queen Rearing

#### Scenario: Open an enabled view
- **GIVEN** a primary view is enabled
- **WHEN** the user selects its menu entry
- **THEN** the application opens that view

### Requirement: Keep settings and logout available
The main menu SHALL always show Settings and Logout to a signed-in user, including when every optional module is disabled.

#### Scenario: Settings remain available without optional modules
- **GIVEN** all optional modules are disabled
- **WHEN** the user opens the main menu
- **THEN** Settings and Logout remain visible and Settings can be opened

#### Scenario: Sign out from the menu
- **WHEN** the user selects Logout
- **THEN** the application signs the user out

### Requirement: Keep Performance available to signed-in users
The main menu SHALL always show Performance to a signed-in user, independent of enabled optional modules.

#### Scenario: Performance remains available without optional modules
- **GIVEN** Queen Rearing, Mating Apiaries, and Commercial Apiaries are disabled
- **WHEN** the user opens the main menu
- **THEN** Performance remains visible alongside Settings and Logout
- **AND** selecting Performance opens the apiary performance tab with the default 90-day period

### Requirement: Handle disabling the current view
When a user disables the module for the currently open primary view, the application SHALL leave that view and open an enabled primary view or Settings.

#### Scenario: Disable the currently open module
- **GIVEN** the user is viewing Mating Apiaries
- **WHEN** the user disables Mating Apiaries in Settings
- **THEN** the application leaves that view and opens an enabled primary view or Settings

### Requirement: Keep a session navigation history
The authenticated application SHALL record successful forward navigation between authenticated views in a most-recent-first in-memory history capped at 20 entries and push a URL entry for the target route (replacing it for action redirects). Public and login views SHALL NOT be recorded, navigating to the displayed view SHALL NOT duplicate an entry, and the history SHALL be cleared on sign-in and sign-out.

#### Scenario: Record a projection before opening a detail
- **GIVEN** a signed-in user is viewing a trutowisko projection
- **WHEN** the user opens one of its mating hives
- **THEN** the trutowisko projection is recorded as the previous view
- **AND** the URL addresses the mating hive detail route

#### Scenario: Do not duplicate the current view
- **GIVEN** a signed-in user is viewing the Mating Apiaries list
- **WHEN** the user selects Mating Apiaries again
- **THEN** the history does not gain another Mating Apiaries entry
- **AND** no duplicate URL entry is pushed

#### Scenario: Exclude public and login views
- **GIVEN** a signed-out user is viewing a public profile or the login screen
- **WHEN** any navigation occurs
- **THEN** those views are not added to the authenticated navigation history

#### Scenario: Clear history on sign-out
- **GIVEN** a signed-in user has a non-empty navigation history
- **WHEN** the user signs out
- **THEN** the navigation history is empty

### Requirement: Return to the previously visited view
Every in-app back control on an authenticated view SHALL navigate to the most recently recorded view. Back navigation SHALL NOT add the view being left to the history, so repeated back actions walk the recorded chain instead of cycling between two views.

#### Scenario: Return from a mating hive to its projection
- **GIVEN** a signed-in user opened a mating hive from a trutowisko projection
- **WHEN** the user activates back on the mating hive detail
- **THEN** that trutowisko projection is displayed

#### Scenario: Return from a To-Do target
- **GIVEN** a signed-in user opened the To-Do list and then opened a hive, mating hive, rearing batch, or projection from it
- **WHEN** the user activates back on the opened view
- **THEN** the To-Do list is displayed

#### Scenario: Return from a section opened from a projection
- **GIVEN** a signed-in user opened a trutowisko projection from the Mating Apiaries list
- **WHEN** the user activates back on the projection
- **THEN** the Mating Apiaries list is displayed

#### Scenario: Return from Settings to the previous view
- **GIVEN** a signed-in user opened Settings from a commercial hive list
- **WHEN** the user activates back in Settings
- **THEN** the commercial hive list is displayed

#### Scenario: Return from Performance to its source
- **GIVEN** a signed-in user opened Performance from a trutowisko projection
- **WHEN** the user activates back in Performance
- **THEN** the trutowisko projection is displayed

### Requirement: Return a detail to its containing projection when history is empty
When the navigation history is empty, a hive or mating hive detail SHALL return to the projection of the apiary where the object currently resides.

#### Scenario: Open a mating hive from NFC with empty history
- **GIVEN** a user opens a mating hive directly from an NFC link and no previous view exists
- **WHEN** the user activates back
- **THEN** the mating apiary where the mating hive currently resides is displayed

#### Scenario: Open a commercial hive from a deep link with empty history
- **GIVEN** a user opens a commercial hive directly from a deep link and no previous view exists
- **WHEN** the user activates back
- **THEN** the commercial apiary where the hive currently resides is displayed

### Requirement: Return to the default parent when history is empty
When the navigation history is empty, the remaining back controls SHALL use their existing default parent: projections, To-Do, Settings, and Performance return to the Apiaries list, a rearing batch returns to the Queen Rearing view, a queen-rearing resource detail returns to the resources list, and the resources list returns to the Queen Rearing view.

#### Scenario: Open a projection with empty history
- **GIVEN** a user opens a trutowisko or commercial apiary projection and no previous view exists
- **WHEN** the user activates back
- **THEN** the Apiaries list is displayed

#### Scenario: Open a rearing batch with empty history
- **GIVEN** a user opens a rearing batch and no previous view exists
- **WHEN** the user activates back
- **THEN** the Queen Rearing view is displayed

### Requirement: Replace stale history after action redirects
When an action redirects away from a detail view whose subject moved or was deleted, the redirect SHALL replace the current history entry instead of recording the stale detail.

#### Scenario: Move a mating hive from its detail
- **GIVEN** a user opens a mating hive from a trutowisko projection and moves it to another mating apiary
- **WHEN** the application redirects to the source projection and the user activates back
- **THEN** the source projection's parent is displayed and the moved hive detail is not reopened

#### Scenario: Delete an open rearing batch
- **GIVEN** a user deletes a rearing batch from its detail view
- **WHEN** the application redirects to the Queen Rearing view
- **THEN** the deleted batch detail is not the back target

### Requirement: Keep back controls and browser routing unchanged
The change SHALL NOT add back controls to primary views and SHALL NOT remove existing back controls. Browser Back and Forward SHALL navigate between URL entries: the current route SHALL be reparsed from the URL and the corresponding view restored; browser Back SHALL consume the matching head of the in-app navigation history when present.

#### Scenario: Primary views keep their current controls
- **GIVEN** a signed-in user is viewing the Apiaries, Mating Apiaries, Commercial Apiaries, or Queen Rearing primary view
- **THEN** no new back control is added by this capability

#### Scenario: Browser Back remains unchanged
- **WHEN** the user activates the browser Back button
- **THEN** the application navigates by URL entries (reparsing the previous URL), not by the in-app navigation history alone
- **AND** the in-app history mirror is consumed to stay in sync when its head matches the restored view

#### Scenario: Browser Back returns to the previous URL view
- **GIVEN** a signed-in user opened a public profile from the public directory (URL `/nasze-pasieki` → `/<slug>`)
- **WHEN** the user activates the browser Back button
- **THEN** the public directory view is displayed and the URL is `/nasze-pasieki`
- **AND** the user can then use browser Forward to return to the public profile

### Requirement: Clear history when a module is disabled
When any optional module is disabled, the navigation history SHALL be cleared so back navigation cannot land in a hidden module. Re-enabling a module SHALL NOT restore previous entries.

#### Scenario: Disable the module of a recorded projection
- **GIVEN** the navigation history contains a trutowisko projection
- **WHEN** the user disables Mating Apiaries in Settings
- **THEN** the navigation history is empty and back does not reopen the hidden projection
