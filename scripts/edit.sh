#!/usr/bin/env bash
#
# BSSG - Post Edit Script
# Edit existing blog posts
#
# Developed by Stefano Marinelli (stefano@dragas.it)
# Project Homepage: https://bssg.dragas.net
#
# Globals used: 
# bssg.sh: VERBOSE VOPT
# utils.sh: determine_editor generate_slug
# utils.sh:VI_FALLBACK VI_MESSAGE EDITOR
# config.sh: YELLOW RED GREEN NC
# config.sh: DRAFTS_DIR SRC_DIR PAGES_DIR REBUILD_AFTER_EDIT
# 
# Callstack: (--> source, --- call)
# ./bssg.sh
#     --> ./scripts/build/config_loader.sh
#         --> ./scripts/build/utils.sh
#         --> ./config.sh
#     --- ./scripts/edit.sh
#         --- ./scripts/build/main.sh
#
# Calling main.sh with directly with ./scripts/build/main.sh not using BSSG_SCRIPT_DIR, BASH_SOURCE[0] or $0

if ((FFF)); then echo "!!!!!!!!!!!!!!!!!!!!!!!!!! $VERBOSE          edit.sh: $0"; fi

set -e

if ! declare -F determine_editor > /dev/null; then
    echo "Error: 'determine_editor' function not found in '$0'. " >&2
    echo "       It should have been exported by 'utils.sh'." >&2
    echo "       'utils.sh' should have been (directly or indirectly) sourced by calling script." >&2
    exit 1
fi

determine_editor # sets VI_FALLBACK, VI_MESSAGE and EDITOR

# Check OS type for sed compatibility
sed_inplace_arg=""
sed_requires_backup_cleanup=false
if [[ "$(uname)" == "Linux" ]]; then
    sed_inplace_arg="-i" # GNU sed: -i without arg
else
    # BSD sed: -i with extension immediately following
    sed_inplace_arg="-i.bak"
    sed_requires_backup_cleanup=true
fi


# Function to edit a post
edit_post() {
    local rename_mode=false
    local post_file=""
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -n|--new-name)
                rename_mode=true
                shift
                ;;
            *)
                post_file="$1"
                shift
                ;;
        esac
    done
    
    # Check if post file is provided
    if [ -z "$post_file" ]; then
        echo -e "${RED}Error: No post file specified${NC}"
        echo -e "Usage: $0 [-n|--new-name] <post_file>"
        exit 1
    fi
    
    # Check if file exists
    if [ ! -f "$post_file" ]; then
        echo -e "${RED}Error: Post file '$post_file' not found${NC}"
        exit 1
    fi
    
    # Store the original filename
    local original_file="$post_file"
    
    # Update lastmod timestamp before editing
    local current_datetime
    current_datetime=$(date +"%Y-%m-%d %H:%M:%S %z")
    
    if ((VERBOSE)); then echo -e "${YELLOW}Updating lastmod timestamp to $current_datetime...${NC}"; fi
    
    # Determine file type based on extension
    file_ext="${post_file##*.}"

    # Use sed to update the lastmod line/meta tag based on file type
    case "$file_ext" in
        md)
            # Check if lastmod line exists before trying to replace it
            if grep -q "^lastmod:" "$post_file"; then
                sed "$sed_inplace_arg" "s/^lastmod:.*/lastmod: $current_datetime/" "$post_file" && \
                if [ "$sed_requires_backup_cleanup" = true ]; then rm -f "$post_file.bak"; fi
            else
                if ((VERBOSE)); then echo "DEBUG: lastmod line not found in $post_file, skipping update." >&2; fi # Debug
            fi
            ;;
        html)
            # Check if lastmod meta tag exists before trying to replace it
            if grep -q '<meta name="lastmod"' "$post_file"; then
                sed "$sed_inplace_arg" "s|<meta name=\"lastmod\" content=\".*\"\>|<meta name=\"lastmod\" content=\"$current_datetime\"\>|" "$post_file" && \
                if [ "$sed_requires_backup_cleanup" = true ]; then rm -f "$post_file.bak"; fi
            else
                if ((VERBOSE)); then echo "DEBUG: lastmod meta tag not found in $post_file, skipping update." >&2; fi # Debug
            fi
            ;;
        *)
            if ((VERBOSE)); then echo -e "${YELLOW}Warning: Unknown file type for '$post_file'. Cannot automatically update lastmod.${NC}"; fi
            ;;
    esac
    
    # If vi is the fallback, show the easter egg message and wait for user
    if [ "$VI_FALLBACK" = true ]; then
        echo $VOPT "${YELLOW}${VI_MESSAGE}${NC}"
        read -p "Press Enter to open the file in vi..." </dev/tty
    fi
    
    # Edit the 
    if ((VERBOSE)); then 
        $EDITOR "$post_file"
    else
        $EDITOR "$post_file" &>/dev/null
    fi
    
    if [ "$?" -ne 0 ]; then
        echo -e "${RED}Error: Failed to edit file${NC}"
        exit 1
    fi
    
    # If rename mode is enabled, rename the file based on new title
    if [ "$rename_mode" = true ]; then
        local new_title=""
        local new_date=""
        
        # Extract title and date based on file extension
        if [[ "$post_file" == *.md ]]; then
            new_title=$(grep -m 1 "^title:" "$post_file" | cut -d ':' -f 2- | sed 's/^ *//' | tr -d \'\"\')
            new_date=$(grep -m 1 "^date:" "$post_file" | cut -d ':' -f 2- | sed 's/^ *//')
        elif [[ "$post_file" == *.html ]]; then
            new_title=$(grep -m 1 "<title>" "$post_file" | sed -e 's/<title>//' -e 's/<\/title>//' | sed 's/^ *//' | tr -d \'\"\')
            new_date=$(grep -m 1 'content="[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}"' "$post_file" | sed 's/.*content="\([0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}\)".*/\1/')
        fi
        
        # If no date found, use current date
        if [ -z "$new_date" ]; then
            new_date=$(date +"%Y-%m-%d")
        else
            # Extract only the date portion (YYYY-MM-DD) from the date field
            # This handles cases where the date field contains time and timezone
            new_date=$(echo "$new_date" | sed 's/^\([0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}\).*/\1/')
        fi
        
        # If title found, rename the file
        if [ -n "$new_title" ]; then
            local new_slug
            new_slug=$(generate_slug "$new_title")
            
            local extension="${post_file##*.}"
            local new_filename="$new_date-$new_slug.$extension"
            
            # Determine the directory path based on the original file location
            local dir_path
            local original_dir
            original_dir=$(dirname "$post_file")

            # Normalize paths for comparison (remove trailing slashes if any)
            local src_dir_norm=${SRC_DIR%/}
            local drafts_dir_norm=${DRAFTS_DIR%/}
            local pages_dir_norm=${PAGES_DIR%/}
            local drafts_pages_dir_norm=${DRAFTS_DIR%/}/pages
            original_dir_norm=${original_dir%/}

            # Check against normalized paths
            if [[ "$original_dir_norm" == "$src_dir_norm" ]]; then
                dir_path="$SRC_DIR"
            elif [[ "$original_dir_norm" == "$drafts_dir_norm" ]]; then
                dir_path="$DRAFTS_DIR"
            elif [[ "$original_dir_norm" == "$pages_dir_norm" ]]; then
                dir_path="$PAGES_DIR"
            elif [[ "$original_dir_norm" == "$drafts_pages_dir_norm" ]]; then
                dir_path="$DRAFTS_DIR/pages"
            else
                # If not in a standard directory, use the original directory
                dir_path="$original_dir"
            fi
            
            local new_path="$dir_path/$new_filename"
            
            # Rename the file
            if [ "$new_path" != "$post_file" ]; then
                mv "$post_file" "$new_path"
                if ((VERBOSE)); then echo -e "${GREEN}Renamed to: $new_path${NC}"; fi
                post_file="$new_path"
            fi
        else
            if ((VERBOSE)); then echo -e "${YELLOW}Could not extract title from file, not renaming.${NC}"; fi
        fi
    fi
    
    if ((VERBOSE)); then echo -e "${GREEN}File saved: $post_file${NC}"; fi
    
    # Build site if REBUILD_AFTER_EDIT is true
    if [ "$REBUILD_AFTER_EDIT" = true ]; then
        if ((VERBOSE)); then echo "Rebuilding the site (REBUILD_AFTER_EDIT=true)..."; fi
        if ! scripts/build/main.sh; then
            echo -e "${RED}Error: Failed to rebuild the site after editing the post.${NC}"
            # Consider exiting or just warning
            exit 1
        fi
        if ((VERBOSE)); then echo -e "${GREEN}Site rebuilt successfully.${NC}"; fi
    else
        if ((VERBOSE)); then echo -e "${YELLOW}Rebuild skipped (REBUILD_AFTER_EDIT=false).${NC}"; fi
    fi
}

# Run the edit post function
edit_post "$@" 
