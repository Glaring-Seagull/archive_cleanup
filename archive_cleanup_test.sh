#!/usr/bin/bash

# create_test_env.sh
# Creates a mock directory environment for testing archive_cleanup.sh

set -euo pipefail

BASE_DIR="test_env"
FILELIST="test_paths.txt"

# Cleanup old environment
rm -rf "$BASE_DIR" "$FILELIST"
mkdir -p "$BASE_DIR"

# Create directory structure
mkdir -p "$BASE_DIR/path1/sub1" "$BASE_DIR/path2/sub2" "$BASE_DIR/path3"

echo "$BASE_DIR/path1" >> "$FILELIST"
echo "$BASE_DIR/path2" >> "$FILELIST"
echo "$BASE_DIR/path3" >> "$FILELIST"

# Create files with varying ages
create_files() {
    local dir="$1"
    local prefix="$2"

    echo "Creating files in $dir..."

    for i in {1..5}; do
        fname="$dir/${prefix}_recent_$i.txt"
        echo "Recent file $i" > "$fname"
        # Recent: no mtime change
    done

    for i in {1..5}; do
        fname="$dir/${prefix}_old_$i.txt"
        echo "Old file $i" > "$fname"
        # Set file age to 31 days old
        touch -d "31 days ago" "$fname"
    done
}

create_files "$BASE_DIR/path1/sub1" "p1"
create_files "$BASE_DIR/path2/sub2" "p2"
create_files "$BASE_DIR/path3" "p3"


echo "Test environment created."
echo "Directory: $BASE_DIR"
echo "File list: $FILELIST"
echo

echo "Run example test:"
echo "  ./archive_cleanup.sh -a archive_output.tar.gz -d 30 -f $FILELIST"
