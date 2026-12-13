#!/usr/bin/env bash

set -Eeuo pipefail

FILTER=""
LOG_DIR="./logs"
CONFIG_FILE="./gallery-dl.conf"

# gallery-dl options
GALLERY_DL_OPTIONS=(
    --config "$CONFIG_FILE"
    --cbz
    --sleep 2-4
    --sleep-request 1-2
    --sleep-429 120
    --sleep-retries "exp=30"
    --option "lang=en"
)

usage() {
cat << HELP_MSG

USAGE:
    $(basename "$0") <URL> [FILTER]
    $(basename "$0") -K <URL>
    $(basename "$0") -j <URL>
    $(basename "$0") -g <URL>
    $(basename "$0") [-h | --help]

ARGUMENTS:
    URL           URL to download
    FILTER        Custom filter (optional)

OPTIONS:
    -K            Display available metadata keys.
    -j            Display metadata in JSON format.
    -g            Display URLs of extracted media.
    -h, --help    Display this help message.

EXAMPLES:
    $(basename "$0") "https://example.com/gallery/123"

    $(basename "$0") "https://example.com/gallery/123" "FILTER"

    $(basename "$0") -K "https://example.com/gallery/123"

    $(basename "$0") -j "https://example.com/gallery/123"

    $(basename "$0") -g "https://example.com/gallery/123"

GALLERY-DL FIXED OPTIONS:
    -c, --config FILE      Load additional configuration file.
    --cbz                  Create CBZ archives.
    --sleep 2-4            Delay between downloads.
    --sleep-request 1-2    Delay between requests.
    --sleep-429 120        Wait time after HTTP 429.
    --sleep-retries exp=30 Exponential retry delay.
    --option lang=en       Set language to English.

LOGGING:
    Log files are saved in:
    $LOG_DIR

HELP_MSG
}

error() {
    echo "[ERROR] $*" >&2
    exit 1
}

if [[ $# -eq 1 && ( "$1" == "-h" || "$1" == "--help" ) ]]; then
    usage
    exit 0
fi

# inspection modes
if [[ $# -gt 0 && ( "$1" == "-K" || "$1" == "-j" || "$1" == "-g" ) ]]; then

    MODE="$1"

    if [[ $# -ne 2 ]]; then
        usage
        exit 1
    fi

    URL="$2"

    [[ -n "$URL" ]] || error "No URL specified."

    command -v gallery-dl >/dev/null 2>&1 ||
        error "gallery-dl is not installed or is not available in PATH."

    echo "=========================================="
    echo "Mode: $MODE"
    echo "URL:  $URL"
    echo "=========================================="
    echo

    exec gallery-dl "$MODE" "$URL"
fi

# download mode
if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 1
fi

command -v gallery-dl >/dev/null 2>&1 ||
    error "gallery-dl is not installed or is not available in PATH."

[[ -f "$CONFIG_FILE" ]] ||
    error "Configuration file not found: $CONFIG_FILE"

URL="$1"
FILTER="${2:-$FILTER}"

[[ -n "$URL" ]] || error "No URL specified."

mkdir -p "$LOG_DIR"

TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S_%N')
LOG_FILE="$LOG_DIR/gallery-dl_$TIMESTAMP.log"

echo "=========================================="
echo "URL:    $URL"
echo "Filter: ${FILTER:-None}"
echo "Log:    $LOG_FILE"
echo "=========================================="
echo

GALLERY_DL_ARGS=(
    "${GALLERY_DL_OPTIONS[@]}"
)

if [[ -n "$FILTER" ]]; then
    GALLERY_DL_ARGS+=(--child-filter "$FILTER")
fi

read -r -p "Press [ENTER] to start..."
echo "Starting task..."

if gallery-dl \
    "${GALLERY_DL_ARGS[@]}" \
    "$URL" 2>&1 | tee "$LOG_FILE"; then

    echo
    echo "[SUCCESS] task completed."

else
    STATUS=${PIPESTATUS[0]}

    echo
    echo "[ERROR] gallery-dl exited with status $STATUS."
    echo "Check the log file: $LOG_FILE"

    exit "$STATUS"
fi
