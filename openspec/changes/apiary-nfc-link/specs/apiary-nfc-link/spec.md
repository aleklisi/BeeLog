# Spec: Link NFC dla danego pasieczyska

## ADDED Requirements

### Requirement: Model i trwałość linku NFC pasieczyska
Dokument pasieczyska w Cloud Firestore SHALL przechowywać opcjonalne pole `nfcLink` typu tekstowego, a aplikacja SHALL dekodować jego brak jako pusty ciąg znaków i wyliczać link domyślny bez zapisywania go w bazie.

#### Scenario: Odczyt pasieczyska bez zapisanego linku NFC
- **WHEN** aplikacja wczytuje dokument `pasieczyska/{apiaryId}`, który nie zawiera pola `nfcLink`
- **THEN** model pasieczyska otrzymuje `nfcLink = ""`
- **AND** interfejs prezentuje wyliczony link domyślny `baseUrl + '#apiary/' + apiaryId`
- **AND** odczyt nie powoduje zapisu do Firestore

#### Scenario: Odczyt pasieczyska z zapisanym linkiem NFC
- **WHEN** dokument pasieczyska zawiera niepuste pole `nfcLink`
- **THEN** aplikacja używa zapisanej wartości bez zastępowania jej linkiem domyślnym
- **AND** wartość jest prezentowana w polu linku NFC w ustawieniach pasieczyska

#### Scenario: Zapis linku NFC przypisanego przez użytkownika
- **WHEN** właściciel pasieczyska zapisze niepusty link NFC
- **THEN** pole `nfcLink` zostaje zapisane w dokumencie tego pasieczyska
- **AND** link jest widoczny po ponownym otwarciu pasieczyska oraz po odświeżeniu aplikacji

#### Scenario: Wyczyszczenie linku NFC
- **WHEN** właściciel pasieczyska wyczyści pole linku NFC i potwierdzi zapis
- **THEN** do dokumentu zostaje zapisany `nfcLink = ""`
- **AND** interfejs ponownie prezentuje link domyślny jako wartość roboczą
- **AND** inne pasieczyska oraz ich linki pozostają bez zmian

#### Scenario: Brak zapisu przy samym otwarciu pasieczyska
- **WHEN** użytkownik otwiera pasieczysko bez zapisanego linku NFC i nie wykonuje żadnej akcji edycji
- **THEN** aplikacja nie wykonuje operacji zapisu dokumentu pasieczyska

---

### Requirement: Interfejs edycji linku NFC w pasieczysku
Widok ustawień/edycji pasieczyska SHALL udostępniać pole linku NFC oraz akcje kopiowania, czyszczenia, odczytu i zapisu tagu NFC, z czytelnym fallbackiem, gdy Web NFC nie jest wspierane.

#### Scenario: Edycja i kopiowanie linku NFC
- **WHEN** właściciel otworzy ustawienia pasieczyska
- **THEN** widzi pole tekstowe z aktualnym lub domyślnym linkiem NFC
- **AND** może edytować wartość oraz użyć przycisku „📋 Kopiuj link do NFC”
- **AND** po skopiowaniu otrzymuje potwierdzenie, a schowek zawiera przyciętą wartość linku

#### Scenario: Odczyt tagu NFC przez Web NFC
- **WHEN** przeglądarka wspiera Web NFC, a właściciel wybierze „📖 Odczytaj tag NFC”
- **THEN** aplikacja uruchamia skanowanie tagu przez `NDEFReader`
- **AND** po odczytaniu tekstu lub adresu URL pole linku zostaje wypełnione odczytaną wartością
- **AND** użytkownik musi jawnie zapisać zmianę, aby została utrwalona

#### Scenario: Zapis tagu NFC przez Web NFC
- **WHEN** przeglądarka wspiera Web NFC, a właściciel wybierze „✍️ Zapisz tag NFC” dla niepustego, poprawnego linku
- **THEN** aplikacja zapisuje ten link na tagu przez `NDEFReader.write`
- **AND** po sukcesie pokazuje potwierdzenie zapisu
- **AND** nie zapisuje linku w Firestore, jeśli użytkownik wcześniej nie zapisał formularza

#### Scenario: Brak wsparcia Web NFC
- **WHEN** przeglądarka nie udostępnia `NDEFReader`
- **THEN** przyciski odczytu i zapisu NFC są ukryte lub nieaktywne
- **AND** widoczny jest komunikat „Ta przeglądarka nie obsługuje Web NFC. Wpisz lub skopiuj link ręcznie.”
- **AND** edycja, kopiowanie i czyszczenie linku pozostają dostępne

#### Scenario: Anulowanie lub błąd operacji NFC
- **WHEN** użytkownik anuluje skanowanie, odmówi uprawnień lub zapis tagu zakończy się błędem
- **THEN** aplikacja pokazuje czytelny komunikat błędu
- **AND** zapisany wcześniej link w modelu i Firestore pozostaje niezmieniony

#### Scenario: Stan operacji NFC
- **WHEN** trwa odczyt lub zapis tagu NFC
- **THEN** interfejs pokazuje stan „Odczytuję…” lub „Zapisuję…”
- **AND** ponowne kliknięcie tej samej akcji jest zablokowane do zakończenia operacji

#### Scenario: Niebieska stylizacja akcji NFC
- **WHEN** użytkownik widzi akcje NFC pasieczyska w trybie jasnym lub ciemnym
- **THEN** przyciski używają istniejącej klasy `ui-btn-nfc`
- **AND** mają czytelny tekst, widoczny stan hover i focus oraz dostępny rozmiar dotykowy

---

### Requirement: Walidacja i unikalność linku NFC pasieczyska
Aplikacja SHALL przycinać wartość linku przed zapisem, blokować duplikat wśród pasieczysk tego samego użytkownika i ostrzegać o kolizji z linkiem innego zasobu bez blokowania zapisu.

#### Scenario: Przycinanie białych znaków
- **WHEN** użytkownik wpisze link z wiodącymi lub końcowymi spacjami
- **THEN** aplikacja zapisuje i porównuje wartość po `String.trim`
- **AND** pole po zapisie pokazuje wartość bez zbędnych spacji

#### Scenario: Duplikat wśród pasieczysk
- **WHEN** użytkownik próbuje zapisać link identyczny z linkiem innego pasieczyska tego samego użytkownika
- **THEN** zapis jest blokowany
- **AND** przy polu pojawia się błąd „Ten link NFC jest już przypisany do innego pasieczyska.”

#### Scenario: Zapis bez zmiany własnego linku
- **WHEN** użytkownik edytuje pasieczysko i zapisuje ten sam link, który jest już przypisany do tego pasieczyska
- **THEN** zapis jest dozwolony
- **AND** aplikacja nie traktuje własnego linku jako duplikatu

#### Scenario: Kolizja z linkiem ula, ulika lub ramki hodowlanej
- **WHEN** użytkownik zapisuje link, który jest już używany przez ul, ulik lub ramkę hodowlaną
- **THEN** zapis jest dozwolony
- **AND** aplikacja pokazuje ostrzeżenie o możliwej niejednoznaczności skanów
- **AND** ostrzeżenie nie blokuje zapisu

#### Scenario: Pusty link
- **WHEN** użytkownik zapisze puste pole linku NFC
- **THEN** zapis jest dozwolony i ustawia `nfcLink = ""`
- **AND** aplikacja nie traktuje pustej wartości jako duplikatu

#### Scenario: Link zewnętrzny lub identyfikator tagu
- **WHEN** użytkownik zapisze adres spoza aplikacji BeeLog lub dowolny identyfikator tagu
- **THEN** wartość jest przechowywana bez modyfikacji
- **AND** aplikacja nie próbuje automatycznie otwierać takiego adresu jako widoku BeeLog

---

### Requirement: Deep link `#apiary/{apiaryId}`
Aplikacja SHALL obsługiwać deep link `#apiary/{apiaryId}` prowadzący do pasieczyska, zarówno przy starcie aplikacji, jak i po zmianie fragmentu adresu oraz po zalogowaniu.

#### Scenario: Otwarcie deep linku przez zalogowanego właściciela
- **WHEN** zalogowany właściciel otworzy adres `baseUrl#apiary/{apiaryId}`
- **THEN** aplikacja wczytuje pasieczyska i otwiera widok tego pasieczyska
- **AND** dla pasieczyska towarowego otwiera listę uli, a dla trutowiska listę ulików
- **AND** nagłówek pokazuje nazwę pasieczyska

#### Scenario: Deep link przed zalogowaniem
- **WHEN** niezalogowany użytkownik otworzy `baseUrl#apiary/{apiaryId}`
- **THEN** aplikacja zapisuje oczekujący deep link
- **AND** po zalogowaniu i wczytaniu pasieczysk otwiera pasieczysko, jeśli należy do użytkownika
- **AND** w przeciwnym razie pokazuje komunikat „Nie znaleziono pasieczyska” i nie otwiera pustego widoku

#### Scenario: Zmiana fragmentu adresu w działającej aplikacji
- **WHEN** aplikacja jest już otwarta, a fragment adresu zmieni się na `#apiary/{apiaryId}`
- **THEN** port `hashChanged` przekazuje wartość do Elma
- **AND** aplikacja przechodzi do wskazanego pasieczyska bez pełnego przeładowania strony

#### Scenario: Niepoprawny lub nieistniejący deep link
- **WHEN** adres zawiera `#apiary/` bez identyfikatora albo identyfikator nie istnieje
- **THEN** aplikacja nie wykonuje nawigacji do nieistniejącego widoku
- **AND** pokazuje komunikat o błędzie lub pozostaje w bieżącym widoku
- **AND** nie występuje błąd działania aplikacji

#### Scenario: Deep link do usuniętego pasieczyska
- **WHEN** użytkownik otworzy deep link pasieczyska, które zostało usunięte lub nie należy do niego
- **THEN** aplikacja pokazuje komunikat „Nie znaleziono pasieczyska”
- **AND** pozostaje na liście pasieczysk lub w widoku logowania

#### Scenario: Link zewnętrzny w polu NFC
- **WHEN** pole linku NFC zawiera adres zewnętrzny, a użytkownik wybierze akcję otwarcia
- **THEN** aplikacja nie nawiguje do niego jako do widoku BeeLog
- **AND** udostępnia wyłącznie kopiowanie wartości; nie oferuje akcji „otwórz” jako widoku BeeLog

---

### Requirement: Uprawnienia do edycji linku NFC pasieczyska
Aplikacja SHALL zezwalać na odczyt i edycję linku NFC pasieczyska wyłącznie właścicielowi pasieczyska, zgodnie z regułami Cloud Firestore.

#### Scenario: Właściciel edytuje link NFC
- **WHEN** zalogowany użytkownik jest właścicielem pasieczyska (`adminId == uid`)
- **THEN** może odczytać, skopiować, zmienić i wyczyścić link NFC
- **AND** zapis przechodzi reguły Firestore

#### Scenario: Inny użytkownik próbuje edytować link NFC
- **WHEN** użytkownik niebędący właścicielem próbuje odczytać lub zapisać dokument pasieczyska
- **THEN** reguły Firestore odmawiają dostępu
- **AND** aplikacja pokazuje komunikat błędu bez ujawniania danych pasieczyska

#### Scenario: Brak logowania
- **WHEN** niezalogowany użytkownik próbuje odczytać dokument pasieczyska
- **THEN** reguły Firestore odmawiają dostępu
- **AND** aplikacja nie wyświetla linku NFC ani danych pasieczyska

---

### Requirement: Spójność interfejsu, i18n i trybu ciemnego
Obsługa linku NFC pasieczyska SHALL być spójna wizualnie z resztą aplikacji, przetłumaczona na języki polski i angielski oraz czytelna w trybie jasnym i ciemnym (`dark:`).

#### Scenario: Widoczność w trybie jasnym i ciemnym
- **WHEN** użytkownik przegląda lub edytuje link NFC pasieczyska w trybie jasnym lub ciemnym
- **THEN** pole, przyciski akcji i komunikaty stanu są czytelne i mają wystarczający kontrast
- **AND** stylizacja jest spójna z istniejącymi akcjami NFC uli i ulików

#### Scenario: Przełączenie języka
- **WHEN** użytkownik zmieni język aplikacji na polski lub angielski
- **THEN** etykiety, przyciski i komunikaty dotyczące linku NFC pasieczyska są wyświetlane w wybranym języku
- **AND** nie pojawiają się nieprzetłumaczone teksty

#### Scenario: Układ mobilny
- **WHEN** użytkownik otworzy ustawienia pasieczyska na wąskim ekranie
- **THEN** pole linku i akcje NFC zawijają się bez poziomego przewijania
- **AND** przyciski pozostają dostępne dotykowo

---

### Requirement: Testy i obserwowalność linku NFC pasieczyska
Zmiana SHALL być pokryta testami jednostkowymi, E2E i testami reguł Firestore, a błędy operacji NFC SHALL być raportowane bez ujawniania danych wrażliwych.

#### Scenario: Testy jednostkowe modelu i walidacji
- **WHEN** uruchomione zostaną testy Elm
- **THEN** testy obejmują dekodowanie brakującego `nfcLink`, link domyślny, przycinanie, unikalność wśród pasieczysk, kolizję między typami oraz parsowanie `#apiary/{id}`

#### Scenario: Test E2E przypisania i czyszczenia linku
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje on przypisanie linku, kopiowanie, wyczyszczenie, ponowne otwarcie pasieczyska oraz widoczny komunikat o braku Web NFC w przeglądarce testowej

#### Scenario: Test reguł Firestore
- **WHEN** uruchomione zostaną testy reguł
- **THEN** właściciel może zapisać `nfcLink`, inny użytkownik nie może, a odczyt bez logowania jest zabroniony

#### Scenario: Błąd operacji NFC
- **WHEN** operacja Web NFC zakończy się błędem
- **THEN** aplikacja pokazuje komunikat bez zapisywania linku i bez ujawniania szczegółów technicznych w interfejsie
- **AND** zdarzenie nie jest wysyłane do analityki z pełną wartością linku
