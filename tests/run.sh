#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")"
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT

declare -A jobs
for suite in test-*.sh; do
  timeout 60 bash "$suite" >"$logs/$suite" 2>&1 &
  jobs[$suite]=$!
done

failed=0
for suite in "${!jobs[@]}"; do
  wait "${jobs[$suite]}" || failed=1
  cat "$logs/$suite"
done

echo
if ((failed)); then
  echo "Some checks failed"
  exit 1
fi
echo "All checks passed"
