# ui-ux-public-directory

## Purpose

Publiczny katalog pasiek z mapą (`PublicProfile.elm` — widok katalogu) — lista opublikowanych profili pszczelarzy, mapa pasiek (Leaflet) z geokodowanymi lokalizacjami z adresów przez OpenStreetMap/Nominatim, zapis lokalizacji w pamięci przeglądarki oraz nawigacja do profili publicznych.

## Stan obecny (analiza)

- Mapa `#public-directory-map` o wysokości 20rem (24rem od 768px) na pełnej szerokości — na telefonie mapa zajmująca sporo miejsca pionowego nad listą; na laptopie dobrze.
- Lista profili poniżej mapy — na telefonie przewinięcie mapy wymaga dużo scrollowania przed listą.
- Markery pasiek i pop-upy z nazwą i linkiem do profilu — pop-upy Leaflet na małych ekranach mogą być wąskie.
- Stany ładowania, błąd i pusta lista — obsługiwane (puste stany w innych specach są wzorcem).
- Geokodowanie adresów w tle — przy dużej liczbie profili mapa może się wypełniać stopniowo; warto wskazywać stan.

## Możliwości poprawy UI/UX

### Telefon
- Mapa na szerokość ekranu z mniejszą wysokością (np. 14–16rem) lub opcja „pokaż mapę” / lista pierwsza.
- Lista profili jako karty na pełną szerokość z nazwą, adresem i odległością.
- Przejście do profilu jako wyraźny przycink/link na karcie (≥44px).

### Laptop
- Mapa i lista profili obok siebie (lub mapa na górze szeroka, lista po prawej) — ergonomiczne dla myszy.
- Pop-upy mapy z wyraźnym linkiem do profilu.

## Requirements

### Requirement: Mapa i katalog pasiek na telefonie
Mapa MUST mieścić się w szerokości ekranu telefonu, a lista profilów MUST być dostępna bez nadmiernego przewijania mapy.

#### Scenario: Katalog na telefonie
- **WHEN** użytkownik otwiera katalog pasiek na ekranie 375px
- **THEN** mapa mieści się w szerokości ekranu
- **AND** lista profilów jest dostępna po przewinięciu lub jako osobna sekcja
- **AND** poziomy pasek przewijania nie pojawia się

#### Scenario: Katalog na laptopie
- **WHEN** użytkownik otwiera katalog na ekranie 1280px
- **THEN** mapa i lista profili wykorzystują szerokość ekranu ergonomicznie

### Requirement: Przejście do profilu z katalogu wygodne w dotyku
Link lub przycisk do profilu publicznego z karty/marki MUST mieć cel dotykowy co najmniej 44px na telefonie.

#### Scenario: Kliknięcie profilu na telefonie
- **WHEN** użytkownik dotyka profilu w katalogu na ekranie 375px
- **THEN** otwiera się strona profilu publicznego pszczelarza
- **AND** cel dotykowy ma co najmniej 44px wysokości
