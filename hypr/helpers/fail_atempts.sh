#!/usr/bin/env bash

DENY=3
UNLOCK_SECONDS=600

# Read valid authentication failures
RECORDS=$(faillock --user "$USER" 2>/dev/null |
    awk '$NF == "V" { print $1, $2 }')

COUNT=$(printf '%s\n' "$RECORDS" |
    awk 'NF { n++ } END { print n+0 }')

# Not enough failures to trigger the threshold
if (( COUNT < DENY )); then
    exit 0
fi

# Get the latest failure timestamp
LAST=$(printf '%s\n' "$RECORDS" | tail -n 1)

if [[ -z "$LAST" ]]; then
    exit 0
fi

LAST_EPOCH=$(date -d "$LAST" +%s 2>/dev/null) || exit 0

NOW=$(date +%s)
REMAINING=$((LAST_EPOCH + UNLOCK_SECONDS - NOW))

if (( REMAINING > 0 )); then
    MINUTES=$((REMAINING / 60))
    SECONDS=$((REMAINING % 60))

    printf '* ...\n* Mas ninguém veio...\n* %02d:%02d' \
        "$MINUTES" "$SECONDS"
fi
