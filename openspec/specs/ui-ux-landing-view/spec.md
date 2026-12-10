# ui-ux-landing-view

## Purpose

Strona startowa BeeLog dla użytkownika niezalogowanego (widok publiczny `PublicLandingView` / `LoginView`). Prezentuje projekt, listę dostępnych funkcji oraz zachęca do przejścia do katalogu pasiek i publicznych profili pszczelarzy.

## Stan obecny (analiza)

- Jeden wąski kontener `max-w-3xl`, układ jednokolumnowy — na telefonie wystarczający, na laptopie pozostawia duże puste po bokach.
- Kolory nagłówka, tekstu i linków są sztywno wpisane inline (`style "color"`), ciemny motyw obsługiwany warunkowo, ale bez użycia klas Tailwind.
- Przycisk CTA („Zobacz katalog pasiek” / „Browse apiaries”) to zwykły odsyłacz bez wyraźnej roli przycisku i bez minimalnego celu dotykowego 44px.
- Lista funkcji to jednokolumnowa wypunktowana lista — na dużym ekranie można by ją przedstawić dwukolumnowo.
- Brak jawnego stanu pustego/ładowania — nie dotyczy (strona statyczna), ale brak jest wyraźnego separatora sekcji O projekcie od funkcji.

## Możliwości poprawy UI/UX

### Telefon (do ok. 639px)
- Cała zawartość musi mieścić się w viewportcie od 360px bez poziomego przewijania (stosować `ui-responsive-layout`).
- Nagłówek i opis zachowują pełną szerokość; link CTA jako przycisk z celem dotykowym ≥ 44px i pełną lub dużą szerokością na wąskim ekranie.
- Lista funkcji pozostaje jednokolumnowa z wyraźnymi odstępami.

### Laptop / komputer (od 768px)
- Kontener może poszerzyć się do ergonomicznej szerokości czytania, lista funkcji może układać się dwukolumnowo, CTA pozostaje wyraźny i nie rozciąga się na cały ekran.
- Akcje nagłówka (jeśli zostaną dodane) układają się obok tytułu.

## Requirements

### Requirement: Czytelny układ strony startowej na telefonie i laptopie
Strona startowa MUST wyświetlać się poprawnie zarówno na wąskim ekranie telefonu, jak na szerokim ekranie laptopa, bez poziomego przepełnienia i bez pozostawiania wąskiej kolumny na dużym ekranie.

#### Scenario: Strona na wąskim ekranie telefonu
- **WHEN** użytkownik otwiera stronę startową na urządzeniu o szerokości 375px
- **THEN** tytuł, opis, lista funkcji i przycisk CTA mieści się w szerokości viewportu
- **AND** poziomy pasek przewijania strony nie pojawia się
- **AND** tekst nie jest przycinany ani nie rozpływa układem

#### Scenario: Strona na laptopie
- **WHEN** użytkownik otwiera stronę startową na ekranie o szerokości 1280px
- **THEN** główny kontener zachowuje ograniczoną, wygodną szerokość czytania
- **AND** lista funkcji nie wymaga poziomego przewijania

### Requirement: Przycisk CTA wygodny w dotyku i klikalny
Przycisk wyjścia do katalogu pasiek MUST mieć wyraźną rolę przycisku, cel dotykowy co najmniej 44px na telefonie i być dobrze widoczny w obu motywach.

#### Scenario: Aktywacja CTA na telefonie
- **WHEN** użytkownik dotyka przycisku CTA na ekranie o szerokości 375px
- **THEN** nawigacja do katalogu pasiek (`/nasze-pasieki`) jest iniciowana
- **AND** przycisk ma cel dotykowy co najmniej 44px wysokości i wyraźny stan fokusu

#### Scenario: CTA w obu motywach
- **WHEN** użytkownik przegląda stronę startową w motywie jasnym i ciemnym
- **THEN** przycisk CTA ma wystarczający kontrast i czytelną etykietę w obu motywach

### Requirement: Lista funkcji czytelna na każdym ekranie
Wypunktowana lista funkcji MUST być czytelna na telefonie i na laptopie, z długimi opisami zawijanymi bez rozpychania układu.

#### Scenario: Długie opisy funkcji na telefonie
- **WHEN** użytkownik otwiera listę funkcji na ekranie 375px
- **THEN** każdy opis zawija się w obrębie karty/szerokości ekranu
- **AND** żaden opis nie powoduje poziomego przepełnienia
