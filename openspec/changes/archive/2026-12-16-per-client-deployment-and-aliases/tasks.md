# Tasks

## 1. Environment and build configuration

- [ ] 1.1 Add committed placeholder `.env.example` and `.env.client-example.example`, allow only those examples through `.gitignore`, and document all supported `VITE_*` keys; verify no real client values or privileged secrets appear in tracked files.
- [ ] 1.2 Add fail-fast validation for client modes while preserving the existing shared-project fallback; verify missing client configuration fails and default configuration remains compatible.
- [ ] 1.3 Add branding overrides for the app header, document title, and PWA identity only; verify `client-example` build displays its configured identity without changing feature terminology.
- [ ] 1.4 Add `MODE` support to `make build` and test development, production, and fictional client builds; verify with the corresponding Make targets/build commands.

## 2. Firebase target selection and deployment

- [ ] 2.1 Add explicit `TARGET` support for `make deploy`, keep test/build as the default prerequisites, and support the documented `SKIP_TESTS=1` emergency override; verify the selected project is shown and the default still runs tests.
- [ ] 2.2 Add `dev`/`prod` Firebase aliases only when real projects are provisioned; document placeholders otherwise and verify no fictional or real client project IDs are committed.
- [ ] 2.3 Preserve Firebase Hosting rewrites and configure custom domains/preview channels per client; verify direct SPA routes and preview deployment configuration.
- [ ] 2.4 Document per-client project isolation, configuration, build/deploy, domain, smoke-check, cost/limit, backup/restore, and troubleshooting steps; verify every command matches Make/Firebase configuration.

## 3. Safety and verification

- [ ] 3.1 Document that backup bucket and retention are operator-defined, with no universal policy imposed by this change; verify the guide avoids asserting an unapproved retention value.
- [ ] 3.2 Verify rules, indexes, Auth, and allowlists remain project-specific and that no cross-project data sharing is introduced; inspect deployment configuration and run the relevant repository checks.
- [ ] 3.3 Run `make test_openspec`, `make elm_test`, and `make e2e_test`; build `MODE=development`, `MODE=production`, and the fictional client example and verify each expected configuration path.
