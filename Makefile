.PHONY: elm_test test_js e2e_test rules_test test_openspec test_all all_test build build-dev build-prod deploy deploy-dev deploy-prod check-deploy-env

PLAYWRIGHT_ARGS ?=

# Środowisko wdrożenia: dev (domyślnie, beelog-4ec14) albo prod (bee-log-prod).
# Użycie: make deploy                      -> dev
#         make deploy FIREBASE_ENV=prod    -> prod (alias: ENV=prod)
#         make deploy-dev / make deploy-prod
FIREBASE_ENV ?= dev
ifneq ($(ENV),)
FIREBASE_ENV := $(ENV)
endif

ifeq ($(FIREBASE_ENV),prod)
FIREBASE_PROJECT := bee-log-prod
else
FIREBASE_PROJECT := beelog-4ec14
endif

elm_test:
	npm run test:elm

test_js:
	node --test frontend/tests/js

e2e_test:
	npx playwright test $(PLAYWRIGHT_ARGS)

rules_test:
	firebase emulators:exec --project demo-beelog --only auth,firestore "node scripts/firestore-rules-test.mjs"

test_openspec:
	openspec validate --all --strict

test_all: elm_test e2e_test test_openspec test_js

all_test: test_all

# Fail-fast przed buildem/deployem na prod: bez kompletnego .env.prod build
# prod cicho użyłby niezdefiniowanych wartości _PROD i aplikacji na złym
# projekcie. Dla dev wystarczają fallbacki beelog-4ec14 w src/firebase.js.
check-deploy-env:
	@case "$(FIREBASE_ENV)" in \
	dev) ;; \
	prod) \
		test -f .env.prod || { echo "Blad: brak .env.prod - utworz go z konfiguracja bee-log-prod (zmienne VITE_FIREBASE_*_PROD). Patrz README: Konfiguracja srodowiska." >&2; exit 1; }; \
		grep -q '^VITE_FIREBASE_ENV=prod' .env.prod || { echo "Blad: w .env.prod musi byc VITE_FIREBASE_ENV=prod" >&2; exit 1; }; \
		grep -q '^VITE_FIREBASE_PROJECT_ID_PROD=bee-log-prod' .env.prod || { echo "Blad: VITE_FIREBASE_PROJECT_ID_PROD w .env.prod musi byc bee-log-prod" >&2; exit 1; }; \
		for v in VITE_FIREBASE_API_KEY_PROD VITE_FIREBASE_AUTH_DOMAIN_PROD VITE_FIREBASE_STORAGE_BUCKET_PROD VITE_FIREBASE_MESSAGING_SENDER_ID_PROD VITE_FIREBASE_APP_ID_PROD VITE_FIREBASE_MEASUREMENT_ID_PROD VITE_GOOGLE_CLIENT_ID_PROD; do \
			grep -q "^$$v=.\+" .env.prod || { echo "Blad: brak lub pusta zmienna $$v w .env.prod (uzupelnij ja wartoscia z konsoli Firebase projektu bee-log-prod)" >&2; exit 1; }; \
		done ;; \
	*) echo "Blad: FIREBASE_ENV musi byc dev lub prod (jest: $(FIREBASE_ENV)). Uzycie: make deploy [FIREBASE_ENV=dev|prod]" >&2; exit 1 ;; \
	esac

build: check-deploy-env
	@if [ "$(FIREBASE_ENV)" = "prod" ]; then npm run build:prod; else npm run build; fi

build-dev:
	$(MAKE) build FIREBASE_ENV=dev

build-prod:
	$(MAKE) build FIREBASE_ENV=prod

deploy: check-deploy-env all_test build
	@if [ "$(FIREBASE_ENV)" = "prod" ]; then \
		key=$$(grep '^VITE_FIREBASE_API_KEY_PROD=' .env.prod | cut -d= -f2-); \
		grep -rq "$$key" dist || { echo "Blad: dist/ nie zawiera konfiguracji bee-log-prod - przerwano deploy." >&2; exit 1; }; \
	else \
		grep -rq "beelog-4ec14" dist || { echo "Blad: dist/ nie zawiera konfiguracji beelog-4ec14 - przerwano deploy." >&2; exit 1; }; \
	fi
	npx firebase deploy --non-interactive --project $(FIREBASE_PROJECT)

deploy-dev:
	$(MAKE) deploy FIREBASE_ENV=dev

deploy-prod:
	$(MAKE) deploy FIREBASE_ENV=prod
