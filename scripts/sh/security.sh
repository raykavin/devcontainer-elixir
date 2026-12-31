#!/bin/sh
# Security checks: known advisories and retired packages in mix.lock and, for
# every Phoenix application of the project, Sobelow's static analysis.
# Accepted findings: `hex: [ignore_advisories: [...]]` in mix.exs, and
# `mix sobelow --mark-skip-all` (.sobelow-skips).
set -eu
cd "$(dirname "$0")/../.."
failed=0

echo "> mix hex.audit"
mix hex.audit || failed=1

for dir in . apps/*; do
  grep -qs '{:phoenix,' "$dir/mix.exs" || continue
  echo "> mix sobelow ($dir)"
  mix sobelow --root "$dir" --skip --exit Medium || failed=1
done
exit "$failed"
