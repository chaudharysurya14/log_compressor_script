#!/bin/bash

# Directory containing log files
LOG_DIR="/var/logs/app_logs"

# Directory to store compressed files
ARCHIVE_DIR="/var/logs/app_logs/archives"

# Date format used in log filenames
LOG_DATE_FORMAT="%y%m%d"

# Create necessary directories
mkdir -p "$ARCHIVE_DIR"

# Determine yesterday's date in YYMMDD format
CURRENT_DATE=$(date +%F)

#YESTERDAY_DATE=$(date -d "yesterday" +%y%m%d)

YESTERDAY_DATE=$(date -d "yesterday" +%F)
# Filename for the compressed archive
ARCHIVE_FILE="$ARCHIVE_DIR/logs_$YESTERDAY_DATE.tar.gz"

# Find log files modified yesterday
LOG_FILES=$(find "$LOG_DIR" -type f -name "*.log.$YESTERDAY_DATE.log")

# Check if there are log files to process
if [ -n "$LOG_FILES" ]; then
  # Change directory to LOG_DIR
  cd "$LOG_DIR" || { echo "Failed to change directory to $LOG_DIR"; exit 1; }

  # Create an array of filenames (basename of each file)
  FILES_TO_ARCHIVE=()
  while IFS= read -r -d '' file; do
    FILES_TO_ARCHIVE+=("$(basename "$file")")
  done < <(find "$LOG_DIR" -type f -name "*.log.$YESTERDAY_DATE.log" -print0)

  # Create the tarball with files prefixed by logs_$YESTERDAY_DATE/
  tar -czf "$ARCHIVE_FILE" --transform "s|^|logs_$YESTERDAY_DATE/|" "${FILES_TO_ARCHIVE[@]}"

  # Check if tar command was successful
  if [ $? -eq 0 ]; then
    # Remove log files after compression
    echo "$LOG_FILES" | xargs rm
  else
    echo "Error: Failed to create archive."
  fi

  # Go back to the original directory
  cd - > /dev/null || exit 1
else
  echo "No log files found for $YESTERDAY_DATE."
fi

# Find and remove archive files older than 2 months
find "$ARCHIVE_DIR" -type f -name "logs_*.tar.gz" -mtime +7 -exec rm {} \;

