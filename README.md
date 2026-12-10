# BeeLog

BeeLog to polsko- i anglojęzyczna aplikacja webowa do prowadzenia ewidencji pasiek, uli i hodowli matek.

[![Pokrycie testami Elm](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/aleklisi/BeeLog/main/coverage/coverage-badge.json)](https://github.com/aleklisi/BeeLog/actions/workflows/ci.yml)

## Przegląd

BeeLog pomaga rejestrować przeglądy, zarządzać pasiekami towarowymi i weselnymi oraz prowadzić serie hodowlane matek. Aplikacja działa w przeglądarce i zapisuje dane w Firebase.

## Stos technologiczny

- **Interfejs:** Elm 0.19.1, JavaScript, Tailwind CSS.
- **Budowanie:** Vite 8 i `vite-plugin-elm`.
- **Mapy:** Leaflet z kafelkami i geokodowaniem OpenStreetMap/Nominatim.
- **Dane i logowanie:** Firebase Authentication, Cloud Firestore i Firebase Analytics.
- **Weryfikacja:** testy Elm, testy E2E Playwright i walidacja OpenSpec.

## Szybki start

Wymagane: Node.js 24, npm, Elm 0.19.1 i `make`.

```bash
npm ci
npm run dev
```

Otwórz `http://localhost:3000`. Deweloperski port 3000 jest ustawiony w `vite.config.mjs`.

## Konfiguracja środowiska

Konfiguracja Firebase może być podana przez zmienne Vite:

`VITE_FIREBASE_API_KEY`, `VITE_FIREBASE_AUTH_DOMAIN`, `VITE_FIREBASE_PROJECT_ID`, `VITE_FIREBASE_STORAGE_BUCKET`, `VITE_FIREBASE_MESSAGING_SENDER_ID`, `VITE_FIREBASE_APP_ID` i `VITE_FIREBASE_MEASUREMENT_ID`.

Utwórz lokalny plik `.env` w katalogu głównym i wpisz potrzebne wartości. Aplikacja ma domyślną konfigurację projektu Firebase, więc zmienne nie są wymagane do lokalnego uruchomienia. Nie umieszczaj w repozytorium prywatnych tokenów ani haseł.

## Skrypty i testy

Testy uruchamiaj przez cele `make`:

```bash
make elm_test       # testy jednostkowe Elm
make e2e_test       # testy E2E Playwright
make rules_test     # reguły Firestore w emulatorach
make test_openspec  # walidacja OpenSpec
make all_test       # testy Elm, E2E i OpenSpec
```

Pozostałe cele: `make build` buduje aplikację, a `make deploy` uruchamia testy, budowanie i wdrożenie Firebase. Skrypty npm i konfigurację testów opisują `package.json` oraz `Makefile`.

## Wdrożenie

Wdrożenie hostingu Firebase wykonuje `make deploy`. Cel buduje aplikację do `dist/`, a następnie uruchamia `firebase deploy`; wymaga skonfigurowanego Firebase CLI i uwierzytelnienia do właściwego projektu. Hosting serwuje `dist` i kieruje pozostałe ścieżki do `index.html`.

Po pushu na `main` GitHub Actions wdraża Hosting, reguły Firestore i indeksy z `firebase.json`, jeśli cały pipeline CI zakończy się powodzeniem. Wymaga sekretu repozytorium `FIREBASE_SERVICE_ACCOUNT` z poświadczeniami konta serwisowego projektu `beelog-4ec14`. Dodaj go w **Settings → Secrets and variables → Actions → New repository secret**. Konto serwisowe musi mieć role Firebase Hosting Admin, Firebase Rules Admin, Cloud Datastore Index Admin oraz Service Usage Consumer. Nie zapisuj klucza JSON w repozytorium.

CI w GitHub Actions sprawdza specyfikacje, testy Elm, budowanie, testy E2E i pokrycie testami. Szczegóły znajdują się w [workflow CI](.github/workflows/ci.yml).

## Funkcje

### Dostępne

- **Pasieki i ule towarowe:** ewidencja uli, ich konfiguracji i przeglądów oraz jedna zwijana sekcja wszystkich ustawień w szczegółach ula, sortowanie uli towarowych myszą lub klawiaturą i spójne role akcji — [specyfikacja uli](openspec/specs/hives/spec.md), [widoki pasiek](openspec/specs/apiary-views/spec.md), [zwijane ustawienia](openspec/specs/collapsible-hive-settings/spec.md).
- **Pasieki weselne:** śledzenie etapów ulików, terminów, alertów i filtrowanie, sortowanie ulików po dacie wygryzienia matki, sekcja „Zapotrzebowanie” oraz jedna zwijana sekcja ustawień ulika — [specyfikacja](openspec/specs/mating-apiaries/spec.md), [zapotrzebowanie](openspec/specs/trutowsk-zapotrzebowanie/spec.md).
- **Hodowla matek:** zasoby, serie, harmonogram, kalendarz, komasowanie mateczników z tego samego dnia z klikalnymi powiązaniami serii ([specyfikacja komasowania](openspec/specs/queen-rearing/combining/spec.md)) oraz notatki serii, dzienna dostępność matek poszczególnych linii, eksport do Trello oraz pobieranie serii, zasobów i dostępności do CSV — [specyfikacja](openspec/specs/queen-rearing/spec.md), [dostępność matek](openspec/specs/queen-line-daily-availability/spec.md).
- **Analiza wydajności:** porównanie pasieczysk weselnych i serii hodowlanych z filtrami okresu, częściowymi metrykami notatek oraz eksportem CSV — [specyfikacja](openspec/specs/apiary-and-series-performance/spec.md).
- **Nawigacja powrotna:** przyciski powrotu mają spójny wygląd we wszystkich widokach i prowadzą do ostatnio odwiedzonego widoku, a po wejściu z linku NFC lub głębokiego linku wracają do pasieki, w której obiekt aktualnie się znajduje — [specyfikacja](openspec/specs/main-navigation/spec.md).
- **Widok To-Do:** automatycznie generowana lista pilnych zadań i problemów dla uli towarowych, ulików weselnych i serii hodowlanych z licznikiem w menu i nawigacją powrotną — [specyfikacja](openspec/specs/todo-view-issues-navigation/spec.md).
- **Profil publiczny pszczelarza:** edytowalna strona pod własnym slugiem oraz katalog opublikowanych profili z mapą pasiek, której lokalizacje są geokodowane z adresów przez OpenStreetMap/Nominatim i zapisywane w pamięci przeglądarki — [specyfikacja profilu](openspec/changes/apiary-public-page-and-directory/specs/apiary-public-page-and-directory/spec.md), [mapa pasiek](openspec/specs/apiary-map-from-address/spec.md).
- **Praca w terenie:** stałe linki pasiek zapisywane na tagach NFC oraz dyktowanie notatek w przeglądarkach obsługujących te funkcje — [specyfikacja NFC](openspec/specs/nfc-and-data/spec.md), [specyfikacja linku NFC pasieki](openspec/specs/apiary-nfc-link/spec.md).
- **Ustawienia i konto:** język polski lub angielski, moduły, zgody prywatności i usuwanie konta — [ustawienia](openspec/specs/settings-and-user/spec.md), [prywatność](openspec/specs/privacy-and-consent/spec.md), [usuwanie konta](openspec/specs/account-deletion/spec.md).

### Planowane

- **Ramka pracy w uliach towarowych:** flaga „Używa ramki pracy” w ustawieniach ula, podpowiedź kolejnej sekcji w cyklu 1–2–3, notatka z tagiem „Ramka pracy” po wycięciu oraz alert To-Do po ponad 7 dniach bez wycięcia — [zmiana OpenSpec](openspec/changes/commercial-hive-work-frame/proposal.md).

## Dokumentacja

Szczegóły wymagań i scenariusze znajdują się w [specyfikacjach OpenSpec](openspec/specs/). Katalog `docs/` nie jest obecnie częścią repozytorium; [historia zmian](CHANGELOG.md) jest prowadzona osobno.

## Licencja

BeeLog jest objęty licencją niekomercyjną. Zobacz plik [LICENSE](LICENSE), aby poznać warunki użycia.
