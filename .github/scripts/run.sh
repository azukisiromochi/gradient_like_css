#!/usr/bin/env bash
# Runs a command. If it fails, shows its output as an error annotation, so
# the failure is visible on the pull request without opening the logs.
#
# Usage: .github/scripts/run.sh <title> <command> [args...]
set -uo pipefail

title="$1"
shift

output="$("$@" 2>&1)"
status=$?
printf '%s\n' "$output"

if [ "$status" -ne 0 ]; then
  # Keep the end of the output, where the errors usually are.
  tail_output="$(printf '%s\n' "$output" | tail -n 60)"
  tail_output="${tail_output//'%'/'%25'}"
  tail_output="${tail_output//$'\r'/'%0D'}"
  tail_output="${tail_output//$'\n'/'%0A'}"
  echo "::error title=${title}::${tail_output}"
fi
exit "$status"
