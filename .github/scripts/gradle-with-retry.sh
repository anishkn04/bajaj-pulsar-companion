#!/usr/bin/env bash
set -euo pipefail

max_attempts=3
log_file="$(mktemp)"
trap 'rm -f "$log_file"' EXIT

for (( attempt = 1; attempt <= max_attempts; attempt++ )); do
    : > "$log_file"
    if ./gradlew "$@" 2>&1 | tee "$log_file"; then
        exit 0
    else
        status=$?
    fi

    if ! grep -Fq 'Received status code 429 from server:' "$log_file" || (( attempt == max_attempts )); then
        exit "$status"
    fi

    delay=$((attempt * 10))
    echo "Gradle received HTTP 429; retrying in ${delay}s (attempt $((attempt + 1))/${max_attempts})."
    sleep "$delay"
done
