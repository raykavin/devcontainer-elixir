PROJECT_NAME ?= my-app
VERSION      ?= 1.0.0

# Toolchain selected by make init-project; the production image uses the same one
ELIXIR_OTP   := $(shell sed -n 's/.*ELIXIR_OTP: "\(.*\)"/\1/p' .devcontainer/docker-compose.yml)

# The Makefile orchestrates; the scripts do the work and can also run alone.
#   make init   on the host, before the first build: asks the configuration
#               questions and writes .devcontainer/* (.devcontainer/init/)
#   make setup  inside the dev container, run once by postCreateCommand:
#               applies that configuration (.devcontainer/setup/)
INIT  := .devcontainer/init
SETUP := .devcontainer/setup

.PHONY: help
help:
	@echo "Initialization (host, before opening the container):"
	@echo "  init               Run every init step below, then offer to open VS Code"
	@echo "  init-env           Create .devcontainer/.env.local from .env.example (if missing)"
	@echo "  init-project       Project name, Elixir/OTP pair, timezone and Phoenix generator"
	@echo "  init-git           Git identity, origin URL and initial branch"
	@echo "  init-ai            Claude Code, ECC and add-ons (+ CLAUDE.local.md)"
	@echo "  init-ruflo         Ruflo profile"
	@echo "  init-summary       Show the current configuration and the manual steps left"
	@echo "  init-open          Open VS Code inside the dev container"
	@echo ""
	@echo "Container setup (inside the dev container; postCreateCommand runs make setup):"
	@echo "  setup              Run every setup step below (AI tooling and Ruflo never fail it)"
	@echo "  setup-git          Repository, Git identity, origin and develop branch"
	@echo "  setup-private      Private Git and Hex dependencies (only when configured)"
	@echo "  setup-volumes      Fix the ownership of the named volumes"
	@echo "  ai-setup           Install/repair optional AI tooling"
	@echo "  ruflo-setup        Install or verify the selected Ruflo profile"
	@echo "  setup-elixir       Hex, rebar3, optional phx_new and the project's dependencies"
	@echo "  setup-shell        fish configuration and default shell"
	@echo ""
	@echo "Project (inside the dev container):"
	@echo "  new                Create the Mix project here: TYPE=app|lib|umbrella|phoenix"
	@echo "                     [NAME=my_app] [ARGS=\"generator options\"]"
	@echo "  deps               Fetch the locked dependencies"
	@echo "  deps-update        Update the dependencies within the mix.exs requirements"
	@echo "  compile            Compile, warnings as errors"
	@echo "  run                Run the application (mix phx.server when Phoenix is present)"
	@echo "  iex                Open IEx with the application started"
	@echo "  clean              Remove compiled artifacts and coverage reports"
	@echo ""
	@echo "Quality (inside the dev container):"
	@echo "  format             Format the code"
	@echo "  format-check       Check the formatting without writing"
	@echo "  test               Run tests (ARGS=\"test/file_test.exs:12\")"
	@echo "  coverage           Run tests with a coverage report (cover/)"
	@echo "  lint               Static analysis with Credo"
	@echo "  dialyzer           Type analysis with Dialyzer (first run builds the PLTs)"
	@echo "  security           Audit Hex packages; Sobelow when Phoenix is present"
	@echo "  check              Every check above, stopping at the first failure"
	@echo ""
	@echo "Production:"
	@echo "  release            Assemble a release in _build/prod/rel (inside the dev container)"
	@echo "  build              Build the production image (Dockerfile; on the host)"
	@echo "  deploy             Push the production image (scripts/sh/deploy.sh; on the host)"
	@echo ""
	@echo "AI tooling (inside the dev container):"
	@echo "  ai                 Start Claude Code with Sonnet and an Opus advisor"
	@echo "  ai-polaris         Coordinate open sessions in the main checkout"
	@echo "  ai-sirius          Backend: domain, OTP processes, persistence, APIs (new worktree)"
	@echo "  ai-vega            Frontend with a web UI; adapters and integrations without (new worktree)"
	@echo "  ai-nash            Review the integrated diff (optional fifth terminal)"
	@echo "  ai-rigel           Test acceptance criteria and regressions"
	@echo "  architecture       Check project dependency boundaries"
	@echo "  ai-eval            Evaluate offline (AI_EVAL_LIVE=1 opts into a billed review)"
	@echo "  ai-test            Run offline orchestration tests (Node.js)"
	@echo "  ai-test-cli        Exercise Claude Code with a simulated local provider"
	@echo "  ruflo-status       Check the profile and native storage"

# --- Initialization (host) ------------------------------------------------------
# Each step saves its answers when it finishes and offers the current values as
# defaults, so any step can be re-run alone. Steps run in the order listed.
.PHONY: init init-env init-project init-git init-ai init-ruflo init-summary init-open
init: init-project init-git init-ai init-ruflo
	@sh $(INIT)/summary.sh
	@sh $(INIT)/open.sh --ask

init-env:
	@sh $(INIT)/env.sh

# Both steps write .devcontainer/.env.local
init-project init-git: init-env

init-project:
	@sh $(INIT)/project.sh

init-git:
	@sh $(INIT)/git.sh

init-ai:
	@sh $(INIT)/ai.sh

init-ruflo:
	@sh $(INIT)/ruflo.sh

init-summary:
	@sh $(INIT)/summary.sh

init-open:
	@sh $(INIT)/open.sh

# --- Container setup ------------------------------------------------------------
# Order matters: Git first, the volume ownership before anything writes to the
# volumes, private access before the dependencies, the login shell last. AI tooling and Ruflo are optional: their
# failure is reported and the setup goes on (retry with make ai-setup or make
# ruflo-setup).
.PHONY: setup setup-git setup-private setup-volumes setup-elixir setup-shell require-container
setup: setup-git setup-volumes
	@$(MAKE) --no-print-directory ai-setup \
		|| echo "  AI tooling setup incomplete (see messages above). Retry with: make ai-setup"
	@$(MAKE) --no-print-directory ruflo-setup \
		|| echo "  Optional Ruflo setup failed. Retry with: make ruflo-setup"
	@$(MAKE) --no-print-directory setup-private setup-elixir setup-shell
	@echo ""
	@echo "> Setup completed successfully"
	@[ ! -f mix.exs ] || echo "  Run: make run"
	@if [ ! -f mix.exs ] || [ -f scripts/sh/starter.sha256 ]; then \
		echo "  Create your project: make new   (replaces the starter; options: make help)"; \
	fi

# These steps change global Git, shell and system settings: never on the host
setup-git setup-private setup-volumes setup-elixir setup-shell: require-container

require-container:
	@[ -f /.dockerenv ] || [ -f /run/.containerenv ] || { \
		echo "make $(MAKECMDGOALS) runs inside the dev container; on the host use make init." >&2; exit 1; }

setup-git:
	@sh $(SETUP)/git.sh

setup-private:
	@sh $(SETUP)/private.sh

# Also runs on every container start (postStartCommand)
setup-volumes:
	@sh .devcontainer/post-start.sh

setup-elixir:
	@sh $(SETUP)/elixir.sh

setup-shell:
	@sh $(SETUP)/shell.sh

# --- Project --------------------------------------------------------------------
# TYPE, NAME and ARGS are read by make new; ARGS also reaches mix test.
TYPE ?= app
NAME ?=
ARGS ?=

.PHONY: new
new:
	@TYPE="$(TYPE)" NAME="$(NAME)" sh scripts/sh/new-project.sh $(ARGS)

.PHONY: require-project
require-project:
	@[ -f mix.exs ] || { echo "No mix.exs here. Create the project with: make new" >&2; exit 1; }

.PHONY: deps deps-update compile run iex clean
deps deps-update compile run iex clean: require-project

deps:
	@mix deps.get

deps-update:
	@mix deps.update --all

compile:
	@mix compile --warnings-as-errors

run:
	@if grep -q '"phoenix":' mix.lock 2>/dev/null; then exec mix phx.server; else exec mix run --no-halt; fi

iex:
	@iex -S mix

# Keeps deps/ and the shared caches in ~/.mix and ~/.hex
clean:
	@rm -rf _build cover
	@echo "Removed _build/ and cover/"

# --- Quality --------------------------------------------------------------------
.PHONY: format format-check test coverage lint dialyzer security check
format format-check test coverage lint dialyzer security check: require-project

format:
	@mix format

format-check:
	@mix format --check-formatted

test:
	@mix test $(ARGS)

coverage:
	@mix test --cover

lint:
	@mix credo

dialyzer:
	@mix dialyzer

security:
	@sh scripts/sh/security.sh

# Recursive calls keep the order, even with make -j
check:
	@for step in format-check compile architecture lint test dialyzer security; do \
		echo "> make $$step"; $(MAKE) --no-print-directory $$step ARGS= || exit 1; \
	done

# --- Production -----------------------------------------------------------------
.PHONY: release
release: require-project
	@sh scripts/sh/release.sh

.PHONY: build
build: require-project
	@scripts/sh/build.sh $(PROJECT_NAME) $(VERSION) $(ELIXIR_OTP)

.PHONY: deploy
deploy:
	@scripts/sh/deploy.sh $(PROJECT_NAME) $(VERSION)

# --- AI tooling -----------------------------------------------------------------
.PHONY: ai
ai:
	@claude --model sonnet --advisor opus

.PHONY: ai-polaris ai-sirius ai-vega ai-rigel ai-nash
ai-polaris ai-sirius ai-vega ai-rigel ai-nash:
	@sh scripts/sh/ai-session.sh $(@:ai-%=%)

.PHONY: architecture ai-eval
architecture: require-project
	@sh scripts/sh/architecture.sh

ai-eval:
	@node .claude/eval.cjs $(if $(and $(findstring command line,$(origin AI_EVAL_LIVE)),$(filter 1,$(AI_EVAL_LIVE))),--live)

.PHONY: ai-test
ai-test:
	@node --test .claude/tests/*.cjs

.PHONY: ai-test-cli
ai-test-cli:
	@node --test .claude/tests/cli/smoke.cjs

.PHONY: ai-setup
ai-setup: setup-volumes
	@sh $(SETUP)/ai.sh

.PHONY: ruflo-setup ruflo-status
ruflo-setup:
	@sh .devcontainer/ruflo.sh setup

ruflo-status:
	@sh .devcontainer/ruflo.sh status
