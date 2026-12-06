# Tasks

## 1. GitHub Actions deployment

- [x] 1.1 Add a production deploy job to `.github/workflows/ci.yml` that waits for every required CI and badge job and runs only for pushes to `main`.
- [x] 1.2 Build and deploy all resources from `firebase.json` to `beelog-4ec14` using `FIREBASE_SERVICE_ACCOUNT` or workload identity federation; avoid logging credentials.
- [x] 1.3 Remove or replace `.github/3-firebase-deploy.yml` so there is a single production deployment path.
- [x] 1.4 Document the GitHub secret `FIREBASE_SERVICE_ACCOUNT`, where it is configured, and the Firebase IAM roles needed to enable the job.

## 2. Verification

- [x] 2.1 Verify workflow dependencies and branch conditions prevent deployment on failed CI, pull requests, and non-`main` branches.
- [x] 2.2 Run `make test_openspec` and verify strict validation passes.
- [x] 2.3 Review `README.md` and update its deployment section when the workflow is implemented.
