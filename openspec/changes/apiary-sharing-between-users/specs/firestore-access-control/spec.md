# Spec Delta

## Purpose

Extends the existing Firestore access-control boundary from owner-only to owner-and-collaborator access. Apiary membership lives on the apiary document (`memberEmails`, `memberRoles`), so rules still resolve a single apiary document per request. The delta also removes the prohibition on collaborator membership and the owner-only discovery rule.

## MODIFIED Requirements

### Requirement: Apiary data is restricted to its owner

Firestore access to an apiary and data associated with it SHALL be limited to its authenticated owner (`adminId == request.auth.uid`) and to collaborators listed in the apiary document. A collaborator SHALL be matched by the normalized `request.auth.token.email` in `memberEmails` and SHALL receive the permissions of their role in `memberRoles`: `editor` may read and write apiary content, hives, uliki, and hive subcollections; `viewer` may only read. The owner SHALL retain full access, including deleting the apiary and managing collaborators. The `adminId` field SHALL NOT change.

#### Scenario: Owner accesses an apiary

- **WHEN** the authenticated owner reads or changes their apiary or its associated hive data
- **THEN** Firestore permits the operation

#### Scenario: Editor accesses a shared apiary

- **WHEN** an authenticated editor, matched by `request.auth.token.email` in `memberEmails`, reads or changes the apiary, its hives, uliki, or hive subcollections
- **THEN** Firestore permits the operation

#### Scenario: Viewer reads a shared apiary

- **WHEN** an authenticated viewer reads the apiary, its hives, uliki, or hive subcollections
- **THEN** Firestore permits the read and denies every write

#### Scenario: Unrelated authenticated user accesses an apiary

- **WHEN** an authenticated user who is neither the owner nor listed in `memberEmails` reads or changes an apiary or its associated hive data
- **THEN** Firestore denies the operation

#### Scenario: Unauthenticated user accesses protected data

- **WHEN** a request without an authenticated Firebase user reads or changes apiary or hive data
- **THEN** Firestore denies the operation

#### Scenario: Token without an email address

- **WHEN** an authenticated non-owner's token has no email address
- **THEN** Firestore denies collaborator access without a null-comparison error

### Requirement: Users can load only owned apiaries

The application SHALL load apiaries owned by the authenticated user and apiaries whose `memberEmails` contain the user's normalized email. Shared apiaries SHALL be discovered with a query on the `memberEmails` array of the `pasieczyska` collection, without `orderBy` and without a new index, and SHALL be merged with owned apiaries without duplicates.

#### Scenario: User loads their apiaries

- **WHEN** an authenticated user loads their apiary list
- **THEN** the application returns only apiaries whose `adminId` matches that user's UID or whose `memberEmails` contain that user's normalized email
- **AND** apiaries belonging to other users are not readable through either query

#### Scenario: Shared apiary discovery

- **WHEN** an authenticated user has a normalized email listed in another user's apiary
- **THEN** the application discovers that apiary with an `array-contains` query on `memberEmails`
- **AND** does not read all apiary documents

### Requirement: Hive subcollections inherit apiary authorization

Notes and any other data nested under a hive SHALL enforce the same apiary access boundary as the parent hive: checks SHALL resolve the parent hive's `apiaryId`, then permit the owner and editors to write and the owner, editors, and viewers to read.

#### Scenario: Owner accesses hive notes

- **WHEN** the apiary owner reads or changes notes under a hive belonging to that apiary
- **THEN** Firestore permits the operation

#### Scenario: Editor accesses hive notes

- **WHEN** an editor reads or changes notes under a hive belonging to a shared apiary
- **THEN** Firestore permits read and write

#### Scenario: Viewer accesses hive notes

- **WHEN** a viewer reads notes under a hive belonging to a shared apiary
- **THEN** Firestore permits the read and denies the write

#### Scenario: Unauthorized user accesses hive notes

- **WHEN** a user who is neither the owner nor listed in `memberEmails` reads or changes a hive subcollection
- **THEN** Firestore denies the operation

### Requirement: Access rules are verified by automated tests

The Firestore authorization requirements SHALL be covered by automated rules tests that exercise owner, editor, viewer, and outsider requests, collaborator membership writes, self-leave, and the immutable owner fields.

#### Scenario: Rules test suite checks authorization boundaries

- **WHEN** the Firestore rules test suite runs against the configured emulator
- **THEN** it verifies owner, editor, viewer, and outsider access for apiaries, hives, uliki, and nested hive data
- **AND** it verifies that membership writes are owner-only, self-leave removes only the caller's entry, the 10-member limit holds, and `adminId` cannot be changed

## REMOVED Requirements

### Requirement: Collaborator membership is unsupported

Collaborator membership is now supported through `memberEmails` and `memberRoles` on the apiary document. The old prohibition and the denial of the `collaborators` subcollection are replaced by the role-based requirements above.
