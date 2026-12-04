# Notatki i pytania — kolory przycisków w widokach towarowych

## Potwierdzone decyzje
- Nie wprowadzamy nowej palety ani nowych ról; używamy istniejących `Ui.Components.ButtonRole`.
- Ciemnozielony: tworzenie, zmiana nazwy, zapis, powrót/nawigacja.
- Czerwony: usuwanie ula, pasieczyska i korpusu.
- Anulowanie: rola drugorzędna/neutralna, **nie czerwona**. To koryguje wcześniejszą propozycję.
- Niebieski: NFC; brązowy: dyktowanie notatek.
- Zmiana kolejności: neutralna powierzchnia, widoczny uchwyt `⠿`, kursor `grab/grabbing`, pierścień fokusu; nie tylko kolor.
- Stany nieaktywne/ładowania: obniżona intensywność, czytelny tekst, `disabled`/`aria-disabled`, brak ponownego kliknięcia.
- Zakres: lista pasieczysk, lista uli, szczegóły ula, szczegóły ulika oraz modale z nimi powiązane.
- Duża część wymagań jest już opisana w specyfikacjach głównych; ta zmiana weryfikuje luki i porządkuje implementację, a nie tworzy nowego systemu kolorów.

## Otwarte pytania
- Czy w widoku ulika weselnego mają obowiązywać dokładnie te same role co w ulu towarowym, czy ulik potrzebuje wyjątku dla akcji specyficznych (np. przeniesienie między pasieczyskami)? Przyjęto spójność ról, a akcje specyficzne korzystają z `Primary`/`Secondary`.
- Czy uchwyt przeciągania ma być dostępny z klawiatury jako osobny element, czy wystarczy widoczny focus i alternatywne przyciski kolejności? W obecnym widoku dostępne są strzałki kolejności; przy przeciąganiu warto zachować oba mechanizmy.
- Czy stan ładowania ma zmieniać etykietę przycisku, czy tylko pokazywać spinner? Przyjęto zmianę etykiety (np. „Zapisywanie…”), aby stan był czytelny także bez animacji.

## Notatki implementacyjne
- Najpierw sprawdzić, które przyciski w `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/HiveDetail.elm` i `Views/UlikDetail.elm` nie korzystają z `Ui.actionButton`/`Ui.compactButton` i zastąpić lokalne klasy rolami.
- `Ui.Components` ma już role `Primary`, `Save`, `Secondary`, `Neutral`, `Destructive`, `Nfc`, `Voice`; nie dodawać nowych wariantów, chyba że istniejąca rola naprawdę nie pasuje.
- Anulowanie w modalach często korzysta z `Secondary` lub `Neutral`; upewnić się, że żaden modal nie używa `Destructive` dla anulowania.
- Uchwyt przeciągania w `HiveDetail` używa `Ui.compactButton Ui.Neutral` i atrybutu `data-korpus-drag-handle`; zachować ten wzorzec i dodać `focus-visible:ring`.
- Dla przycisków nieaktywnych sprawdzić, czy globalny styl `button:not(...)` w `styles.css` nie nadpisuje ról; w razie potrzeby dodać wyjątek dla `ui-btn-*` zamiast stylów inline.
- Testy mogą sprawdzać klasy `ui-btn-primary`, `ui-btn-destructive`, `ui-btn-secondary`, `ui-btn-nfc`, `ui-btn-voice` oraz brak `ui-btn-destructive` na anulowaniu.
- Nie zmieniać kolejności ani układu akcji poza poprawą czytelności; zmiana ma charakter wizualno-semantyczny.
