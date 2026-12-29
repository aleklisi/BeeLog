# Spec Delta: Kontekst pogodowy przy przeglądach i osypie warrozy

## Purpose

Umożliwić pszczelarzowi szybkie i opcjonalne dołączanie aktualnych lub historycznych warunków pogodowych (temperatura, wiatr, opady) z darmowego Open-Meteo do notatek przeglądów i pomiarów warrozy, bez klucza API i bez zmian w schemacie Firestore.

## ADDED Requirements

### Requirement: On-demand weather fetch via Open-Meteo
When a user triggers the weather action for an apiary with resolved coordinates, the system SHALL fetch temperature (`°C`), wind speed (`km/h`), and precipitation (`mm`) from `https://api.open-meteo.com` without sending user identifiers, and cache results locally (`localStorage`) with a TTL (30 minutes for today, 30 days for past dates).

#### Scenario: Fetching weather inserts editable line into hive note
- **WHEN** a user clicks the "Dodaj pogodę" button while writing a hive note or varroa measurement for an apiary with a geocoded address
- **THEN** the app fetches or reads cached Open-Meteo data and inserts an editable weather line into the note draft (PL `[POGODA] ...`, EN `[WEATHER] ...`)
- **AND** repeated clicks update the weather line rather than duplicating it

#### Scenario: Apiary has no address or coordinates
- **WHEN** an apiary has no address or geocoding has not produced coordinates
- **THEN** the weather button is disabled or shows a clear hint explaining that an apiary address is required
- **AND** note creation remains fully functional

### Requirement: Locality name in weather line
When weather is inserted, the system SHALL include the locality (city/town/village) name when it can be resolved from the owner's public profile address or OpenStreetMap Nominatim, and cache resolved locality names in `beelog_geocode_cache_v1`.

#### Scenario: Weather line includes locality
- **WHEN** a user inserts weather for an apiary whose address yields a locality
- **THEN** the weather line includes the locality before the measurements, e.g. `[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm` (EN `[WEATHER] Kraków: ...`)
- **AND** if the locality is unknown, the city prefix is omitted while temperature, wind and precipitation are still inserted

#### Scenario: Legacy geocode cache without locality
- **WHEN** cached coordinates have no stored locality name
- **THEN** the locality is derived from the public profile address and used when determinable

### Requirement: Graceful offline and error handling
Weather fetch failures, timeouts, or offline state SHALL never block saving a hive note or varroa measurement.

#### Scenario: Open-Meteo is unreachable or browser is offline
- **WHEN** the user requests weather while offline (with no cached entry) or Open-Meteo returns an error/timeout
- **THEN** the UI shows a non-blocking warning message in the active language (PL/EN)
- **AND** the user can still save the note without weather data

### Requirement: CSP and privacy disclosure
The hosting `Content-Security-Policy` SHALL explicitly allow `https://api.open-meteo.com` in `connect-src`, and the privacy policy view SHALL disclose that rounded apiary coordinates and dates are sent to Open-Meteo only when the user requests weather data and that the locality name comes from the public profile address or OpenStreetMap Nominatim.

#### Scenario: Privacy policy documents Open-Meteo
- **WHEN** a user opens the privacy policy view
- **THEN** it states that weather context uses Open-Meteo with apiary coordinates on demand and without personal identifiers
