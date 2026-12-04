# Spec: Link NFC dla danego pasieczyska

## ADDED Requirements

### Requirement: Model i trwałość linku NFC pasieczyska
Link NFC pasieczyska SHALL być wyliczany jako `baseUrl + '#apiary/' + apiaryId`, tylko do odczytu i bez zapisywania pola `nfcLink` w Cloud Firestore.

#### Scenario: Odczyt pasieczyska bez zapisanego linku NFC
- **WHEN** aplikacja wczytuje dokument `pasieczyska/{apiaryId}`, który nie zawiera pola `nfcLink`
- **THEN** interfejs prezentuje `baseUrl + '#apiary/' + apiaryId`
- **AND** model udostępnia wygenerowany link do kopiowania i zapisu na tagu NFC
- **AND** odczyt nie powoduje zapisu do Firestore

#### Scenario: Ignorowanie wcześniej zapisanego linku
- **WHEN** dokument pasieczyska zawiera starsze pole `nfcLink` z niestandardową wartością
- **THEN** aplikacja ignoruje tę wartość i generuje link z id pasieki
- **AND** nie aktualizuje dokumentu Firestore

#### Scenario: Brak zapisu przy samym otwarciu pasieczyska
- **WHEN** użytkownik otwiera pasieczysko bez zapisanego linku NFC i nie wykonuje żadnej akcji edycji
- **THEN** aplikacja nie wykonuje operacji zapisu dokumentu pasieczyska

---

### Requirement: Interfejs linku NFC w pasieczysku
Widok edycji pasieczyska SHALL udostępniać link NFC tylko do odczytu oraz akcje kopiowania i zapisu tego linku na tagu NFC, z czytelnym fallbackiem, gdy Web NFC nie jest wspierane.

#### Scenario: Odczyt i kopiowanie linku NFC
- **WHEN** właściciel otworzy ustawienia pasieczyska
- **THEN** widzi pole tylko do odczytu z linkiem `baseUrl + '#apiary/' + apiaryId`
- **AND** może użyć przycisku „📋 Kopiuj link do NFC”
- **AND** po skopiowaniu otrzymuje potwierdzenie, a schowek zawiera przyciętą wartość linku

#### Scenario: Link pasieki jest nieedytowalny
- **WHEN** użytkownik otworzy modal edycji pasieki
- **THEN** pole linku jest tylko do odczytu i nie ma akcji czyszczenia ani odczytu tagu
- **AND** zapis nazwy pasieki nie zapisuje pola `nfcLink`

#### Scenario: Zapis tagu NFC przez Web NFC
- **WHEN** przeglądarka wspiera Web NFC, a właściciel wybierze „✍️ Zapisz tag NFC” dla niepustego, poprawnego linku
- **THEN** aplikacja zapisuje ten link na tagu przez `NDEFReader.write`
- **AND** po sukcesie pokazuje potwierdzenie zapisu
- **AND** nie zapisuje linku w Firestore, jeśli użytkownik wcześniej nie zapisał formularza

#### Scenario: Brak wsparcia Web NFC
- **WHEN** przeglądarka nie udostępnia `NDEFReader`
- **THEN** przycisk zapisu tagu NFC jest ukryty
- **AND** widoczny jest komunikat, że link można skopiować ręcznie
- **AND** kopiowanie linku pozostaje dostępne

#### Scenario: Błąd zapisu tagu NFC
- **WHEN** zapis tagu zakończy się błędem lub użytkownik odmówi uprawnień
- **THEN** aplikacja pokazuje czytelny komunikat błędu
- **AND** wygenerowany link pasieki pozostaje niezmieniony

#### Scenario: Stan operacji NFC
- **WHEN** trwa zapis tagu NFC
- **THEN** interfejs pokazuje stan „Zapisuję…”
- **AND** ponowne kliknięcie tej samej akcji jest zablokowane do zakończenia operacji

#### Scenario: Niebieska stylizacja akcji NFC
- **WHEN** użytkownik widzi akcje NFC pasieczyska w trybie jasnym lub ciemnym
- **THEN** przyciski używają istniejącej klasy `ui-btn-nfc`
- **AND** mają czytelny tekst, widoczny stan hover i focus oraz dostępny rozmiar dotykowy

---

### Requirement: Deterministyczny link NFC pasieczyska
Aplikacja SHALL wyliczać link pasieki z `baseUrl` i `apiaryId`; użytkownik nie może przypisać, wyczyścić ani wczytać innej wartości.

#### Scenario: Ten sam link po odświeżeniu
- **WHEN** aplikacja ponownie wczyta pasiekę o danym id
- **THEN** generuje ten sam link `baseUrl + '#apiary/' + apiaryId`
- **AND** nie wykonuje zapisu Firestore z tego powodu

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

#### Scenario: Stały link aplikacji
- **WHEN** użytkownik otworzy link NFC pasieki
- **THEN** fragment adresu wskazuje `#apiary/{apiaryId}`
- **AND** link nie może być zastąpiony adresem zewnętrznym

---

### Requirement: Dostęp do linku NFC pasieczyska
Aplikacja SHALL wyświetlać wygenerowany link NFC w modalnym widoku edycji pasieki; dostęp do danych pasieki SHALL pozostać chroniony istniejącymi regułami Cloud Firestore.

#### Scenario: Właściciel widzi link NFC
- **WHEN** zalogowany użytkownik jest właścicielem pasieczyska (`adminId == uid`)
- **THEN** może odczytać i skopiować link NFC
- **AND** aplikacja nie zapisuje `nfcLink` w Firestore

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

#### Scenario: Testy jednostkowe modelu i linku
- **WHEN** uruchomione zostaną testy Elm
- **THEN** testy obejmują dekodowanie brakującego `nfcLink`, generowanie linku z identyfikatora oraz parsowanie `#apiary/{id}`

#### Scenario: Test E2E tylko do odczytu
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje on pole `readonly`, kopiowanie, zapis wygenerowanego linku na tag oraz brak akcji wyczyszczenia/odczytu
- **AND** zapis nazwy nie zapisuje pola linku

#### Scenario: Test reguł Firestore
- **WHEN** uruchomione zostaną testy reguł
- **THEN** właściciel może odczytać i aktualizować pasiekę, a inny użytkownik nie może jej odczytać ani zmienić

#### Scenario: Błąd operacji NFC
- **WHEN** operacja Web NFC zakończy się błędem
- **THEN** aplikacja pokazuje komunikat bez zapisywania linku i bez ujawniania szczegółów technicznych w interfejsie
- **AND** zdarzenie nie jest wysyłane do analityki z pełną wartością linku
