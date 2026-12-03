# Component & Button Standards Inventory

Working document for `unify-component-and-button-standards` (Task 1.1).

## 1. Semantic Button Roles

| Role | CSS Class(es) | Light Theme | Dark Theme | Usage |
| --- | --- | --- | --- | --- |
| Primary | `ui-btn ui-btn-primary` (aliases: `save-action`, `settings-primary-action`, `settings-preference-action`) | Dark green (`#15803d` / `#166534`), white text, `#14532d` border | Green (`#15803d` / `#16a34a`), high-contrast text, `#4ade80` border | Create, Save, Submit, Add, Primary navigation in Settings/Apiaries/Commercial Hives |
| Secondary | `ui-btn ui-btn-secondary` (aliases: `secondary-action`, `settings-secondary-action`, `settings-section-toggle`) | Light green (`#ecfccb`), `#14532d` text, `#84cc16` border | Deep olive (`#365314`), `#f7fee7` text, `#65a30d` border | Secondary actions, Cancel in forms/modals, Back in mating/queen-rearing views, Section toggles, Privacy policy / Necessary-only consent |
| Neutral | `ui-btn ui-btn-neutral` | Slate (`#f1f5f9`), `#1e293b` text, `#cbd5e1` border | Slate (`#334155`), `#f1f5f9` text, `#475569` border | Drag handles, +/- frame steppers, dismiss `✕` icon buttons, menu items |
| Destructive | `ui-btn ui-btn-destructive` (aliases: `destructive-action`, `settings-icon-destructive-action`) | Red (`#dc2626` solid / `#fef2f2` icon), high-contrast text | Red (`#b91c1c` solid / `#450a0a` icon), high-contrast text | Delete apiary/hive/ulik/note/korpus/batch/resource/account, Empty hive `(P)`, Queen lost `(B)`, Account-deletion cancel |

## 2. Domain-Specific Button Exceptions

| Domain | CSS Class(es) | Visual Treatment | Usage |
| --- | --- | --- | --- |
| Mating hive state `(B)` | `ui-btn mating-state-b` | `#e74c3c`, white text | Timeline-aligned Bezmatek state |
| Mating hive state `(M)` | `ui-btn mating-state-m` | `#f7dc6f`, `#422006` text | Timeline-aligned Matecznik / Move / Graft / Mark actions |
| Mating hive state `(N)` | `ui-btn mating-state-n` | `#d4ac0d`, `#422006` text | Timeline-aligned Unmated queen state |
| Mating hive state `(UNC)` | `ui-btn mating-state-unc` | `#27ae60`, white text | Timeline-aligned Mated queen state |
| NFC action | `ui-btn ui-btn-nfc` | Blue (`#1d4ed8` light / `#2563eb` dark), white text | Copy / assign NFC link in `HiveDetail`, `UlikDetail` |
| Voice dictation | `ui-btn ui-btn-voice` | Warm brown (`#92400e` light / `#b45309` dark), white text | Voice note dictation (`🎤 Dyktuj`) in `HiveDetail` |

## 3. Shared Component Primitives

| Component | CSS Class(es) | Purpose |
| --- | --- | --- |
| Card / Panel | `ui-card`, `ui-card-interactive`, `ui-card-dragging`, `ui-subcard` | Consistent padding, border, radius, shadow, light/dark surface, drag highlight |
| Section Header | `ui-section-header`, `ui-page-header` | Consistent heading alignment, wrapping on narrow viewports, bottom border/spacing |
| Form Field / Control | `ui-field`, `ui-label`, `ui-input`, `ui-select`, `ui-textarea` | Consistent sizing (`min-h-11`), padding, border, light/dark colors, green/lime focus ring |
| Action Group | `ui-action-group`, `ui-form-actions`, `ui-item-actions` | Responsive wrapping (`flex-wrap: wrap`), consistent gaps, clear separation of primary vs cancel/destructive |
| Modal / Dialog | `ui-modal-backdrop`, `ui-modal-panel` | Responsive width (`min(450px, 92vw)`), consistent padding, light/dark surface, scrollable body |
| Banner / Alert | `ui-banner-error`, `ui-banner-success`, `ui-badge` | High-contrast feedback banners and status badges in light & dark mode |

## 4. View-by-View Mapping

- `Main.elm`: Header menu toggle (`ui-btn-neutral`), menu items (`ui-btn-menu-item`), notification banners (`ui-banner-error`, `ui-banner-success`), login card (`ui-card`), privacy modal (`ui-modal-*`, `ui-btn-secondary`), consent banner (`ui-action-group`, `ui-btn-secondary`, `ui-btn-primary`), all CRUD modals (`ui-modal-*`, `ui-input`, `ui-select`, `ui-form-actions`, `ui-btn-secondary` for Cancel, `ui-btn-primary` for Save, `ui-btn-destructive` for Delete confirmation).
- `Settings.elm`: Page card (`ui-card`), header (`ui-page-header`, `settings-primary-action` for Back), section toggles (`settings-secondary-action settings-section-toggle`), list add inputs + buttons (`ui-input`, `settings-primary-action`), list items (`ui-subcard`, `settings-icon-destructive-action`), theme toggle (`settings-preference-action`), account deletion (`destructive-action` for trigger, confirm, and cancel per `settings-buttons-color-guidelines`), privacy policy link (`ui-btn-secondary`).
- `ApiaryList.elm`: Page header (`ui-page-header`, `ui-btn-primary` for Add Apiary), apiary cards (`ui-card ui-card-interactive`, `ui-card-dragging` when dragged), item actions (`ui-item-actions`, `ui-btn-primary` for Rename/Edit, `ui-btn-destructive` for Delete).
- `PasieczyskoTowarowe.elm`: Page header (`ui-page-header`, `ui-btn-primary` for Back & Add Hive), hive cards (`ui-card ui-card-interactive`, `ui-card-dragging` when dragged), item actions (`ui-item-actions`, `ui-btn-destructive` for Delete).
- `HiveDetail.elm`: Page card (`ui-card`), header (`ui-page-header`, `ui-btn-primary` for Back), form inputs (`ui-input`, `ui-select`, `ui-textarea`), NFC copy (`ui-btn-nfc`), voice dictation (`ui-btn-voice`), save note (`save-action`), snapshot (`ui-btn-secondary`), super +/- (`ui-btn-primary` / `ui-btn-destructive`), frame steppers (`ui-btn-neutral`), korpus editor (`ui-subcard`, `ui-btn-neutral` drag handle, `korpus-action`, `ui-btn-destructive`), note items (`ui-subcard`, `ui-item-actions`, `ui-form-actions`).
- `Trutowisko.elm`: Page header (`ui-page-header`, `ui-btn-secondary` for Back, `ui-btn-primary` for Add Mating Hive), filters (`ui-select`), mating hive cards (`ui-card ui-card-interactive`, `ui-card-dragging`), item actions (`ui-item-actions`, `mating-state-m` for Move/Rename, `ui-btn-destructive` for Delete).
- `UlikDetail.elm`: Page card (`ui-card`), header (`ui-page-header`, `ui-btn-secondary` for Back, `mating-state-m` for Move), form inputs (`ui-input`, `ui-select`), NFC copy (`ui-btn-nfc`), state transitions (`mating-state-*`, `ui-btn-destructive` without `delete-account` testid hack).
- `QueenRearing.elm` & `QueenRearingResources.elm`: Page headers, cards, form inputs, `save-action`, `ui-btn-secondary` for Cancel/Back, `ui-btn-destructive` for Delete.
