# path-sync copy -n python-template

# === OK_EDIT: path-sync header ===
# Custom variables and setup
REPO_URL := "https://github.com/EspenAlbert/tfdo"


# === DO_NOT_EDIT: path-sync standard ===
# E2E=1 adds the e2e-marked tests, which addopts deselects by default.
pytest_e2e := if env("E2E", "") == "1" { "-m 'not manual'" } else { "" }

pre-push: lint fmt-check test vulture
  @echo "All checks passed"

pre-commit: fmt fix lint
  @echo "Pre-commit checks passed"

lint:
  uv run ruff check .

fmt:
  uv run ruff format .

fmt-check:
  uv run ruff format --check .

fix:
  uv run ruff check --fix .

test:
  uv run pytest {{pytest_e2e}}

build:
  uv build
# === OK_EDIT: path-sync standard ===

# === DO_NOT_EDIT: path-sync vulture ===
vulture:
  uv run vulture .
# === OK_EDIT: path-sync vulture ===

# === DO_NOT_EDIT: path-sync path-sync ===
path-sync-validate:
  uv run path-sync validate-no-changes
# === OK_EDIT: path-sync path-sync ===

# === DO_NOT_EDIT: path-sync coverage ===
cov:
  uv run pytest {{pytest_e2e}} --cov --cov-report=html

cov-full:
  uv run pytest {{pytest_e2e}} --cov --cov-report=html --cov-report=xml

open-cov: cov
  open htmlcov/index.html
# === OK_EDIT: path-sync coverage ===

# === DO_NOT_EDIT: path-sync typing ===
type-check:
  uv run ty check
# === OK_EDIT: path-sync typing ===

# === DO_NOT_EDIT: path-sync pkg-ext ===
pkg-pre-change *args:
  uv run --group release pkg-ext pre-change {{args}}

pkg-pre-commit *args:
  uv run --group release pkg-ext --is-bot pre-commit {{args}}

pkg-post-merge *args:
  uv run --group release pkg-ext --is-bot post-merge --push {{args}}

pkg-release-notes tag:
  uv run --group release pkg-ext release-notes --tag {{tag}}
# === OK_EDIT: path-sync pkg-ext ===

# === DO_NOT_EDIT: path-sync docs ===
docs-build:
  uv run scripts/fix_source_links.py {{REPO_URL}}
  uv run --group docs mkdocs build --strict

docs-serve:
  uv run scripts/fix_source_links.py {{REPO_URL}}
  uv run --group docs mkdocs serve
# === OK_EDIT: path-sync docs ===
# === DO_NOT_EDIT: path-sync typos ===
typos:
  typos --force-exclude .

typos-fix:
  typos --write-changes --force-exclude .
# === OK_EDIT: path-sync typos ===
# === DO_NOT_EDIT: path-sync secrets-check ===
secrets-check:
  betterleaks git . --pre-commit --no-banner

secrets-history:
  betterleaks git . --no-banner --redact -v
# === OK_EDIT: path-sync secrets-check ===

# Custom recipes below

ORCH_FIXTURE := "tests/fixtures/orchestration_rendering"

orchestration-fixture-init:
  uv run tfdo -w {{ORCH_FIXTURE}} run init

orchestration-smoke:
  #!/usr/bin/env bash
  set -uo pipefail
  fixture=tests/fixtures/orchestration_rendering
  uv run tfdo -w "$fixture" run plan
  code=$?
  if [[ "$code" -ne 0 && "$code" -ne 2 ]]; then
    exit "$code"
  fi
  uv run tfdo -w "$fixture" run apply --auto-approve
  exit $?
