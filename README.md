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

Obsługiwane są dwa projekty Firebase; wybór robi `VITE_FIREBASE_ENV` (`dev` domyślnie albo `prod`), a `src/firebase.js` czyta wtedy zmienne bez sufiksu (dev) albo z sufiksem `_PROD` (prod):

- **dev** — projekt `beelog-4ec14`: `VITE_FIREBASE_API_KEY`, `VITE_FIREBASE_AUTH_DOMAIN`, `VITE_FIREBASE_PROJECT_ID`, `VITE_FIREBASE_STORAGE_BUCKET`, `VITE_FIREBASE_MESSAGING_SENDER_ID`, `VITE_FIREBASE_APP_ID`, `VITE_FIREBASE_MEASUREMENT_ID`.
- **prod** — projekt `bee-log-prod`: te same zmienne z sufiksem `_PROD` (np. `VITE_FIREBASE_PROJECT_ID_PROD=bee-log-prod`) oraz `VITE_FIREBASE_ENV=prod`.

Dla dev zmienne nie są wymagane: aplikacja ma fallbacki do `beelog-4ec14`, a lokalne wartości można podać w pliku `.env`. Dla prod wymagany jest lokalny (gitignored) plik `.env.prod` w formacie `KLUCZ=wartość` — wartości przepisane z konsoli Firebase projektu `bee-log-prod` (Project settings → General → Your apps), **nie** snipet JavaScript. Build prod (`vite build --mode prod`) wczytuje `.env.prod` przed `.env`/`.env.local`. Uzupełnij też `VITE_GOOGLE_CLIENT_ID_PROD` (Web Client ID klienta Google z Authentication → Sign-in method → Google albo Google Cloud Console → APIs & Services → Credentials); bez niego `make deploy-prod` zatrzymuje się przed wdrożeniem, bo przycisk Google Sign-In używa osobnego klienta OAuth per projekt. W CI odpowiednikiem `.env.prod` są repo variables `VITE_FIREBASE_*_PROD` i `VITE_GOOGLE_CLIENT_ID_PROD`. Nie umieszczaj w repozytorium prywatnych tokenów ani haseł; pliki `.env*` są w `.gitignore`.

## Skrypty i testy

Testy uruchamiaj przez cele `make`:

```bash
make elm_test       # testy jednostkowe Elm
make e2e_test       # testy E2E Playwright
make rules_test     # reguły Firestore w emulatorach
make test_openspec  # walidacja OpenSpec
make all_test       # testy Elm, E2E i OpenSpec
make deploy         # testy + build dev + wdrożenie na beelog-4ec14 (domyślnie)
make deploy FIREBASE_ENV=prod  # jak wyżej, ale build i wdrożenie prod (bee-log-prod)
make deploy-dev / make deploy-prod  # aliasy powyższych
make build-prod     # sam build prod (wymaga kompletnego .env.prod)
```

`make deploy` uruchamia najpierw `make all_test`, potem buduje aplikację do `dist/` i wdraża Hosting, reguły Firestore i indeksy z `firebase.json` na wybrany projekt (`--project` podawany explicite; domyślny projekt w `.firebaserc` to nadal dev). Parametr przyjmuje też alias `ENV=prod`. Przed deployem cel sprawdza kompletność konfiguracji docelowego środowiska, a po buildzie weryfikuje, że `dist/` wskazuje na właściwy projekt — build prod bez kompletnego `.env.prod` kończy się błędem zamiast cicho użyć konfiguracji dev. Skrypty npm i konfigurację testów opisują `package.json` oraz `Makefile`.

## Wdrożenie

Hosting serwuje `dist` i kieruje pozostałe ścieżki do `index.html`. Wdrożenie na dev: `make deploy` (albo `make deploy-dev`); na prod: `make deploy FIREBASE_ENV=prod` (albo `make deploy-prod`). Wymaga zalogowanego Firebase CLI (`firebase login`) z dostępem do właściwego projektu — ten sam dostęp jest potrzebny, by projekt był widoczny w `firebase projects:list`. Nie zmieniaj domyślnego projektu w `.firebaserc`: cel `deploy` podaje `--project` explicite.

Jednorazowa konfiguracja projektu prod (`bee-log-prod`) w konsoli Firebase:

1. **Aplikacja webowa** zarejestrowana w projekcie (Project settings → Your apps) — jej konfigurację przepisuje się do `.env.prod` jako zmienne `_PROD`.
2. **Authentication → Sign-in method:** włącz Email/Password i Google; w zakładce Settings → Authorized domains upewnij się, że są domeny `bee-log-prod.web.app` i `bee-log-prod.firebaseapp.com` (plus własna domena, jeśli będzie używana).
3. **Klient OAuth Google** (ten sam Web Client ID co wyżej): w Google Cloud Console → APIs & Services → Credentials dodaj do Authorized JavaScript origins `https://bee-log-prod.web.app` i `https://bee-log-prod.firebaseapp.com`, a jego ID wpisz w `.env.prod` jako `VITE_GOOGLE_CLIENT_ID_PROD`.
4. **Firestore Database:** utwórz bazę (tryb production) — bez niej deploy reguł się nie powiedzie; reguły i indeksy z `firebase.json` wdraża samo `make deploy-prod`.
5. **Hosting i Analytics** nie wymagają ręcznej konfiguracji: hosting inicjalizuje pierwszy deploy, Analytics jest włączone przez `measurementId` z konfiguracji aplikacji webowej.

Po merge do `main` workflow [deploy-prod](.github/workflows/deploy-prod.yml) uruchamia osobne joby testów Elm i E2E, a job wdrożenia (`needs: [elm-tests, e2e]`) startuje dopiero po ich przejściu, potem buduje aplikację prod (zmienne z repo variables `VITE_FIREBASE_*_PROD`/`VITE_GOOGLE_CLIENT_ID_PROD`) i wdraża ją na `bee-log-prod`. Wymaga sekretu repozytorium `FIREBASE_SERVICE_ACCOUNT_PROD` z poświadczeniami konta serwisowego projektu `bee-log-prod` (role Firebase Hosting Admin, Firebase Rules Admin, Cloud Datastore Index Admin oraz Service Usage Consumer). Dodaj go w **Settings → Secrets and variables → Actions**. Nie zapisuj klucza JSON w repozytorium. Wdrożenie dev odbywa się ręcznie (`make deploy-dev`).

CI w GitHub Actions sprawdza specyfikacje, testy Elm, budowanie, testy E2E i pokrycie testami. Szczegóły znajdują się w [workflow CI](.github/workflows/ci.yml).

## Funkcje

### Dostępne

- **Pasieki i ule towarowe:** ewidencja uli, ich konfiguracji i przeglądów oraz jedna zwijana sekcja wszystkich ustawień w szczegółach ula, sortowanie uli towarowych myszą lub klawiaturą i spójne role akcji — [specyfikacja uli](openspec/specs/hives/spec.md), [widoki pasiek](openspec/specs/apiary-views/spec.md), [zwijane ustawienia](openspec/specs/collapsible-hive-settings/spec.md).
- **Pasieki weselne:** śledzenie etapów ulików, terminów, alertów i filtrowanie, sortowanie ulików po dacie wygryzienia matki, sekcja „Zapotrzebowanie” oraz jedna zwijana sekcja ustawień ulika — [specyfikacja](openspec/specs/mating-apiaries/spec.md), [zapotrzebowanie](openspec/specs/trutowsk-zapotrzebowanie/spec.md).
- **Hodowla matek:** zasoby, serie, harmonogram, kalendarz, komasowanie mateczników z tego samego dnia z klikalnymi powiązaniami serii ([specyfikacja komasowania](openspec/specs/queen-rearing/combining/spec.md)) oraz notatki serii, dzienna dostępność matek poszczególnych linii, eksport do Trello oraz pobieranie serii, zasobów i dostępności do CSV — [specyfikacja](openspec/specs/queen-rearing/spec.md), [dostępność matek](openspec/specs/queen-line-daily-availability/spec.md).
- **Analiza wydajności:** porównanie pasieczysk weselnych i serii hodowlanych z filtrami okresu, częściowymi metrykami notatek oraz eksportem CSV — [specyfikacja](openspec/specs/apiary-and-series-performance/spec.md).
- **Nawigacja powrotna:** przyciski powrotu mają spójny wygląd we wszystkich widokach i prowadzą do ostatnio odwiedzonego widoku, a po wejściu z linku NFC lub głębokiego linku wracają do pasieki, w której obiekt aktualnie się znajduje — [specyfikacja](openspec/specs/main-navigation/spec.md). Adres URL odzwierciedla bieżący widok (trasy panelu `/panel/…`, profile publiczne pod slugiem), więc odświeżenie strony oraz przyciski Wstecz/Dalej przeglądarki przywracają widok, a nieznane adresy pokazują stronę 404 — [specyfikacja routingu](openspec/changes/multi-page-routing/specs/url-routing/spec.md).
- **Synchronizacja danych między widokami:** zmiany uli i ulików są od razu widoczne na listach i w szczegółach, powrót nie pokazuje danych z poprzedniej pasieki, a błąd zapisu odświeża aktywne dane — [zmiana](openspec/changes/cross-view-data-sync/specs/cross-view-data-sync/spec.md).
- **Widok To-Do:** automatycznie generowana lista pilnych zadań i problemów dla uli towarowych, ulików weselnych i serii hodowlanych z licznikiem w menu i nawigacją powrotną — [specyfikacja](openspec/specs/todo-view-issues-navigation/spec.md).
- **Profil publiczny pszczelarza:** edytowalna strona pod własnym slugiem oraz katalog opublikowanych profili z mapą pasiek, której lokalizacje są geokodowane z adresów przez OpenStreetMap/Nominatim i zapisywane w pamięci przeglądarki — [specyfikacja profilu](openspec/changes/apiary-public-page-and-directory/specs/apiary-public-page-and-directory/spec.md), [mapa pasiek](openspec/specs/apiary-map-from-address/spec.md).
- **Praca w terenie:** stałe linki pasiek zapisywane na tagach NFC oraz dyktowanie notatek w przeglądarkach obsługujących te funkcje — [specyfikacja NFC](openspec/specs/nfc-and-data/spec.md), [specyfikacja linku NFC pasieki](openspec/specs/apiary-nfc-link/spec.md).
- **Ramka pracy w uliach towarowych:** flaga „Używa ramki pracy” w ustawieniach ula, podpowiedź kolejnej sekcji w cyklu 1–2–3, notatka z tagiem „Ramka pracy” po wycięciu oraz alert To-Do po ponad 7 dniach bez wycięcia — [specyfikacja](openspec/specs/commercial-hive-work-frame/spec.md), [alert To-Do](openspec/specs/todo-view-issues-navigation/spec.md).
- **Tagowanie notatek uli:** istniejącą notatkę w sekcji „Notatki” karty ula można oznaczyć jednym z pięciu kolorowych tagów standardowych (Warroza — czerwony, Karmienie — ciemnozielony, Matka — jasnoniebieski, Przegląd — żółty, Leczenie — niebieski; etykiety PL/EN) przyciskiem `#` z listą tagów do dodania (`X` ją zamyka), usunąć tag kliknięciem jego chipa oraz filtrować listę po jednym tagu — [specyfikacja](openspec/specs/hive-note-tagging/spec.md).
- **Ustawienia i konto:** język polski lub angielski, moduły, zgody prywatności i usuwanie konta — [ustawienia](openspec/specs/settings-and-user/spec.md), [prywatność](openspec/specs/privacy-and-consent/spec.md), [usuwanie konta](openspec/specs/account-deletion/spec.md).

## Dokumentacja

Szczegóły wymagań i scenariusze znajdują się w [specyfikacjach OpenSpec](openspec/specs/). Katalog `docs/` nie jest obecnie częścią repozytorium; [historia zmian](CHANGELOG.md) jest prowadzona osobno.

## Licencja

BeeLog jest objęty licencją niekomercyjną. Zobacz plik [LICENSE](LICENSE), aby poznać warunki użycia.
