#!/usr/bin/env bash
root=$(cd "$(dirname "$0")" && pwd) || exit 1
export STARTAI_RUN=local STARTAI_CACHE="$root/cache" STARTAI_OFFLINE=1
exec bash "$root/site/start.sh"
