# Spec Delta: url-routing

## Purpose

Provides URL-based routing for the Elm application: the runtime (`Browser.application`) owns the URL, routes are parsed with `Url.Parser`, unmatched URLs render the 404 page, internal links update the URL without a page reload, and each page is an independent module wired through a `Page` union in `Main`.

## ADDED Requirements

### Requirement: The application is built with Browser.application
The Elm application SHALL be built with `Browser.application` from `elm/browser` and SHALL receive the current URL and navigation key from the runtime; the view SHALL be a `Browser.Document`.

#### Scenario: Init receives URL and key
- **WHEN** the application starts
- **THEN** `init` receives the current `Url.Url` and a `Nav.Key`

#### Scenario: View returns a document
- **WHEN** a route is active
- **THEN** `view` returns a `Browser.Document` with title and body

### Requirement: URLs are parsed into routes
Route definitions using `Url.Parser` SHALL parse every URL into a `Route`; a URL that matches no route SHALL produce the `NotFound` route, and the NotFound page SHALL be rendered.

#### Scenario: Matching route is parsed
- **WHEN** a URL matches a defined route
- **THEN** the parsed route is produced

#### Scenario: Unknown URL yields NotFound and the 404 page
- **WHEN** a URL matches no route
- **THEN** the route is `NotFound` and the NotFound page is rendered

### Requirement: Path segments are typed
Route definitions SHALL support typed path segments, so a segment such as a Firestore id or a public slug is available as a parsed `String` value. (Phase-1 correction from grill-me: BeeLog has no integer identifiers — every id and slug is a `String`, so the tutorial `int` example does not apply.)

#### Scenario: String segment is parsed
- **WHEN** a route matches a path segment of type `string`
- **THEN** the parsed segment is available as a `String`

### Requirement: Internal links update the URL without a page reload
Clicks on internal links (Browser.Internal) SHALL update the URL via `Nav.pushUrl` without reloading the page; clicks on external links (Browser.External) SHALL load the external URL.

#### Scenario: Internal link click
- **WHEN** an internal link is clicked
- **THEN** the URL is pushed via `Nav.pushUrl` and the page is not reloaded

#### Scenario: External link click
- **WHEN** an external link is clicked
- **THEN** the external URL is loaded

### Requirement: URL changes update the current route
URL changes (from `pushUrl`, browser Back/Forward) SHALL be handled via `UrlChanged` and SHALL update the current route.

#### Scenario: URL change
- **WHEN** the URL changes
- **THEN** the current route is reparsed from the new URL

### Requirement: Each page is rendered by its page module, selected through a Page union in Main
In phase 1 `Main` SHALL define a `Page` custom type derived from the current route, auth state, and view state, and `view` SHALL delegate rendering to the page module (`Views/<Page>.elm`) of the current page. The shared flat `Model` and global `Msg` remain in place, and `update` remains the global router in `Main`, until the queued `refactor-model-by-views` change enables per-page models in a later phase (user decision A, grill-me session 2026-12-12).

#### Scenario: Route selects the page module
- **WHEN** a route matches
- **THEN** the page module of that route renders the view

#### Scenario: Only the current page is rendered
- **WHEN** the route changes
- **THEN** only the target page's module renders; the previous page's module does not render alongside it (shared model state is retained)

### Requirement: Client-side routes are served on refresh and deep links
The development server and hosting SHALL serve `index.html` for client-side routes, so a URL matching a route can be opened directly and survives a refresh.

#### Scenario: Direct open of a client-side route
- **WHEN** a client-side route URL is opened directly
- **THEN** the server responds with `index.html` and the Elm app parses the URL

#### Scenario: Refresh on a client-side route
- **WHEN** a refresh is triggered on a client-side route URL
- **THEN** the same URL is served and the route is restored

#### Scenario: Direct open of the dev-server entry path
- **WHEN** the development entry path (`/frontend/index.html`) is opened directly
- **THEN** the application renders the landing route instead of the 404 page
