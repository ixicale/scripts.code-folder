#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025, ixicale
#
# Script to generate a .code-folders file containing paths to Git repositories
# found recursively in subdirectories of the target directory.
#
# Usage:
#   run.sh [search_directory] [output_directory]
#
# Parameters:
#   search_directory  - Directory to search for Git repositories (default: current directory)
#   output_directory  - Directory where to create the .code-folders file (default: current directory)
#
# Examples:
#   ./run.sh                    # Search current dir, output to current dir
#   ./run.sh /path/to/projects  # Search /path/to/projects, output to current dir
#   ./run.sh /search /output    # Search /search, output to /output (creates /output if needed)

set -euo pipefail

# Find all Git repositories recursively in subdirectories
#
# This function searches for .git directories at any depth below the root directory
# (minimum depth 2 to exclude the root directory itself) and extracts the parent
# directory paths, which represent the actual repository locations.
#
# Args:
#   $1 - root directory to search
#   $2 - temporary file to write results
# Returns:
#   writes repository paths to temporary file (one per line, sorted)
find_git_repositories() {
  local root_dir="$1"
  local temp_file="$2"

  # Find .git directories recursively at any depth (excluding root directory)
  # Use sed to remove ./.git suffix and ./ prefix, then sort
  find "$root_dir" -mindepth 2 -type d -name ".git" 2>/dev/null | \
    sed 's|/.git$||; s|^\./||' | \
    sort -u > "$temp_file"
}

# Generate JSON output file from list of repository directories
#
# Creates a VSCode workspace-compatible JSON file with absolute paths to all
# discovered Git repositories. The JSON format follows VSCode's multi-root
# workspace specification.
#
# Args:
#   $1 - root absolute path (base path for constructing absolute repository paths)
#   $2 - temporary file containing repository names (relative paths)
#   $3 - output file path for the generated JSON
# Output:
#   JSON array with objects containing "path" fields pointing to repository directories
generate_json_output() {
  local root_abs="$1"
  local temp_file="$2"
  local output_file="$3"

  local repo_count
  repo_count=$(wc -l < "$temp_file")

  # Generate JSON array
  {
    echo "["

    local current_line=0
    while IFS= read -r repo_name; do
      current_line=$((current_line + 1))
      local repo_path="${root_abs}/${repo_name}/"

      # Add comma for all but the last entry
      if [ "$current_line" -lt "$repo_count" ]; then
        echo "  { \"path\": \"${repo_path}\" },"
      else
        echo "  { \"path\": \"${repo_path}\" }"
      fi
    done < "$temp_file"

    echo "]"
  } > "$output_file"
}

# Main function to orchestrate the script execution
#
# Coordinates the entire process: validates inputs, creates directories as needed,
# searches for repositories, and generates the final output file.
#
# Args:
#   $1 - search directory (defaults to current directory)
#   $2 - output directory (defaults to current directory)
# Behavior:
#   - Validates that search directory exists (fails if not)
#   - Creates output directory if it doesn't exist
#   - Output filename is always based on search directory name
# Exit codes:
#   0 - Success
#   1 - Error (directory not found, cannot create output directory, etc.)
main() {
  local search_dir="${1:-.}"
  local output_dir="${2:-.}"

  # Validate and resolve search directory to absolute path
  if [ ! -d "$search_dir" ]; then
    echo "Error: Search directory '$search_dir' does not exist" >&2
    exit 1
  fi

  local search_absolute_path
  search_absolute_path="$(cd "$search_dir" && pwd -P)"

  # Validate and resolve output directory to absolute path
  local output_absolute_path
  if [ ! -d "$output_dir" ]; then
    # Create output directory if it doesn't exist
    if ! mkdir -p "$output_dir" 2>/dev/null; then
      echo "Error: Cannot create output directory '$output_dir'" >&2
      exit 1
    fi
    echo "Created output directory: $output_dir"
  fi
  output_absolute_path="$(cd "$output_dir" && pwd -P)"

  # Determine output file name based on search directory name
  local output_filename
  output_filename="$output_absolute_path/$(basename "$search_absolute_path").code-folders"

  # Create temporary file for intermediate results
  local temp_file
  temp_file="$(mktemp)"

  # Ensure cleanup on exit
  trap 'if [ -n "${temp_file:-}" ]; then rm -f "$temp_file" 2>/dev/null || true; fi' EXIT

  # Find all Git repositories
  cd "$search_absolute_path"
  find_git_repositories "." "$temp_file"

  # Handle case where no repositories are found
  if [ ! -s "$temp_file" ]; then
    echo "[]" > "$output_filename"
    echo "Generated: $output_filename (no entries found)"
    exit 0
  fi

  # Generate JSON output
  generate_json_output "$search_absolute_path" "$temp_file" "$output_filename"

  echo "✅ Done: $output_filename"
}

main "$@"
