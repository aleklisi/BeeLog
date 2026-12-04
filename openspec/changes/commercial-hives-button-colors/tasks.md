# Tasks

## 1. Audit and map button roles

- [ ] 1.1 Inspect the four listed views and related dialogs; record each action's intended existing role and verify the mapping against the spec and `Ui.Components`.
- [ ] 1.2 Check shared button and global styles in light and dark themes; verify the audit identifies any selector that overrides `ui-btn-*` roles.

## 2. Apply consistent roles and states

- [ ] 2.1 Update create, rename, save, navigation, deletion, cancel, NFC, and voice actions to use the mapped shared roles; verify each view and dialog uses the expected role class.
- [ ] 2.2 Update reorder handles and any shared styles so handles are neutral, visible, focusable, and retain keyboard alternatives; verify drag and keyboard reordering in the affected views.
- [ ] 2.3 Make disabled and loading states readable and prevent repeat activation; verify labels, `disabled`/`aria-disabled`, and focus behavior in both themes.

## 3. Cover and verify the behavior

- [ ] 3.1 Add or update unit/component checks for role mapping, neutral cancellation, loading state, and focus styling; verify with `make elm_test`.
- [ ] 3.2 Add or update focused E2E checks for cancel-without-delete, reorder affordance, and disabled/loading states in the affected views; verify with `make e2e_test`.
- [ ] 3.3 Review the final affected-view diff against the spec and confirm no new role or palette was introduced.
