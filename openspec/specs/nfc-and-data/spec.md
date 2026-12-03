# NFC and Data Schema

## Purpose
Manages NFC tag integration for direct hive access and defines the Firestore database schema structure.

## Requirements

### Requirement: NFC Tag Linking
Users SHALL be able to directly access specific hives via NFC scan.

#### Scenario: NFC Link Management
- **WHEN** viewing a hive or ulik
- **THEN** an NFC link field and a "copy NFC link" button MUST allow quick sharing and scanning to open the specific hive card directly.

### Requirement: Database Schema
The database SHALL follow a structured multi-root Firestore collection layout.

#### Scenario: Firestore Collections
- **WHEN** storing data in Firebase
- **THEN** collections MUST follow the schema: `/users/{userId}`, `/pasieczyska/{pasieczyskoId}`, and `/hives/{hiveId}`.

### Requirement: NFC actions use blue styling
Actions for copying, assigning, or reading an NFC link or tag from a hive MUST use a high-contrast blue treatment in light and dark themes.

#### Scenario: Use an NFC action from a hive view
- **WHEN** a user views or activates an NFC action for a commercial hive in either theme
- **THEN** the action appears blue with readable text and visible hover and keyboard-focus states
