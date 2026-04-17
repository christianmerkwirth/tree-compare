#!/bin/bash

# ANSI Color Codes
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <dir1> <dir2>"
    exit 1
fi

DIR1=$(realpath "$1")
DIR2=$(realpath "$2")

# Function to check if a file or directory differs
# Returns 0 if same, 1 if differs
check_diff() {
    local rel_path="$1"
    local p1="$DIR1/$rel_path"
    local p2="$DIR2/$rel_path"

    if [ ! -e "$p1" ] || [ ! -e "$p2" ]; then
        return 1
    fi

    if [ -d "$p1" ] && [ -d "$p2" ]; then
        # Check recursively if any file inside differs
        if diff -rq "$p1" "$p2" -x .git > /dev/null 2>&1; then
            return 0
        else
            return 1
        fi
    else
        # Compare files
        if diff -q "$p1" "$p2" > /dev/null 2>&1; then
            return 0
        else
            return 1
        fi
    fi
}

# Function to count differing lines
count_diff_lines() {
    local rel_path="$1"
    local p1="$DIR1/$rel_path"
    local p2="$DIR2/$rel_path"

    if [ ! -f "$p1" ]; then
        echo "(Only in $DIR2: $(wc -l < "$p2" | xargs) lines)"
    elif [ ! -f "$p2" ]; then
        echo "(Only in $DIR1: $(wc -l < "$p1" | xargs) lines)"
    else
        local diff_count=$(diff -u "$p1" "$p2" | grep -E "^[+-][^+-]" | wc -l | xargs)
        echo "($diff_count lines differ)"
    fi
}

print_tree() {
    local rel_path="$1"
    local indent="$2"
    local p1="$DIR1/$rel_path"
    local p2="$DIR2/$rel_path"

    # Get union of entries in both directories
    local entries=$( ( [ -d "$p1" ] && ls -A "$p1"; [ -d "$p2" ] && ls -A "$p2" ) | sort -u )

    echo "$entries" | while IFS= read -r entry; do
        [ -z "$entry" ] && continue
        [ "$entry" == ".git" ] && continue

        local current_rel_path
        if [ -z "$rel_path" ]; then
            current_rel_path="$entry"
        else
            current_rel_path="$rel_path/$entry"
        fi

        local cp1="$DIR1/$current_rel_path"
        local cp2="$DIR2/$current_rel_path"

        if check_diff "$current_rel_path"; then
            echo -e "${indent}${GREEN}${entry}${NC}"
            if [ -d "$cp1" ]; then
                print_tree "$current_rel_path" "$indent  "
            fi
        else
            local diff_info=""
            if [ -f "$cp1" ] || [ -f "$cp2" ]; then
                diff_info=" $(count_diff_lines "$current_rel_path")"
            fi
            echo -e "${indent}${RED}${entry}${NC}${diff_info}"
            
            if [ -d "$cp1" ] || [ -d "$cp2" ]; then
                print_tree "$current_rel_path" "$indent  "
            fi
        fi
    done
}

echo "Comparing $DIR1 and $DIR2"
print_tree "" ""
