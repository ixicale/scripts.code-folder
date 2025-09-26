# scripts.code-folder

A utility script that generates VSCode workspace folder configurations by scanning directories for Git repositories.

## Description

This tool recursively searches subdirectories for `.git` folders and generates a `.code-folders` file with the absolute paths of their parent directories. This is useful for creating VSCode workspace configurations that include multiple repositories at any nesting level.

## Features

- Automatically detects Git repositories recursively in subdirectories
- Generates VSCode workspace-compatible folder configurations
- Handles absolute path resolution
- Creates clean JSON output format
- Modular, well-documented code structure
- Built-in error handling and validation
- Automatic cleanup of temporary files
- Cross-platform compatible (Linux, macOS, WSL)

## Requirements

- Bash shell
- Standard UNIX utilities: `find`, `sort`, `wc`, `mktemp`
- No additional dependencies required

## Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/ixicale/scripts.code-folder.git
   cd scripts.code-folder
   ```

2. Make the script executable (if not already):
   ```bash
   chmod +x run.sh
   ```

## Usage

### Basic Usage

Run the script in the current directory:
```bash
./run.sh
```

### Advanced Usage

The script accepts two optional parameters:

**Search in specific directory, output to current directory:**
```bash
./run.sh /path/to/your/projects
```

**Search in one directory, output to another:**
```bash
./run.sh /path/to/search /path/to/output
```

**Parameter details:**
- **Parameter 1** (search_directory): Directory to search for Git repositories (default: current directory)
- **Parameter 2** (output_directory): Directory where to create the .code-folders file (default: current directory)
- If the output directory doesn't exist, it will be created automatically
- The output filename is always based on the search directory name

**Usage Examples:**

- Online execution (requires curl):
```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ixicale/scripts.code-folder/main/run.sh)"
```

- Local execution (A):
```bash
# Search current directory, output current directory
./run.sh
# → Creates: ./current_dir_name.code-folders
```
- Local execution (B):
```bash
# Search /home/user/projects, output to current directory
./run.sh /home/user/projects
# → Creates: ./projects.code-folders
```
- Local execution (C):
```bash
# Search /home/user/projects, output to /backups
./run.sh /home/user/projects /backups
# → Creates: /backups/projects.code-folders
# → If /backups doesn't exist, it will be created
```

### Example Output

If you have a directory structure like:
```
projects/
├── frontend/
│   └── webapp/
│       └── .git/
├── backend/
│   ├── api/
│   │   └── .git/
│   └── database/
│       └── migrations/
│           └── .git/
└── mobile/
    └── .git/
```

The script will generate a `projects.code-folders` file containing:
```json
[
  { "path": "/absolute/path/to/projects/backend/api/" },
  { "path": "/absolute/path/to/projects/backend/database/migrations/" },
  { "path": "/absolute/path/to/projects/frontend/webapp/" },
  { "path": "/absolute/path/to/projects/mobile/" }
]
```

## VSCode Integration

To use the generated file with VSCode:

1. Open VSCode
2. Go to File > Add Folder to Workspace
3. Paste the contents of the generated `.code-folders` file into your workspace configuration

## Troubleshooting

### No Output Generated
If the script outputs "no entries found", it means no subdirectories with `.git` folders were found during the recursive search. Ensure your repositories have `.git` directories within the target directory tree.

### Directory Not Found Error
- **"Error: Search directory does not exist"**: Ensure the search directory path is correct and accessible
- **"Error: Cannot create output directory"**: Check permissions for creating the output directory

### Output Directory Creation
The script will automatically create the output directory if it doesn't exist and display: "Created output directory: /path/to/output"

### Permission Denied
If you get permission errors, make sure the script is executable:
```bash
chmod +x run.sh
```

### Command Not Found
Ensure you're running the script with `./run.sh` from the directory containing the script.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contributing

Feel free to submit issues and pull requests to improve this tool.
