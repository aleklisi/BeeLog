# Spec Delta: Zdjęcia w notatkach ula (`#TO_REVIEW`)

## Purpose

Umożliwić dołączanie maksymalnie dwóch skompresowanych zdjęć (np. czerwiu, mateczników, objawów chorób) do notatki ula, z zachowaniem bezpieczeństwa w `storage.rules`, lekkiego ładowania i czyszczenia plików przy usuwaniu notatek lub konta.

## ADDED Requirements

### Requirement: Attach up to 2 compressed photos per hive note
The system SHALL allow users with edit rights (`owner` or `editor`) to attach up to 2 images (`image/jpeg`, `image/png`, `image/webp`) to a hive note, compressing each image client-side (max 1280 px longest side, target under 1 MB) before uploading to Cloud Storage and storing metadata in the note's optional `attachments` field.

#### Scenario: User attaches a valid photo to a hive note
- **WHEN** an `owner` or `editor` selects a JPEG/PNG/WebP image on a hive note and saves
- **THEN** the client compresses the image, uploads it to Storage, and stores its metadata in `attachments`
- **AND** the note displays a lazy-loaded thumbnail with explicit `width`/`height` that opens a lightbox on click

#### Scenario: Exceeding 2 photos or invalid file type is rejected
- **WHEN** a user tries to attach a 3rd photo or a non-image file (e.g. PDF)
- **THEN** the system rejects the file with a clear validation message in PL/EN and does not upload it

#### Scenario: Existing notes without attachments remain readable
- **WHEN** the app loads a legacy hive note with no `attachments` field
- **THEN** the note decodes and renders normally with zero errors

### Requirement: Storage access control and file limits
Cloud Storage security rules SHALL restrict photo read access to authenticated apiary members (`owner`, `editor`, `viewer`), restrict write/delete access to `owner` and `editor`, accept only `image/(jpeg|png|webp)`, and enforce a hard file size limit under 1 MB.

#### Scenario: Viewer or unauthorized user attempts upload
- **WHEN** a `viewer` or non-member attempts to upload or delete a note photo in Storage
- **THEN** Storage rules deny the operation

#### Scenario: Oversized or non-image upload is rejected server-side
- **WHEN** a client bypasses UI validation and attempts to upload a file >= 1 MB or non-image MIME type
- **THEN** Storage rules deny the upload

### Requirement: Cleanup on photo, note, and account deletion
Deleting a photo or a note SHALL remove the corresponding object(s) from Cloud Storage, and deleting a user account SHALL delete stored photos belonging to apiaries owned by that user.

#### Scenario: User deletes a note with photos
- **WHEN** a user deletes a hive note that has attached photos
- **THEN** the associated Storage objects are removed (ignoring `object-not-found` errors)

### Requirement: Graceful offline behavior for photo uploads
When offline, uploading new photos SHALL fail gracefully with a clear message without blocking the user from saving the text content of the note.

#### Scenario: Offline user attempts to attach a photo
- **WHEN** the browser is offline while submitting a note with a newly selected photo
- **THEN** the UI informs the user that photo uploads require an internet connection and allows saving the text note without the photo
