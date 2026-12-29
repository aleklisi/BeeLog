# Spec Delta: Tryb offline i instalowalne PWA

## Purpose

Umożliwić instalację BeeLog jako aplikacji PWA oraz korzystanie z aplikacji i kolejkowanie zapisów terenowych (przeglądy, notatki) w trybie offline przy słabym lub zerowym zasięgu sieci.

## ADDED Requirements

### Requirement: Installable Web App Manifest
The system SHALL serve a valid Web App Manifest at `/manifest.webmanifest` linked from `index.html`, with icons (192x192 and 512x512), `display: "standalone"`, `start_url: "/"`, and theme/background colors matching BeeLog.

#### Scenario: Browser detects installable PWA
- **WHEN** a user opens BeeLog in a Chromium-based or mobile browser supporting Web App Manifest
- **THEN** `/manifest.webmanifest` returns HTTP 200 with valid JSON and reachable icon files
- **AND** the browser recognizes the application as installable

### Requirement: App Shell caching without caching external API responses
The system SHALL register a Service Worker after initial render (idle) that caches static app shell assets and provides `index.html` as navigation fallback offline, while bypassing external API origins (Firebase, Google, Trello, Nominatim, OpenStreetMap, Analytics).

#### Scenario: App reloads offline after previous visit
- **WHEN** a user has previously visited BeeLog online and reloads a panel route while offline
- **THEN** the Service Worker serves the cached app shell and navigation fallback instead of a browser offline error

#### Scenario: External API requests are never served stale by SW
- **WHEN** the browser requests endpoints on Firebase, Google, Trello, or Nominatim
- **THEN** the Service Worker does not intercept or cache those HTTP responses

### Requirement: Persistent Firestore offline cache with graceful fallback
The system SHALL initialize Cloud Firestore with persistent multi-tab local cache (`persistentLocalCache` + `persistentMultipleTabManager`) so previously loaded data remains readable offline and writes queue for automatic sync, falling back to `memoryLocalCache` if IndexedDB is unavailable.

#### Scenario: Adding a hive note offline and reconnecting
- **WHEN** a user opens a previously loaded hive while offline and saves a new note
- **THEN** the note is immediately visible in the UI with pending sync status
- **AND** when connectivity returns the write automatically synchronizes to Firestore without requiring manual resubmission

#### Scenario: IndexedDB unavailable
- **WHEN** the browser environment forbids or fails IndexedDB persistence
- **THEN** Firestore falls back to `memoryLocalCache` without crashing application startup

### Requirement: Offline, pending sync, and update indicators
The system SHALL display a clear, accessible status indicator (PL/EN, light and dark mode) when the browser is offline or has unsynced pending writes, and SHALL prompt the user with a refresh banner when a new Service Worker version is waiting instead of silently force-reloading.

#### Scenario: User goes offline
- **WHEN** the browser transitions to offline state (`offline` event)
- **THEN** an accessible offline status banner is displayed in the active language (PL/EN)
- **AND** when the browser reconnects (`online` event) the offline banner disappears once pending writes complete

#### Scenario: New version deployed
- **WHEN** a new Service Worker finishes installing while an older version controls the page
- **THEN** the app displays a non-disruptive update banner allowing the user to refresh
- **AND** it does not interrupt active form input by force-reloading

### Requirement: Safe cache handling on sign-out and account deletion
The system SHALL clear in-memory user data on sign-out or account deletion and avoid exposing a previous user's cached offline records to a subsequent account on the same device.

#### Scenario: Sign-out on a shared device
- **WHEN** an authenticated user signs out
- **THEN** user-specific state is cleared from the UI and local persistence cleanup is attempted without failing sign-out if another tab holds the DB lock
