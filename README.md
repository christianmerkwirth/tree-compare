# Tree Compare

A bash script to programmatically compare two directories (repositories) and display the differences in a color-coded tree view.

## Features

- **Tree View:** Displays the directory structure recursively.
- **Color Coding:** 
    - ${GREEN}Green${NC}: Identical files/directories.
    - ${RED}Red${NC}: Differing files/directories.
- **Line Difference Count:** Shows the number of lines that differ for each modified file.
- **Git Awareness:** Automatically ignores `.git` subdirectories.
- **Robust:** Handles filenames with spaces correctly.

## Usage

```bash
./tree_compare.sh <directory1> <directory2>
```

## Example Output

Files that are unique to one directory will show the total line count of that file. Files that exist in both but differ will show the count of added/removed lines.

## Requirements

- `bash`
- `diff`
- `realpath`
