#!/usr/bin/env bash

DENY=3
UNLOCK_SECONDS=600

blocked=0

RECORDS=$(faillock --user "$USER" 2>/dev/null |
    awk '$NF == "V" { print $1, $2 }')

COUNT=$(printf '%s\n' "$RECORDS" |
    awk 'NF { n++ } END { print n+0 }')

if (( COUNT >= DENY )); then
    LAST=$(printf '%s\n' "$RECORDS" | tail -n 1)

    LAST_EPOCH=$(date -d "$LAST" +%s 2>/dev/null) || LAST_EPOCH=0

    NOW=$(date +%s)

    if (( LAST_EPOCH > 0 && LAST_EPOCH + UNLOCK_SECONDS > NOW )); then
        blocked=1
    fi
fi

STATE=${1:-1}
MSG=${2:-"[Usuário bloqueado temporariamente]"}

if [[ "$STATE" =~ ^[01]$ ]] && (( blocked == STATE )); then
    echo "$MSG"
fi
