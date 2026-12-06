# Spec Delta

## MODIFIED Requirements

### Requirement: Progress and complete a rearing batch
Users SHALL progress batches through `ZAPLANOWANA`, `W_STARTERZE`, `W_FINISHERZE`, `W_CIEPLARCE`, and `ZAKONCZONA` in order, with a direct completion path from finisher to completed. Additionally, a series in `W_STARTERZE` SHALL transition directly to `ZAKONCZONA` via a combine (komasowanie) operation with another same-day series in `W_STARTERZE` or `W_FINISHERZE`. Counts SHALL be whole numbers within the batch's recorded counts.

#### Scenario: Reject invalid count values
- **GIVEN** a batch has 24 grafted larvae
- **WHEN** the user enters a negative count, a fractional count, or more accepted cells than grafted larvae
- **THEN** the transition is rejected and the batch and colony states remain unchanged

#### Scenario: End a batch with no accepted cells
- **GIVEN** a batch is in `W_STARTERZE`
- **WHEN** the user records zero accepted cells and ends the batch
- **THEN** the batch enters `ZAKONCZONA`, the starter is released and its counter increases by one, and no finisher is assigned

#### Scenario: Move a batch into an incubator
- **GIVEN** a batch is in `W_FINISHERZE` and has accepted cells
- **WHEN** the user enters an incubator bar number and moves the batch to the incubator
- **THEN** the batch enters `W_CIEPLARCE` and the finisher is released with its counter increased by one

#### Scenario: Complete a batch after emergence
- **GIVEN** a batch is in `W_CIEPLARCE`
- **WHEN** the user records an emerged queen count from zero through the accepted cell count
- **THEN** the batch enters `ZAKONCZONA` and retains the emergence count and incubator bar number

#### Scenario: Complete a batch directly from a finisher
- **GIVEN** a batch is in `W_FINISHERZE`
- **WHEN** the user records an emerged queen count and completes the batch without an incubator
- **THEN** the batch enters `ZAKONCZONA`, the finisher is released with its counter increased by one, and the incubator bar number remains empty

#### Scenario: Source series completes via combine from starter
- **WHEN** user performs combine on a series in `W_STARTERZE` with a same-day target series in `W_STARTERZE` or `W_FINISHERZE`
- **THEN** source series status changes to `ZAKONCZONA` and its resources are released

#### Scenario: Source series completes via combine from finisher
- **WHEN** user performs combine on a series in `W_FINISHERZE` with a same-day target series in `W_STARTERZE` or `W_FINISHERZE`
- **THEN** source series status changes to `ZAKONCZONA` and its resources are released

### Requirement: Inspect and edit batch details
Selecting a batch SHALL open a detail view showing its breeder, starter, finisher, incubator bar when present, counts, status, schedule dates, and notes. The view SHALL offer only actions valid for the current status, allow editing saved details subject to the same validation rules, and allow deletion with the required release of active resources.

#### Scenario: Review batch details
- **WHEN** a user opens a batch
- **THEN** all resource assignments, counts, dates, and valid next actions are visible

#### Scenario: Notes field visible and editable in detail view
- **WHEN** user opens detail view of any series
- **THEN** notes field is displayed and editable

### Requirement: Reserve and release colonies exclusively
Starter lub finisher przypisany do serii SHALL być niedostępny w jej okresie użycia wyliczanym z kalendarza serii. Aplikacja SHALL odrzucać nakładające się okresy dla tego samego startera lub finishera, z wyjątkiem rozpoczęcia nowego okresu w dniu zakończenia poprzedniego. Walidacja i zapis serii SHALL być atomowe także przy równoczesnych operacjach. Zasób SHALL być zwalniany po zakończeniu etapu, a licznik serii SHALL wzrastać wyłącznie po normalnym zakończeniu etapu. When a series transitions to `ZAKONCZONA` via combine, its assigned starter and finisher SHALL be released immediately and the starter's `completedSeries` counter SHALL increment.

#### Scenario: Reject overlapping use of a starter
- **GIVEN** starter `S-1` jest używany przez serię w określonym przedziale
- **WHEN** użytkownik proponuje inną serię dla `S-1` z nakładającym się okresem
- **THEN** aplikacja odrzuca przypisanie i nie zapisuje konfliktującej serii

#### Scenario: Reject a colony already reserved by another batch
- **GIVEN** another active batch has reserved starter `S-1`
- **WHEN** a user attempts to start a batch using `S-1`
- **THEN** the action is rejected and no batch or colony state is partially updated

#### Scenario: Allow reuse starting on the previous end date
- **GIVEN** seria używająca startera `S-1` kończy korzystanie z niego w określonym dniu
- **WHEN** nowy proponowany okres użycia `S-1` zaczyna się dokładnie w tym dniu
- **THEN** przypisanie jest dozwolone

#### Scenario: Apply calendar conflict rule to finishers
- **GIVEN** finisher `F-1` jest używany przez serię w określonym przedziale
- **WHEN** użytkownik proponuje inną serię dla `F-1` z nakładającym się okresem, który nie zaczyna się w dniu zakończenia poprzedniej serii
- **THEN** aplikacja odrzuca przypisanie i nie zapisuje konfliktującej serii

#### Scenario: Update availability after changing a batch
- **GIVEN** seria rezerwuje starter lub finisher w swoim kalendarzu
- **WHEN** użytkownik zmienia daty serii, przypisany zasób albo usuwa serię
- **THEN** kalendarz odzwierciedla nowe terminy i dostępność zasobu

#### Scenario: Move an accepted batch to a finisher
- **GIVEN** a batch is in `W_STARTERZE` and has at least one accepted cell
- **WHEN** the user selects a free finisher
- **THEN** the batch enters `W_FINISHERZE`, the starter is released and its series counter increases by one, and the finisher is reserved

#### Scenario: Release resources when deleting an active batch
- **GIVEN** a batch in `W_STARTERZE` or `W_FINISHERZE` is deleted
- **WHEN** the deletion completes
- **THEN** its assigned colony is released and its completed-series counter remains unchanged

#### Scenario: Reject concurrent conflicting reservations
- **GIVEN** dwie operacje próbują przypisać ten sam starter lub finisher do nakładających się okresów
- **WHEN** operacje zapisują serie równocześnie
- **THEN** najwyżej jedna operacja zostaje zapisana, a druga otrzymuje informację o braku dostępności

#### Scenario: Starter released and counter incremented on combine completion
- **WHEN** source series in `W_STARTERZE` or `W_FINISHERZE` completes via combine
- **THEN** its starter colony becomes available and `completedSeries` increments by 1

#### Scenario: Finisher released on combine completion
- **WHEN** source series in `W_FINISHERZE` completes via combine
- **THEN** its finisher colony becomes available immediately