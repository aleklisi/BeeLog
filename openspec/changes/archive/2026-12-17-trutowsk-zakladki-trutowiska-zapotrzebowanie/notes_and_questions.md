# Notatki i pytania — Zakładki Trutowiska / Zapotrzebowanie w widoku trutowsk

## Fakty ustalone z kodu (AI-resolvable)
1. **Sekcja zapotrzebowania była zwijaną sekcją `collapsibleSection`:** `frontend/src/Views/Trutowisko.elm` (wcześniej `Ui.collapsibleSection ... "trutowsk-section-zapotrzebowanie" ... ToggleZapotrzebowanieSection`), wywoływana w `frontend/src/Views/ApiaryList.elm` jako `zapotrzebowanieSection t model`. Teraz `zapotrzebowanieSection` renderuje formularz bez otoczki, a `trutowskoTabs` dodaje pasek zakładek.
2. **Stan zwijania był w modelu:** pole `zapotrzebowanieExpanded : Bool` i wiadomość `ToggleZapotrzebowanieSection` zostały usunięte; zastąpienie ich polem `trutowskActiveTab : String` i wiadomością `SetTrutowskActiveTab String`.
3. **`zapotrzebowanieSection` zawiera cały formularz i wyniki:** `frontend/src/Views/Trutowisko.elm:364-571` (liczba matek, tryb, grupa, PUNC, przycisk Wyszukaj, wyniki z nawigacją do `UlikDetailView`).
4. **`ulikListView` to lista kart ulików z filtrem i paginacją:** `frontend/src/Views/Trutowisko.elm:102-191`.
5. **E2E testy zapotrzebowania:** `e2e/views/mating/mating-demand.spec.js` z testid-ami `trutowsk-tab-trutowiska`, `trutowsk-tab-zapotrzebowanie`, `zapotrzebowanie-count`, `zapotrzebowanie-mode`, `zapotrzebowanie-search`, `zapotrzebowanie-group`, `zapotrzebowanie-punc`, `zapotrzebowanie-results`, `zapotrzebowanie-result-item`.
6. **Formularz zapotrzebowania i zakładki są na liście pasieczysk, nie w liście ulików:** `ApiaryList.apiariesView` (`frontend/src/Views/ApiaryList.elm`) renderuje `zapotrzebowanieSection`, a `Main.elm` (`UlikListPage`) renderuje `ulikListView` dla pojedynczego trutowiska. Zgodnie z główną specyfikacją zakładki i formularz zapotrzebowania należy umieścić na liście pasieczysk; `ulikListView` pozostaje widokiem szczegółów pojedynczego trutowiska bez zakładek i bez formularza.

## Decyzje (potwierdzone)
1. **Zakładki zastępują zwijaną sekcję:** `collapsibleSection` „Zapotrzebowanie” zostaje usunięta; zawartość trafia do zakładki „Zapotrzebowanie” zawsze widocznej po aktywacji.
2. **Domyślna zakładka „Trutowiska”:** po wejściu na widok aktywna jest lista pasieczysk.
3. **Brak zmian modelu danych/Firestore:** tylko warstwa widoku Elm + jedno pole lokalne w modelu dla aktywnej zakładki.
4. **`zapotrzebowanieExpanded` / `ToggleZapotrzebowanieSection`:** usunięte wraz z zerem zwijaniem sekcji; zakładka zawsze widoczna po aktywacji.
5. **Lokalizacja zakładek:** zakładki i formularz zapotrzebowania są w `Views/ApiaryList.elm` (lista pasieczysk), a nie w `ulikListView` (lista ulików pojedynczego trutowiska); `ulikListView` nie renderuje zakładek ani formularza zapotrzebowania. To korygowanie błędnego opisu lokalizacji w `proposal.md`/delcie spec.
6. **Trwałość aktywnej zakładki:** aktywna zakładka jest poliem modelu `trutowskActiveTab` i pozostaje aktywna między nawigacjami w aplikacji (w tym po powrocie z szczegółu ula); przy ponownej inicjalizacji modelu (reload / nowa sesja) domyślnie aktywna jest „Trutowiska”. Wyniki i ustawienia formularza pozostają w modelu przy przełączaniu zakładek.

## Otwarte pytania
- **Czy stan aktywnej zakładki ma trwać po opuszczeniu i powrocie do widoku trutowsk?** — **ROZWIĄZONE:** tak, stan pozostaje w modelu przy nawigacji w aplikacji; reset do „Trutowiska” następuje przy ponownej inicjalizacji modelu. *Właściciel:* użytkownik (domyślne zachowanie przyjęte jako nieblokujące). *Wpływ:* pole `trutowskActiveTab` w modelu i inicjalizacja w `Main.elm`. *Blokuje `#TO_REVIEW`:* Nie.

## Checklist obszarów Grill me (ocena końcowa)
- **Zachowanie produktu i UX:** zakładki dają natychmiastowy dostęp do obu widoków bez rozwijania sekcji; domyślnie „Trutowiska”.
- **Model danych oraz Cloud Firestore:** bez zmian (jedno pole lokalne w modelu Elm).
- **Uprawnienia i bezpieczeństwo:** bez zmian.
- **Przypadki brzegowe i stany błędów:** walidacja zapotrzebowania i nawigacja z wyniku bez zmian; przełączanie zakładki nie resetuje wyników (wynik zachowuje się przy powrocie do zakładki).
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** zakładki wspierają darkMode; brak wpływu na offline.
- **Wydajność oraz koszt odczytów i zapisów:** bez zmian (brak nowych odczytów/zapisów).
- **Testy i kryteria akceptacji:** testy Elm widoku, E2E przełączania zakładek i nawigacji z wyniku.
