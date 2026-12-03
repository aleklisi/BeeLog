# Spec Delta: Ramka hodowlana z NFC i inteligentnym routingiem

## ADDED Requirements

### Requirement: Zarządzanie zasobami ramki hodowlanej z kodem NFC
Users SHALL be able to create, edit, and view breeding frames (`ramki hodowlane`). Each breeding frame SHALL record a frame number (`numer`), the number of larvae to graft (`liczba larw do przełożenia`), and an NFC tag ID / link (`kod NFC`). A breeding frame assigned to an active rearing batch SHALL NOT be deleted.

#### Scenario: View and manage breeding frames
- **WHEN** a user opens breeding frame resources
- **THEN** the user can view breeding frames with their frame number, larvae count, and NFC link, and add or edit frames.

#### Scenario: Prevent deleting an assigned breeding frame
- **GIVEN** a breeding frame is assigned to an active rearing batch
- **WHEN** a user attempts to delete that frame
- **THEN** the deletion is rejected and the active batch remains unchanged.

### Requirement: Seria hodowlana wymaga przypisania ramki hodowlanej
A rearing batch SHALL require selecting a specific breeding frame (`ramka hodowlana`) with its NFC tag upon creation and update.

#### Scenario: Create a batch with a breeding frame
- **WHEN** a user creates or starts a rearing batch
- **THEN** they must select a breeding frame, linking the batch to that frame's NFC tag and larvae count.

### Requirement: Inteligentny routing NFC dla ramki hodowlanej
Scanning a breeding frame's NFC code SHALL navigate according to the frame's current batch participation: first to any active series, then to the nearest scheduled series, and finally to the series list if no active or scheduled series exists.

#### Scenario: Navigate to an active series via NFC
- **GIVEN** a breeding frame is currently participating in an active rearing batch (starter, finisher, or incubator)
- **WHEN** the user scans the frame's NFC tag or opens its NFC link
- **THEN** the application navigates directly to that active series detail view.

#### Scenario: Navigate to the nearest scheduled series via NFC
- **GIVEN** a breeding frame is not participating in any active batch, but has one or more scheduled batches (`ZAPLANOWANA`)
- **WHEN** the user scans the frame's NFC tag or opens its NFC link
- **THEN** the application navigates to the scheduled batch with the earliest graft date.

#### Scenario: Navigate to the series list when no active or scheduled batch exists
- **GIVEN** a breeding frame is not participating in any active or scheduled batch
- **WHEN** the user scans the frame's NFC tag or opens its NFC link
- **THEN** the application navigates to the general queen-rearing series list.
