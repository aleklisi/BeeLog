# Spec: Wsparcie oferty pasieki i materiałów promocyjnych z QR/NFC

## ADDED Requirements

### Requirement: Model oferty w publicznym profilu pasieki
Publiczny profil pasieki SHALL przechowywać uporządkowaną listę pozycji oferty oraz opcjonalną notatkę oferty w Markdown, bez tworzenia odrębnej kolekcji, strony ani systemu zamówień.

#### Scenario: Zapis pozycji oferty
- **WHEN** właściciel profilu zapisze pozycję oferty z nazwą, opcjonalnym opisem, opcjonalnym tekstem ceny i znacznikiem dostępności
- **THEN** pozycja zostaje zapisana w tablicy `offerItems` dokumentu profilu publicznego
- **AND** otrzymuje stabilny identyfikator `id`, który nie zmienia się przy edycji ani zmianie kolejności
- **AND** kolejność w tablicy odpowiada kolejności prezentacji

#### Scenario: Pusty profil bez oferty
- **WHEN** dokument profilu nie zawiera pól `offerItems` ani `offerNoteMarkdown`
- **THEN** aplikacja dekoduje ofertę jako pustą listę i pusty tekst
- **AND** publiczna strona pasieki nie renderuje sekcji „Oferta”
- **AND** odczyt nie powoduje błędu ani zapisu do Firestore

#### Scenario: Limit liczby pozycji
- **WHEN** profil zawiera już 20 pozycji oferty
- **THEN** aplikacja blokuje dodanie 21. pozycji
- **AND** pokazuje komunikat o maksymalnej liczbie pozycji
- **AND** istniejące pozycje pozostają bez zmian

#### Scenario: Walidacja pojedynczej pozycji
- **WHEN** użytkownik próbuje zapisać pozycję bez nazwy lub z nazwą dłuższą niż 80 znaków
- **THEN** zapis pozycji jest blokowany
- **AND** pole nazwy pokazuje czytelny błąd
- **AND** opis powyżej 300 znaków oraz tekst ceny powyżej 60 znaków również blokują zapis

#### Scenario: Brak ceny
- **WHEN** pozycja oferty nie ma ustawionego `priceText`
- **THEN** publiczna strona renderuje pozycję bez ceny
- **AND** nie wyświetla „0 zł”, „brak ceny” ani pustego elementu ceny

#### Scenario: Limit notatki oferty
- **WHEN** użytkownik próbuje zapisać `offerNoteMarkdown` dłuższy niż 2000 znaków
- **THEN** zapis jest blokowany, a przy polu pojawia się komunikat o limicie
- **AND** treść nie jest przycinana po cichu
- **AND** pozycje oferty pozostają bez zmian
- **AND** renderer Markdown nadal blokuje surowy HTML

#### Scenario: Zakres funkcjonalny bez sprzedaży
- **WHEN** użytkownik przegląda lub edytuje ofertę
- **THEN** aplikacja nie udostępnia koszyka, składania zamówień, płatności ani stanów magazynowych
- **AND** oferta pozostaje wyłącznie informacyjna

---

### Requirement: Edytor oferty w ustawieniach profilu publicznego
Ustawienia publicznego profilu pasieki SHALL udostępniać edytor oferty z dodawaniem, edycją, usuwaniem, zmianą kolejności, przełącznikiem dostępności i podglądem.

#### Scenario: Dodanie pozycji oferty
- **WHEN** właściciel wybierze „Dodaj pozycję”, uzupełni nazwę i zapisze
- **THEN** nowa pozycja pojawia się na końcu listy oferty
- **AND** jest domyślnie dostępna (`available == true`)
- **AND** formularz pozostaje otwarty lub zamyka się zgodnie z istniejącym wzorcem modali, bez utraty pozostałych pozycji

#### Scenario: Edycja istniejącej pozycji
- **WHEN** właściciel zmieni nazwę, opis, cenę lub dostępność pozycji i zapisze
- **THEN** zmiany są widoczne w edytorze i podglądzie
- **AND** identyfikator pozycji oraz jej miejsce na liście pozostają bez zmian, o ile użytkownik nie zmieni kolejności

#### Scenario: Usunięcie pozycji
- **WHEN** właściciel wybierze usunięcie pozycji i potwierdzi
- **THEN** pozycja znika z listy i z podglądu
- **AND** pozostałe pozycje zachowują kolejność
- **AND** anulowanie potwierdzenia nie usuwa pozycji

#### Scenario: Zmiana kolejności pozycji
- **WHEN** właściciel przesunie pozycję w górę lub w dół
- **THEN** nowa kolejność zostaje zapisana w tablicy `offerItems`
- **AND** publiczna strona oraz podgląd prezentują pozycje w tej samej kolejności

#### Scenario: Przełączenie dostępności
- **WHEN** właściciel wyłączy dostępność pozycji
- **THEN** pozycja pozostaje w ofercie, ale jest oznaczona jako niedostępna
- **AND** publiczna strona przenosi ją po dostępnych pozycjach
- **AND** ponowne włączenie przywraca ją do grupy dostępnych z zachowaniem kolejności

#### Scenario: Podgląd oferty
- **WHEN** właściciel otworzy podgląd oferty
- **THEN** widzi sekcję „Oferta” w układzie zbliżonym do publicznego profilu
- **AND** podgląd respektuje grupowanie dostępnych przed niedostępnymi
- **AND** podgląd nie wymaga publikacji profilu, ale wyraźnie informuje, gdy profil nie jest opublikowany

#### Scenario: Ochrona pozostałych danych profilu
- **WHEN** właściciel zapisuje zmiany oferty
- **THEN** treść Markdown, zdjęcie, adres, telefon i ustawienie publikacji profilu pozostają niezmienione
- **AND** zapis oferty nie nadpisuje innych pól dokumentu profilu

#### Scenario: Edycja tylko przez właściciela
- **WHEN** użytkownik niebędący właścicielem profilu próbuje zapisać ofertę
- **THEN** reguły Firestore odmawiają zapisu
- **AND** aplikacja pokazuje komunikat błędu bez ujawniania danych profilu

---

### Requirement: Publiczna prezentacja oferty na stronie `/{slug}`
Publiczna strona pasieki SHALL renderować sekcję „Oferta” wyłącznie dla opublikowanego profilu i wyłącznie wtedy, gdy oferta zawiera treść, z dostępnymi pozycjami przed niedostępnymi.

#### Scenario: Wyświetlenie oferty na opublikowanej stronie
- **WHEN** odwiedzający otworzy `/{slug}` opublikowanego profilu z niepustą ofertą
- **THEN** strona renderuje sekcję „Oferta” z pozycjami w zapisanej kolejności
- **AND** pozycje dostępne są wyświetlane przed niedostępnymi
- **AND** każda pozycja pokazuje nazwę oraz opcjonalny opis i tekst ceny, jeśli zostały ustawione

#### Scenario: Oznaczenie pozycji niedostępnej
- **WHEN** pozycja ma `available == false`
- **THEN** jest widoczna z etykietą „Chwilowo niedostępne” lub jej tłumaczeniem w języku strony
- **AND** jest wizualnie wyciszona, ale pozostaje czytelna w trybie jasnym i ciemnym

#### Scenario: Pusta oferta
- **WHEN** opublikowany profil nie ma żadnych pozycji ani notatki oferty
- **THEN** sekcja „Oferta” nie jest renderowana
- **AND** strona nie pokazuje pustego nagłówka ani placeholdera

#### Scenario: Notatka oferty
- **WHEN** profil ma ustawione `offerNoteMarkdown`
- **THEN** notatka jest renderowana w sekcji „Oferta” tym samym bezpiecznym rendererem Markdown co treść profilu
- **AND** surowy HTML oraz linki o schematach innych niż `http`, `https`, `mailto` i względne są blokowane

#### Scenario: Kontakt i prywatność
- **WHEN** odwiedzający przegląda ofertę
- **THEN** widzi wyłącznie dane publiczne: nazwę pasieki, ofertę, opcjonalny telefon i adres
- **AND** nie widzi adresu e-mail, identyfikatora użytkownika ani danych administratora
- **AND** brak telefonu ukrywa wiersz telefonu bez pozostawiania pustego miejsca

#### Scenario: Odpublikowanie profilu
- **WHEN** właściciel odpublikuje profil
- **THEN** publiczna strona nie renderuje oferty ani danych kontaktowych
- **AND** wcześniej wygenerowany kod QR nie ujawnia oferty

---

### Requirement: Lokalne generowanie kodu QR do publicznej strony pasieki
Aplikacja SHALL generować kod QR kodujący dokładny publiczny adres `origin + '/' + slug` lokalnie w przeglądarce, bez zewnętrznej usługi QR.

#### Scenario: Generowanie kodu QR dla opublikowanego profilu
- **WHEN** właściciel otworzy sekcję promocji opublikowanego profilu z ustawionym `slug`
- **THEN** aplikacja generuje kod QR dla adresu `origin + '/' + slug`
- **AND** payload nie zawiera fragmentu `#`, parametrów śledzących ani końcowego ukośnika
- **AND** kod jest generowany przez lokalny pakiet `qrcode` wywołany portem JS, bez żądania do zewnętrznego API

#### Scenario: Podgląd i kopiowanie linku
- **WHEN** kod QR został wygenerowany
- **THEN** użytkownik widzi podgląd kodu oraz pełny adres URL jako tekst
- **AND** przycisk „Kopiuj link” kopiuje dokładnie ten adres
- **AND** po skopiowaniu pojawia się potwierdzenie

#### Scenario: Pobranie PNG
- **WHEN** użytkownik wybierze „Pobierz PNG”
- **THEN** przeglądarka pobiera plik `qr-{slug}.png`
- **AND** obraz ma co najmniej 512×512 px oraz zachowany margines wokół kodu
- **AND** kod pozostaje czytelny po wydruku w rozmiarze etykiety

#### Scenario: Pobranie SVG
- **WHEN** użytkownik wybierze „Pobierz SVG”
- **THEN** przeglądarka pobiera plik `qr-{slug}.svg` zawierający wektorowy kod QR
- **AND** plik można otworzyć w edytorze grafiki wektorowej bez zniekształceń

#### Scenario: Brak publikacji lub adresu
- **WHEN** profil nie jest opublikowany albo nie ma ustawionego `slug`
- **THEN** akcje generowania i pobierania QR są nieaktywne
- **AND** widoczny jest komunikat „Opublikuj profil i ustaw adres strony, aby wygenerować kod QR.”

#### Scenario: Błąd generowania QR
- **WHEN** lokalne generowanie kodu QR zakończy się błędem
- **THEN** aplikacja pokazuje czytelny komunikat
- **AND** nie otwiera zewnętrznego serwisu QR jako fallbacku
- **AND** pozostałe funkcje profilu pozostają dostępne

---

### Requirement: Etykieta promocyjna do druku w formacie A4
Aplikacja SHALL udostępniać widok etykiety do druku zawierający nazwę pasieki, kod QR, pełny adres strony i opcjonalny telefon, przygotowany na arkusz A4.

#### Scenario: Otwarcie widoku etykiety
- **WHEN** właściciel wybierze „Drukuj etykietę” dla opublikowanego profilu z wygenerowanym QR
- **THEN** aplikacja pokazuje widok etykiety w formacie A4
- **AND** etykieta zawiera nazwę pasieki, kod QR, pełny adres URL jako tekst oraz telefon, jeśli został ustawiony
- **AND** etykieta nie zawiera adresu e-mail ani elementów nawigacji aplikacji

#### Scenario: Druk etykiety
- **WHEN** użytkownik uruchomi druk z widoku etykiety
- **THEN** przeglądarka otwiera systemowe okno druku
- **AND** reguły `@media print` ukrywają menu, przyciski i inne elementy interfejsu
- **AND** kod QR oraz teksty pozostają czytelne i nie są przycinane

#### Scenario: Etykieta bez telefonu
- **WHEN** profil nie ma ustawionego telefonu
- **THEN** etykieta nie zawiera wiersza telefonu
- **AND** układ nie pozostawia pustego pola w miejscu telefonu

#### Scenario: Etykieta dla nieopublikowanego profilu
- **WHEN** profil nie jest opublikowany
- **THEN** akcja druku etykiety jest nieaktywna
- **AND** aplikacja wyjaśnia, że najpierw trzeba opublikować profil

---

### Requirement: Zapis adresu publicznej strony na tag NFC
Aplikacja SHALL umożliwiać zapisanie publicznego adresu strony pasieki na tag NFC przez istniejące narzędzia NFC pasieczyska, wyłącznie przy wsparciu Web NFC.

#### Scenario: Zapis adresu strony na tag NFC
- **WHEN** przeglądarka wspiera Web NFC, profil jest opublikowany, a właściciel wybierze zapis na tag
- **THEN** aplikacja zapisuje na tagu dokładny adres `origin + '/' + slug`
- **AND** po sukcesie pokazuje potwierdzenie
- **AND** korzysta z portów i niebieskiej stylizacji NFC z funkcji `apiary-nfc-link`

#### Scenario: Brak wsparcia Web NFC
- **WHEN** przeglądarka nie udostępnia `NDEFReader`
- **THEN** akcja zapisu NFC jest ukryta lub nieaktywna
- **AND** widoczny jest komunikat o braku wsparcia z wskazaniem ręcznego kopiowania linku
- **AND** generowanie QR, pobieranie i druk pozostają dostępne

#### Scenario: Anulowanie zapisu NFC
- **WHEN** użytkownik anuluje zapis lub odmówi uprawnień
- **THEN** aplikacja pokazuje komunikat bez zmiany danych profilu
- **AND** wcześniej wygenerowany QR i link pozostają bez zmian

---

### Requirement: Prywatność, publikacja i reguły dostępu
Oferta i materiały promocyjne SHALL ujawniać wyłącznie dane opublikowanego profilu i SHALL być zapisywane wyłącznie przez właściciela.

#### Scenario: Publiczny odczyt opublikowanego profilu
- **WHEN** niezalogowany odwiedzający odczytuje dane profilu publicznego
- **THEN** otrzymuje wyłącznie pola potrzebne do renderowania strony i oferty
- **AND** nie otrzymuje adresu e-mail, `uid` ani danych innych użytkowników

#### Scenario: Publiczny odczyt nieopublikowanego profilu
- **WHEN** odwiedzający próbuje odczytać profil, który nie jest opublikowany
- **THEN** reguły Firestore odmawiają dostępu do danych
- **AND** aplikacja pokazuje stan „profil niedostępny” bez ujawniania oferty

#### Scenario: Zapis oferty przez właściciela
- **WHEN** zalogowany właściciel zapisuje `offerItems` lub `offerNoteMarkdown`
- **THEN** reguły Firestore zezwalają na zapis
- **AND** inne pola dokumentu pozostają niezmienione

#### Scenario: Brak ujawnienia e-maila w materiałach
- **WHEN** aplikacja renderuje ofertę, kod QR lub etykietę
- **THEN** żaden z tych elementów nie zawiera adresu e-mail właściciela
- **AND** kod QR koduje wyłącznie publiczny adres strony

---

### Requirement: Spójność interfejsu, i18n i trybu ciemnego
Elementy oferty i materiałów promocyjnych SHALL być spójne wizualnie z aplikacją, responsywne, przetłumaczone PL/EN i czytelne w trybie jasnym oraz ciemnym (`dark:`).

#### Scenario: Widoczność w trybie jasnym i ciemnym
- **WHEN** użytkownik przegląda edytor, podgląd, QR lub etykietę w trybie jasnym albo ciemnym
- **THEN** teksty, przyciski, obramowania i tła mają wystarczający kontrast
- **AND** stylizacja jest spójna z pozostałymi widokami BeeLog

#### Scenario: Przełączenie języka
- **WHEN** użytkownik zmieni język aplikacji na polski lub angielski
- **THEN** etykiety oferty, komunikaty walidacji, etykieta „Chwilowo niedostępne” i przyciski materiałów promocyjnych są wyświetlane w wybranym języku
- **AND** publiczna strona korzysta z języka zgodnego z `apiary-public-page-and-directory`, a etykieta niedostępności ma wariant polski i angielski

#### Scenario: Układ mobilny
- **WHEN** użytkownik otworzy edytor oferty na wąskim ekranie
- **THEN** formularz pozycji, przyciski kolejności i akcje QR zawijają się bez poziomego przewijania
- **AND** wszystkie akcje pozostają dostępne dotykowo

---

### Requirement: Testy oferty i materiałów promocyjnych
Zmiana SHALL być pokryta testami jednostkowymi, E2E i testami reguł Firestore obejmującymi ofertę, QR, druk i prywatność.

#### Scenario: Testy jednostkowe modelu i payloadu QR
- **WHEN** uruchomione zostaną testy Elm
- **THEN** testy obejmują limit 20 pozycji, wymagane `name`, limity długości, reorder, grupowanie dostępnych przed niedostępnymi, ukrywanie pustej sekcji oraz payload `origin + '/' + slug`

#### Scenario: Test E2E edycji i publikacji oferty
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje on dodanie, edycję, usunięcie i zmianę kolejności pozycji, przełączenie dostępności oraz widoczność oferty po publikacji i jej ukrycie po odpublikowaniu

#### Scenario: Test E2E materiałów promocyjnych
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje wygenerowanie QR, pobranie PNG i SVG, skopiowanie linku oraz otwarcie widoku etykiety i wywołanie druku z zamockowanym `window.print`

#### Scenario: Test reguł Firestore
- **WHEN** uruchomione zostaną testy reguł
- **THEN** właściciel może zapisać ofertę, obcy użytkownik nie może, a publiczny odczyt działa wyłącznie dla opublikowanego profilu

#### Scenario: Test braku zewnętrznych usług QR
- **WHEN** uruchomiony zostanie test generowania QR
- **THEN** test weryfikuje, że żądanie sieciowe do zewnętrznego serwisu QR nie jest wykonywane
- **AND** kod jest generowany lokalnie
