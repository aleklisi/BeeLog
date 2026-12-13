# Spec Delta: main-navigation

## Purpose

URL entries in the browser become a navigation surface alongside the existing in-app session history: forward navigation pushes URL entries, attribute redirects replace them, and browser Back/Forward reparse the URL and restore the corresponding view. The in-memory history (cap 20, exclusions, fallbacks, reset rules) remains the mirror that drives in-app back controls.

## MODIFIED Requirements

### Requirement: Keep a session navigation history
The authenticated application SHALL record successful forward navigation between authenticated views in an in-memory, most-recent-first history capped at 20 entries, AND SHALL push a URL entry for the target route (or replace the current URL entry for action redirects). Public routes and the login view SHALL NOT be recorded. Navigating to the view that is already displayed SHALL NOT add a duplicate entry (in either the history or the browser URL stack). The history SHALL be cleared on sign-in and sign-out.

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
