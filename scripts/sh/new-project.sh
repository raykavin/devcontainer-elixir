#!/bin/sh
# Creates the Mix project at the repository root with the official generators.
#
#   make new                                   supervised application
#   make new TYPE=lib                          library, no supervision tree
#   make new TYPE=umbrella                     empty umbrella project
#   make new TYPE=phoenix ARGS="--no-ecto"     Phoenix (phx_new options in ARGS)
#
# NAME defaults to PROJECT_NAME in snake_case. The generator runs in a temporary
# directory: files that already exist here (README.md, .gitignore, ...) are kept.
# The Hello World starter is replaced only while all of its files are unchanged.
# Credo, Dialyxir and, for Phoenix, Sobelow are added as development
# dependencies, and the coverage report gets no minimum threshold.
set -eu

fail() { echo "make new: $*" >&2; exit 1; }
log()  { echo "> $*"; }
info() { echo "  $*"; }

cd "$(dirname "$0")/../.."
root=$(pwd)
type=${TYPE:-app}
name=${NAME:-$(printf '%s' "${PROJECT_NAME:-my_app}" | tr 'A-Z.-' 'a-z__')}

case "$type" in
  app | lib | umbrella | phoenix) ;;
  *) fail "unknown TYPE '$type' (app, lib, umbrella or phoenix)." ;;
esac

# starter.sha256 lists the files of the starter project. mix.lock is not in it,
# because fetching dependencies may change it.
manifest=scripts/sh/starter.sha256
replace_starter=false
if [ -e mix.exs ]; then
  if [ ! -f "$manifest" ] || ! sha256sum --check --status "$manifest" 2> /dev/null; then
    fail "mix.exs already exists and is not the unchanged starter project. Nothing was changed."
  fi
  for dir in lib test config apps priv assets rel; do
    [ -d "$dir" ] || continue
    extra=$(find "$dir" -type f | while IFS= read -r file; do
      grep -qF "  $file" "$manifest" || echo "$file"
    done)
    [ -z "$extra" ] || fail "these files are not part of the starter project; move them first. Nothing was changed.
$extra"
  done
  replace_starter=true
fi
command -v mix > /dev/null 2>&1 || fail "Mix not found; run it inside the dev container."
printf '%s' "$name" | grep -Eq '^[a-z][a-z0-9_]*$' ||
  fail "invalid name '$name': start with a letter; use lowercase letters, digits and '_' (NAME=...)."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

log "Creating $name ($type)"
case "$type" in
  app)      mix new "$name" --sup "$@" ;;
  lib)      mix new "$name" "$@" ;;
  umbrella) mix new "$name" --umbrella "$@" ;;
  phoenix)
    ls -d "${MIX_HOME:-$HOME/.mix}"/archives/phx_new-* > /dev/null 2>&1 ||
      mix archive.install hex phx_new --force
    mix phx.new "$name" --no-install "$@" ;;
esac > generator.log 2>&1 || { cat generator.log >&2; fail "the generator failed."; }

# phx.new --umbrella appends _umbrella to the directory name
project=$(find . -mindepth 2 -maxdepth 2 -name mix.exs)
[ -n "$project" ] || { cat generator.log >&2; fail "the generator created no project."; }
cd "$(dirname "$project")"
rm -rf .git
# Git does not track the empty directory of a new umbrella
[ "$type" != umbrella ] || touch apps/.gitkeep

quality='{:credo, "~> 1.7", only: [:dev, :test], runtime: false},
{:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false}'
if [ "$type" = phoenix ]; then
  quality="$quality,
{:sobelow, \"~> 0.14\", only: [:dev, :test], runtime: false}"
  # The container publishes port 4000 on the host's loopback interface only;
  # inside it the endpoint must listen on every interface to be reachable
  sed -i 's/ip: {127, 0, 0, 1}/ip: {0, 0, 0, 0}/' config/dev.exs
fi

# Handles the list styles of the generators: "[]", only comments, or entries.
# Elixir lists take no trailing comma, so look for entries before adding one.
awk -v quality="$quality" '
  /^  *defp deps do/ { print; in_deps = 1; next }
  in_deps && /^ *\[\] *$/ { print "[" quality "]"; in_deps = 0; next }
  in_deps && /^ *\[ *$/ { print; in_list = 1; in_deps = 0; next }
  in_list && /^ *\] *$/ { print quality (entries ? "," : ""); printf "%s", list; in_list = 0 }
  in_list { list = list $0 "\n"; if ($0 !~ /^ *#/) entries = 1; next }
  { print }
' mix.exs > mix.exs.new
mv mix.exs.new mix.exs
for file in mix.exs apps/*/mix.exs; do
  if [ -f "$file" ] && ! grep -q 'apps_path:' "$file"; then
    sed -i 's/^      version: .*/&\n      test_coverage: [summary: [threshold: 0]],/' "$file"
  fi
done
grep -q ':dialyxir' mix.exs || fail "could not add the development dependencies to mix.exs."

# Phoenix generates usage rules for agents. This repository has its own
# AGENTS.md, so they become a reference that the web rule points to.
if [ -f AGENTS.md ]; then
  mkdir -p .claude/docs
  mv AGENTS.md .claude/docs/phoenix.md
fi

if [ "$replace_starter" = true ]; then
  log "Removing the unchanged starter project"
  (
    cd "$root"
    grep -v '^#' "$manifest" | while read -r _ file; do rm -f "$file"; done
    rm -f mix.lock "$manifest"
    find lib test -depth -type d -empty -delete
  )
fi

log "Copying the project to $root"
find . -type f > "$tmp/files"
while IFS= read -r file; do
  file=${file#./}
  if [ -e "$root/$file" ]; then
    info "Kept the existing $file"
  else
    mkdir -p "$root/$(dirname "$file")"
    cp "$file" "$root/$file"
  fi
done < "$tmp/files"

cd "$root"
log "Fetching dependencies"
if ! mix deps.get; then
  fail "the project was created, but fetching its dependencies failed. Fix the cause (usually network access), then run: make deps format"
fi
mix format

log "Project $name created"
info "Next: make test, make check"
[ "$type" != umbrella ] || info "Add applications with: cd apps && mix new my_service --sup"
if [ "$type" = phoenix ]; then
  info "Set the database host in config/dev.exs if you use one, then run: mix setup"
  info "With HTML pages, make security reports a missing Content-Security-Policy until you define one"
fi
