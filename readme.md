# Archive Cleanup

A generic archival and cleanup script that finds files older than a specified age threshold, archives them, and removes the originals.

## Overview

This script scans specified directories, identifies files that are older than a given number of days, compresses them into a tar.gz archive, and deletes the original files. It's useful for managing disk space by archiving old files to a central location.

## Features

- **Efficient compression**: Uses `pigz` (parallel gzip) if available, falls back to `gzip`
- **Parallel deletion**: Removes files concurrently (4 processes by default)
- **Structured archives**: Preserves directory structure in the tar archive
- **Logging**: All operations are logged with timestamps to `archive_cleanup.log`
- **Safe operations**: Uses `set -euo pipefail` for error handling and temporary directories

## Usage

```bash
./archive_cleanup.sh -a <archive_path> -d <days_old> -f <filelist>
```

### Options

- `-a <archive_path>`: Target archive tar.gz file path (e.g., `/backups/archive_2025.tar.gz`)
- `-d <days_old>`: File age threshold in days. Files older than this will be archived (e.g., `30`)
- `-f <filelist>`: Path to file containing a list of directories to scan, one per line

### Example

```bash
./archive_cleanup.sh -a /backups/old_files.tar.gz -d 30 -f paths_to_scan.txt
```

where `paths_to_scan.txt` contains:
```
/var/log
/home/user/downloads
/tmp/old_data
```

## Testing

Use the provided test script to create a mock environment and test the archive cleanup script:

```bash
./archive_cleanup_test.sh
```

This creates:
- `test_env/`: Mock directory structure with files of varying ages
- `test_paths.txt`: File list for testing
- Sample files dating back 31 days

Then run the script with the test environment:

```bash
./archive_cleanup.sh -a archive_output.tar.gz -d 30 -f test_paths.txt
```

## Output

- **archive_cleanup.log**: Log file with timestamps for all operations
- **tar.gz archive**: Compressed archive at the specified path containing all archived files
- Files older than the threshold are deleted after successful archiving

## Dependencies

- `tar`: GNU tar or compatible
- `gzip` or `pigz`: For compression (pigz recommended for faster parallel compression)
- `bash`: Version 4.0+