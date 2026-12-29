# BeeLog

BeeLog to polsko- i anglojęzyczna aplikacja webowa do prowadzenia ewidencji pasiek, uli i hodowli matek.

[![Pokrycie testami Elm](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/aleklisi/BeeLog/main/coverage/coverage-badge.json)](https://github.com/aleklisi/BeeLog/actions/workflows/ci.yml)

## Przegląd

BeeLog pomaga rejestrować przeglądy, zarządzać pasiekami towarowymi i weselnymi oraz prowadzić serie hodowlane matek. Aplikacja działa w przeglądarce i zapisuje dane w Firebase.

## Stos technologiczny

- **Interfejs:** Elm 0.19.3, JavaScript, Tailwind CSS.
- **Budowanie:** Vite 8 i `vite-plugin-elm`.
- **Mapy:** Leaflet z kafelkami i geokodowaniem OpenStreetMap/Nominatim.
- **Dane i logowanie:** Firebase Authentication, Cloud Firestore i Firebase Analytics.
- **Weryfikacja:** testy Elm, testy E2E Playwright i walidacja OpenSpec.

## Szybki start

Wymagane: Node.js 24, npm i `make` (Elm 0.19.3 instaluje się lokalnie przez `npm ci`/`npm install`).

```bash
npm ci
npm run dev
```

Otwórz `http://localhost:3000`. Deweloperski port 3000 jest ustawiony w `vite.config.mjs`.

## Konfiguracja środowiska

Obsługiwane są dwa projekty Firebase; wybór robi `VITE_FIREBASE_ENV` (`dev` domyślnie albo `prod`), a `src/firebaseCore.js` (re-eksportowany przez `src/firebase.js`) czyta wtedy zmienne bez sufiksu (dev) albo z sufiksem `_PROD` (prod):

- **dev** — projekt `beelog-4ec14`: `VITE_FIREBASE_API_KEY`, `VITE_FIREBASE_AUTH_DOMAIN`, `VITE_FIREBASE_PROJECT_ID`, `VITE_FIREBASE_STORAGE_BUCKET`, `VITE_FIREBASE_MESSAGING_SENDER_ID`, `VITE_FIREBASE_APP_ID`, `VITE_FIREBASE_MEASUREMENT_ID`.
- **prod** — projekt `bee-log-prod`: te same zmienne z sufiksem `_PROD` (np. `VITE_FIREBASE_PROJECT_ID_PROD=bee-log-prod`) oraz `VITE_FIREBASE_ENV=prod`.

Dla dev zmienne nie są wymagane: aplikacja ma fallbacki do `beelog-4ec14`, a lokalne wartości można podać w pliku `.env`. Dla prod wymagany jest lokalny (gitignored) plik `.env.prod` w formacie `KLUCZ=wartość` — wartości przepisane z konsoli Firebase projektu `bee-log-prod` (Project settings → General → Your apps), **nie** snipet JavaScript. Build prod (`vite build --mode prod`) wczytuje `.env.prod` przed `.env`/`.env.local`. Uzupełnij też `VITE_GOOGLE_CLIENT_ID_PROD` (Web Client ID klienta Google z Authentication → Sign-in method → Google albo Google Cloud Console → APIs & Services → Credentials); bez niego `make deploy-prod` zatrzymuje się przed wdrożeniem, bo przycisk Google Sign-In używa osobnego klienta OAuth per projekt. W CI odpowiednikiem `.env.prod` są repo variables `VITE_FIREBASE_*_PROD` i `VITE_GOOGLE_CLIENT_ID_PROD`. Nie umieszczaj w repozytorium prywatnych tokenów ani haseł; pliki `.env*` są w `.gitignore`.

## Skrypty i testy

Testy uruchamiaj przez cele `make`:

```bash
make elm_test       # testy jednostkowe Elm
make test_js        # testy jednostkowe JS (mapowanie ulików, manifest ARD, podział bundla)
make e2e_test       # testy E2E Playwright
make rules_test     # reguły Firestore w emulatorach
make test_openspec  # walidacja OpenSpec
make all_test       # testy Elm, JS, E2E i OpenSpec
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

Przed wdrożeniem reguł i interfejsu z ograniczeniem logowania utwórz w konsoli Firebase dokument `config/accessControl` z polami `enabled` (boolean) i `admin` (adres kontaktowy administratora) oraz dokumenty `allowedEmails/{znormalizowanyEmail}` dla kont, które mają zachować dostęp — bez `config/accessControl` chroniony dostęp jest blokowany i wyświetla się ekran błędu konfiguracji. Szczegółowa checklista migracji jest w [OpenSpec](openspec/changes/archive/2026-12-17-allowed-emails-login-restriction/notes_and_questions.md).

Po pushu na `main` workflow [Firebase Hosting dev](.github/workflows/firebase-hosting-merge.yml) buduje aplikację z domyślną konfiguracją dev w `src/firebaseCore.js` (re-eksportowaną przez `src/firebase.js`) i wdraża Hosting do `beelog-4ec14`. Nie wymaga repozytoryjnych zmiennych Firebase dla dev. Wymaga sekretu `FIREBASE_SERVICE_ACCOUNT_BEE_LOG` z poświadczeniami konta serwisowego projektu dev. Pull requesty z tego repozytorium dostają preview z workflow [Firebase Hosting preview](.github/workflows/firebase-hosting-pull-request.yml), również w projekcie dev. Te workflowy wdrażają Hosting aplikacji; reguły Firestore i indeksy nadal wdraża lokalne `make deploy-dev`.

Po merge do `main` workflow [deploy-prod](.github/workflows/deploy-prod.yml) uruchamia osobne joby testów Elm i E2E, a job wdrożenia (`needs: [elm-tests, e2e]`) startuje dopiero po ich przejściu, potem buduje aplikację prod (zmienne z repo variables `VITE_FIREBASE_*_PROD`/`VITE_GOOGLE_CLIENT_ID_PROD`) i wdraża ją na `bee-log-prod`. Wymaga sekretu repozytorium `FIREBASE_SERVICE_ACCOUNT_BEE_LOG_PROD` z poświadczeniami konta serwisowego projektu `bee-log-prod` (role Firebase Hosting Admin, Firebase Rules Admin, Cloud Datastore Index Admin oraz Service Usage Consumer). Dodaj go w **Settings → Secrets and variables → Actions**. Nie zapisuj klucza JSON w repozytorium.

CI w GitHub Actions sprawdza specyfikacje, testy Elm, budowanie, testy E2E i pokrycie testami. Szczegóły znajdują się w [workflow CI](.github/workflows/ci.yml).

## Funkcje

### Dostępne

- **Pasieki i ule towarowe:** ewidencja uli, ich konfiguracji i przeglądów w karcie ula z paskiem zakładek („Stan ula i notatki”, „Matka”, „Zwalczanie Warrozy”, „Ustawienia” z przełącznikami funkcji na górze oraz warunkowe „Ramka pracy”, „Monitorowanie warrozy”, „Ocena”, „Poławianie pyłku”), sortowanie przez przeciąganie całej karty pasieczyska lub ula bez osobnego uchwytu oraz klawiaturowe strzałki dla uli — [specyfikacja uli](openspec/specs/hives/spec.md), [widoki pasiek](openspec/specs/apiary-views/spec.md), [zakładki karty ula](openspec/specs/commercial-hive-detail-tabs/spec.md).
- **Ustawienia pasiek i trutowisk:** widok pasieki towarowej ma zakładki „Ule”, warunkowe „Monitorowanie warrozy” i „Poławianie pyłku”, „Ustawienia” (nazwa, metoda warrozy, poławianie pyłku z interwałami, link NFC, Anuluj/Zapisz) oraz „Zbiór”; widok trutowiska ma zakładki „Ule” i „Ustawienia” (nazwa i NFC; podgląd ulików znajduje się w zakładce „Ule”). Ołówki edycji pasieczyska i zmiany nazwy ulika zostały usunięte; stan zakładek i szkic są sesyjne, a ponowne otwarcie wraca do „Ule” — [specyfikacja](openspec/specs/ustawienia-pasiek-i-trutowisk-zakladki/spec.md).
- **Zbiór miodu w pasiece towarowej:** zakładka „Zbiór” (EN „Harvest”) z wykresem zbiorów z notatek „Miodobranie” (`[DATA]`, `[RAMEK]`) — tryby „Wydarzenia” i „Skumulowane”, agregacja dzienna, filtr uli w legendzie, zakres dat z przyciskiem „Cały sezon” (1.01–31.12) i stan pusty; widok tylko do odczytu — [specyfikacja](openspec/specs/commercial-apiary-harvest-statistics/spec.md).
- **Pasieki weselne:** śledzenie etapów ulików, terminów, alertów i filtrowanie ulików po stanie kolorowymi chipami (jak tagi notatek, z powrotem do „Wszystkie stany” po ponownym kliknięciu), sortowanie ulików po dacie wygryzienia matki, zakładki „Trutowiska”/„Zapotrzebowanie” (kalkulator zapotrzebowania na matki), pasek zakładek „Widok główny” / „Ustawienia” w karcie ulika (zastępuje zwijaną sekcję ustawień; stan zakładki sesyjny) oraz komory ulików (1–4 komory oznaczone A–D jako zakładki w jednym ulu, każda z własnym stanem i matką do unasiennienia; liczba komór konfigurowana w Ustawienia → Trutowiska; przy uliku z więcej niż jedną komorą widok trutowiska grupuje dane per komora (nagłówek komory, Stan, oś czasu i Matka z opalitkiem/linią matki)) — [specyfikacja](openspec/specs/mating-apiaries/spec.md), [zapotrzebowanie](openspec/specs/trutowsk-zapotrzebowanie/spec.md), [zmiana OpenSpec](openspec/changes/ulik-weselny-detail-tabs/), [zmiana OpenSpec komory](openspec/changes/komory-ulikow-weselnych/).
- **Hodowla matek:** zasoby, serie, harmonogram, kalendarz, komasowanie mateczników z tego samego dnia z klikalnymi powiązaniami serii ([specyfikacja komasowania](openspec/specs/queen-rearing/combining/spec.md)) oraz notatki serii, dzienna dostępność matek poszczególnych linii, eksport do Trello oraz pobieranie serii, zasobów i dostępności do CSV — [specyfikacja](openspec/specs/queen-rearing/spec.md), [dostępność matek](openspec/specs/queen-line-daily-availability/spec.md).
- **Analiza wydajności:** porównanie własnych i współdzielonych pasieczysk weselnych oraz serii hodowlanych z filtrami okresu, częściowymi metrykami notatek oraz eksportem CSV — [specyfikacja](openspec/specs/apiary-and-series-performance/spec.md).
- **Nawigacja powrotna:** przyciski powrotu mają spójny wygląd we wszystkich widokach i prowadzą do ostatnio odwiedzonego widoku, a po wejściu z linku NFC lub głębokiego linku wracają do pasieki, w której obiekt aktualnie się znajduje — [specyfikacja](openspec/specs/main-navigation/spec.md). Adres URL odzwierciedla bieżący widok (trasy panelu `/panel/…`, profile publiczne pod slugiem), więc odświeżenie strony oraz przyciski Wstecz/Dalej przeglądarki przywracają widok, a nieznane adresy pokazują stronę 404 — [specyfikacja routingu](openspec/specs/url-routing/spec.md).
- **Synchronizacja danych między widokami:** zmiany uli i ulików są od razu widoczne na listach i w szczegółach, powrót nie pokazuje danych z poprzedniej pasieki, a błąd zapisu odświeża aktywne dane — [specyfikacja](openspec/specs/cross-view-data-sync/spec.md).
- **Widok To-Do:** automatycznie generowana lista pilnych zadań i problemów dla własnych i współdzielonych uli towarowych, ulików weselnych i serii hodowlanych z licznikiem w menu i nawigacją powrotną; zadania podzielone na kategorie czasowe Dziś / Jutro / Zaległe oraz „Bez terminu” z nagłówkami i licznikami (zaległe wyróżnione czerwono); ul z notatką oznaczoną tagiem „Do zrobienia” trafia na listę jako wpis informacyjny — [specyfikacja](openspec/specs/todo-view-issues-navigation/spec.md), [tag TODO](openspec/specs/hive-note-todo-tag/spec.md).
- **Profil publiczny pszczelarza:** edytowalna strona pod własnym slugiem oraz katalog opublikowanych profili z mapą pasiek, której lokalizacje są geokodowane z adresów przez OpenStreetMap/Nominatim i zapisywane w pamięci przeglądarki — [specyfikacja profilu](openspec/changes/apiary-public-page-and-directory/specs/apiary-public-page-and-directory/spec.md), [mapa pasiek](openspec/specs/apiary-map-from-address/spec.md).
- **Praca w terenie:** stałe linki pasiek zapisywane na tagach NFC oraz dyktowanie notatek w przeglądarkach obsługujących te funkcje — [specyfikacja NFC](openspec/specs/nfc-and-data/spec.md), [specyfikacja linku NFC pasieki](openspec/specs/apiary-nfc-link/spec.md).
- **Ramka pracy w uliach towarowych:** flaga „Używa ramki pracy” w zakładce „Ustawienia” ula, panel wycięcia i odfiltrowana lista notatek wycięć w zakładce „Ramka pracy” (podpowiedź kolejnej sekcji w cyklu 1–2–3, notatka z tagiem „Ramka pracy” po wycięciu) oraz alert To-Do po ponad 7 dniach bez wycięcia — [specyfikacja](openspec/specs/commercial-hive-work-frame/spec.md), [alert To-Do](openspec/specs/todo-view-issues-navigation/spec.md).
- **Tagowanie notatek uli:** istniejącą notatkę w sekcji „Notatki” karty ula można oznaczyć jednym z siedmiu kolorowych tagów standardowych (Warroza — czerwony, Karmienie — ciemnozielony, Matka — jasnoniebieski, Przegląd — żółty, Leczenie — niebieski, Pyłek — fioletowy, Do zrobienia — pomarańczowy; etykiety PL/EN) przyciskiem `#` z listą tagów do dodania (`X` ją zamyka), usunąć tag kliknięciem jego chipa oraz filtrować listę po jednym tagu; gdy choć jedna notatka ula ma tag „Do zrobienia”, karta ula pokazuje pomarańczowy wykrzyknik — [specyfikacja](openspec/specs/hive-note-tagging/spec.md), [tag TODO](openspec/specs/hive-note-todo-tag/spec.md).
- **Ocena hodowlana uli towarowych:** formularz 23 pytań hodowlanych i odfiltrowana lista przeglądów w zakładce „Ocena” karty ula (globalna flaga w Ustawieniach, flaga per-ul w zakładce „Ustawienia”, zapis przeglądu jako zwykła notatka bez tagów) oraz eksport CSV ocen per-ul i dla wszystkich oznaczonych uli towarowych — [specyfikacja](openspec/specs/commercial-hive-breeding-evaluation/spec.md).
- **Linia matki pszczeliej w ulach towarowych:** przy tworzeniu ula wybierz linię z listy `breedLines` (Ustawienia → Trutowiska) lub wybierz „Własna linia” i wpisz wartość; linia jest zapisywana w `queen.breedLine`, widoczna na karcie ula obok opalitka i edytowalna w zakładce „Matka”; pusta własna linia blokuje zapis — [specyfikacja](openspec/changes/linia-matki-pszczeliej-ule-towarowe/specs/linia-matki-pszczeliej-ule-towarowe/spec.md).
- **Kolorowe emotikony w nazwach uli:** w nazwach uli towarowych i weselnych można wpisać lub wkleić kolorowe emotikony kółeczek (🔴🟠🟡🟢🔵🟣) na początku, w środku lub na końcu nazwy, także wielokrotnie; nazwy z emotikonami przechodzą przez istniejące ścieżki zapisu (`jsCreateHive`, `jsUpdateHive`/`UpdateHiveField`), wyświetlają się na listach, w szczegółach i w zrzucie stanu (`Hive.Snapshot`) bez zmian modelu ani `firestore.rules` — [specyfikacja](openspec/changes/hive-name-emoji-colors/specs/hive-name-emoji-colors/spec.md).
- **Akcje w ulu towarowym:** szybkie działania pasieczne w sekcji „Szybka notatka” zakładki „Stan ula i notatki” karty ula towarowego — odkład bez matki, odkład z matką, zsyaniec, ścinanie mateczników i miodobranie; odkład bez/z matką i miodobranie otwierają popup z walidacją liczby ramek (≥ 1), zsyaniec i ścinanie mateczników zapisują notatkę bezpośrednio, każda akcja tworzy jedną notatkę ze znacznikiem `[BeeLog akcja ula]` i kluczami `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]` — [specyfikacja](openspec/changes/akcje-ule-towarowe/specs/akcje-ule-towarowe/spec.md).
- **Zwalczanie warrozy w ulu towarowym:** zakładka „Zwalczanie Warrozy” (zawsze widoczna w ulu towarowym) z formularzem „Zabieg” dla 4 rodzajów leczenia (Odymianie Apiwarolem, Sublimacja kwasu szczawiowego w `g`, Odparowywanie kwasu mrówkowego w `ml` z zakresem dat, Zastosowanie pasków z zakresem dat), zapisem notatki `[BeeLog leczenie v1]` z tagiem `leczenie` i polem `varroaTreatment == true`, odfiltrowaną historią zabiegów, przyciskiem „Odnotuj wyjęcie pasków” (`stripsRemoved`, `stripsRemovedDate`) oraz krytycznym alertem `(!)` w widoku „Do zrobienia” i na karcie ula po przekroczeniu `dataDo` — [specyfikacja](openspec/specs/zwalczanie-warrozy-ule-towarowe/spec.md).
- **Poławianie pyłku w ulach towarowych:** szybka akcja „Pobrano pyłek” (zapis 100 g bez popupu, widoczna tylko przy ustawionym poławiaczu), zakładka „Poławianie pyłku” z formularzem pobrania (data, szacowana ilość w gramach) i historią pobrań, interwały opróżniania poławiacza dennicowego (domyślnie 2 dni) i powałkowego (7 dni) w zakładce „Ustawienia” pasieki, alert `(!)` o opróżnieniu poławiacza na karcie ula i w widoku „Do zrobienia” oraz podwidok pasieki z wykresem zbiorów pyłku (g) — zakres dat Od/Do, „Cały sezon” (1.03–30.09) i selektor uli; każde pobranie zapisuje się jako notatka z tagiem „Pyłek”. Cała funkcjonalność jest domyślnie wyłączona i włączana tickiem „Włącz poławianie pyłku” w zakładce „Ustawienia” pasieki towarowej (przy odznaczeniu powierzchnie poławiania są ukryte, a dane i tag „Pyłek” zostają zachowane). W ustawieniach pasieki towarowej dostępny jest także selektor „Poławiacz pyłku dla całej pasieki” (powałkowy/dennicowy/brak) i przycisk „Zastosuj do wszystkich uli” z dialogiem potwierdzenia pokazującym liczbę uli; jedna operacja ustawia typ poławiacza we wszystkich ulach pasieki (także poza wczytaną stroną listy), włącza lub wyłącza poławianie na poziomie pasieki (`pollenTrappingEnabled`) i zachowuje historię pobrań — [specyfikacja OpenSpec](openspec/specs/polawianie-pylku-ule-towarowe/spec.md).
- **Monitorowanie warrozy:** globalna flaga w zakładce „Monitorowanie warrozy” w Ustawieniach i flaga per-ul w zakładce „Ustawienia” karty ula; nowy pomiar (naturalny osyp albo test pudrowy — metodę oceny porażenia warrozą, wspólną dla pasieki, wybiera się w zakładce „Monitorowanie warrozy” karty ula albo w zakładce „Ustawienia” widoku pasieczyska towarowego) dodaje się w zakładce „Monitorowanie warrozy” karty ula (pod panelem wyświetlana jest też odfiltrowana lista pomiarów warrozy) i zapisuje jako notatkę ula, a wykres w podwidoku „Monitorowanie warrozy” pasieczyska towarowego zbiera pomiary ze wszystkich uli tej pasieki (pola zakresu dat „Od”/„Do” filtrujące po dniu pomiaru, oś X od „Od” do „Do” — dzień pomiaru, oś Y — liczba roztoczy z jednostką metody, serie per ul, trendy wykładnicze z czasem podwojenia, pasmo podwojenia 3–4 tygodnie, legenda z próbkami linii wyjaśniającymi pomiar, trend i pasmo, filtrowanie uli z legendy, nieaktywne ule bez pomiarów) oraz globalne progi bezpieczeństwa i alarmowe porażenia na miesiące marzec–listopad dla obu metod (edytowane w zakładce „Monitorowanie warrozy” w Ustawieniach jako dwie zwijane tabele ze szkicem i jednym zapisem „Zapisz progi”; na wykresie rysowane jako interpolowane linie łamane z trzema strefami ryzyka — zieloną, żółtą i czerwoną — dla metody bieżącej pasieki, z legendą linii i stref); pod formularzem pomiaru wyświetlana jest lista zabiegów leczenia z datami, najbliższymi pomiarami przed/po i automatycznie wyliczoną skutecznością (pomiar przed = 0, brak pary tej samej metody lub brak pomiaru przed/po → odpowiedni komunikat), a zabiegi jednodniowe i okresowe są zaznaczane na wykresie warrozy (znacznik jednodniowy, wyróżniony przedział od–do, legenda, filtrowanie wybranym ulem i zakresem dat, PL/EN, tryb jasny/ciemny); każdy pomiar zapisuje się jako notatka ula i trafia na wykres; selektor podglądu metody (osyp / test pudrowy) nad selektorem uli przełącza tylko widok wykresu bez zmiany zapisanej metody pasieki; domyślnie widoczna jest metoda pasieki (naturalny osyp chyba że pasieka używa testu pudrowego) — bez opcji „Obie metody”; w widoku jednej metody pomiary drugiej metody są pomijane i liczone w komunikacie o pominiętych — [specyfikacja](openspec/specs/varroa-monitoring/spec.md), [skuteczność leczenia](openspec/specs/skutecznosc-leczenia-warrozy/spec.md).
- **Ustawienia i konto:** język polski lub angielski, moduły, zgody prywatności i usuwanie konta; widok Ustawień ma pasek sześciu zakładek („Profil publiczny”, „Ogólne”, „Pasieczyska towarowe”, „Monitorowanie warrozy”, „Trutowiska”, „Hodowla matek”) z domyślnie aktywną zakładką „Profil publiczny” i sesyjnym stanem zakładek (reset po ponownym otwarciu), a zgody prywatności są zawsze widoczne pod zakładkami — [ustawienia](openspec/specs/settings-and-user/spec.md), [UI/UX ustawień](openspec/specs/ui-ux-settings/spec.md), [prywatność](openspec/specs/privacy-and-consent/spec.md), [usuwanie konta](openspec/specs/account-deletion/spec.md).
- **Ograniczenie logowania allowlistą e-mail:** opcjonalna allowlista w Cloud Firestore (`allowedEmails/{znormalizowanyEmail}`) i przełącznik `config/accessControl.enabled` z adresem kontaktowym administratora `config/accessControl.admin`; konta spoza listy widzą ekran „Brak dostępu” z komunikatem i wylogowaniem, brak/niepoprawna konfiguracja pokazuje osobny ekran błędu, a widoki publiczne działają bez logowania — [OpenSpec](openspec/changes/archive/2026-12-17-allowed-emails-login-restriction/proposal.md).

### Planowane


## Dokumentacja

Szczegóły wymagań i scenariusze znajdują się w [specyfikacjach OpenSpec](openspec/specs/). Katalog `docs/` nie jest obecnie częścią repozytorium; [historia zmian](CHANGELOG.md) jest prowadzona osobno.

## Licencja

BeeLog jest objęty licencją niekomercyjną. Zobacz plik [LICENSE](LICENSE), aby poznać warunki użycia.
