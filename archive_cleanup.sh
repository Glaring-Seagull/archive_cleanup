#!/usr/bin/bash
set -euo pipefail

# Defaults
LOG_FILE="./archive_cleanup.log"
PIGZ_BIN="$(command -v pigz || true)"
GZIP_BIN="$(command -v gzip || true)"

usage() {
    echo "Usage: $0 -a <archive_path> -d <days_old> -f <filelist>"
    echo "  -a  Target archive tar.gz path"
    echo "  -d  File age threshold in days"
    echo "  -f  Path to file containing list of directories to scan"
    exit 1
}

log() {
    echo "$(date "+%F %T") - $1" | tee -a "$LOG_FILE"
}

# Parse args
ARCHIVE=""
DAYS=""
FILELIST=""

while getopts "a:d:f:" opt; do
    case $opt in
        a) ARCHIVE="$OPTARG" ;;
        d) DAYS="$OPTARG" ;;
        f) FILELIST="$OPTARG" ;;
        *) usage ;;
    esac
done

[[ -z "$ARCHIVE" || -z "$DAYS" || -z "$FILELIST" ]] && usage

log "Starting archive/cleanup. Archive: $ARCHIVE Days: $DAYS Filelist: $FILELIST"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# Collect files
log "Scanning directories for eligible files..."

while IFS= read -r path; do
    [[ -z "$path" ]] && continue
    if [[ -d "$path" ]]; then
        find "$path" -type f -mtime +"$DAYS" -print >> "$TMPDIR/files_to_archive.txt"
    else
        log "Path not valid: $path"
    fi
done < "$FILELIST"

log "File collection complete. $(wc -l < "$TMPDIR/files_to_archive.txt") files found."

# Build tar file list preserving structure
log "Creating archive structure..."

if [[ -n "$PIGZ_BIN" ]]; then
    COMPRESSOR="$PIGZ_BIN"
else
    COMPRESSOR="$GZIP_BIN"
fi

tar -cf - -T "$TMPDIR/files_to_archive.txt" | $COMPRESSOR > "$ARCHIVE"
log "Archive created at $ARCHIVE using compressor: $COMPRESSOR"

# Delete files after archive
log "Deleting archived files..."

xargs -a "$TMPDIR/files_to_archive.txt" -P 4 -I {} rm -f "{}"
log "File deletion complete."

log "Archive/Cleanup operation finished successfully."
