#!/usr/bin/env bash
#
# BSSG - Page Creation Script
# Create and manage static pages
#
# Developed by Stefano Marinelli (stefano@dragas.it)
# Project Homepage: https://bssg.dragas.net
#
# Globals used: 
# bssg.sh: VERBOSE VOPT IS_DRAFT
# utils.sh: determine_editor generate_slug
# utils.sh:VI_FALLBACK VI_MESSAGE EDITOR
# config.sh: YELLOW RED GREEN NC
# config.sh: DRAFTS_DIR PAGES_DIR
# 
# Callstack: (--> source, --- call)
# ./bssg.sh
#     --> ./scripts/build/config_loader.sh
#         --> ./scripts/build/utils.sh
#         --> ./config.sh
#     --- ./scripts/page.sh
#         --- ./scripts/build/main.sh
#
# Calling main.sh with directly with ./scripts/build/main.sh not using BSSG_SCRIPT_DIR, BASH_SOURCE[0] or $0

if ((FFF)); then echo "!!!!!!!!!!!!!!!!!!!!!!!!!! $VERBOSE          page.sh: $0"; fi

set -e

if ! declare -F determine_editor > /dev/null; then
    echo "Error: 'determine_editor' function not found in '$0'. " >&2
    echo "       It should have been exported by 'utils.sh'." >&2
    echo "       'utils.sh' should have been (directly or indirectly) sourced by calling script." >&2
    exit 1
fi

determine_editor # sets VI_FALLBACK, VI_MESSAGE and EDITOR

# Function for writing the markup template to file $1
fill_page_markup_template() {
    local output_path="$1"
    local title="$2"
    local date="$3"
    local slug="$4"
    local secondary_mode="$5"
    local initial_content="$6"

    cat > "$output_path" << EOF
---
title: $title
date: $date
lastmod: $date
slug: $slug
secondary: $([ "$secondary_mode" = true ] && echo "true" || echo "false")
---

$initial_content
EOF
}

# Function for writing the html template to file $1
fill_page_html_template() {
    output_path="$1"
    title="$2"
    date="$3"
    slug="$4"
    secondary_mode="$5"
    initial_content="$6"

    cat > "$output_path" << EOF
<!DOCTYPE html>
<html>
<head>
    <title>$title</title>
    <meta name="date" content="$date">
    <meta name="lastmod" content="$date">
    <meta name="slug" content="$slug">
    <meta name="secondary" content="$([ "$secondary_mode" = true ] && echo "true" || echo "false")">
</head>
<body>
    <h1>$title</h1>
    $initial_content
</body>
</html>
EOF
}

# Function to create a new page
create_page() {
    local html_mode=false
    local draft_mode=false
    local secondary_mode=false
    local draft_file=""
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -html|--html)
                html_mode=true
                shift
                ;;
            -d|--draft)
                draft_mode=true
                shift
                ;;
            -s|--secondary)
                secondary_mode=true
                shift
                ;;
            *)
                if [ -f "$1" ]; then
                    draft_file="$1"
                fi
                shift
                ;;
        esac
    done
    
    # Create drafts directory if it doesn't exist
    mkdir -p "$DRAFTS_DIR/pages"
    
    # Create pages directory if it doesn't exist
    mkdir -p "$PAGES_DIR"
    
    # If a draft file is specified, edit it
    if [ -n "$draft_file" ]; then
        # Check if file exists
        if [ ! -f "$draft_file" ]; then
            echo -e "${RED}Error: Draft file '$draft_file' not found${NC}"
            exit 1
        fi
        
        edit_file "$draft_file"
        exit 0
    fi

    local title
    # Get page title
    echo $VOPT "${YELLOW}Enter page title:${NC}"
    read -r title
    
    if [ -z "$title" ]; then
        echo -e "${RED}Error: Title cannot be empty${NC}"
        exit 1
    fi

    # Generate slug
    local slug
    slug=$(generate_slug "$title")
    
    # Get current date
    local date
    date=$(date +"%Y-%m-%d %H:%M:%S %z")
    
    # Create filename
    local filename="$slug"
    
    if [ "$html_mode" = true ]; then
        filename="$filename.html"
    else
        filename="$filename.md"
    fi
    
    local output_path
    if [ "$draft_mode" = true ]; then
        output_path="$DRAFTS_DIR/pages/$filename"
    else
        output_path="$PAGES_DIR/$filename"
    fi
    
    # Check if file already exists
    if [ -f "$output_path" ]; then
        echo -e "${RED}Error: File '$output_path' already exists${NC}"
        exit 1
    fi
    
    # Create template based on format
    if [ "$html_mode" = true ]; then
        local initial_content="<p>Your content here...</p>"
        if [ "$VI_FALLBACK" = true ]; then
             # Embed the message directly within pre tags
            initial_content="<pre>${VI_MESSAGE}</pre>"
        fi
        fill_page_html_template "$output_path" "$title" "$date" "$slug" "$secondary_mode" "$initial_content"
    else
        local initial_content="Your content here..."
        if [ "$VI_FALLBACK" = true ]; then
            # Assign the message directly
            initial_content="$VI_MESSAGE"
        fi
        fill_page_markup_template "$output_path" "$title" "$date" "$slug" "$secondary_mode" "$initial_content"
    fi
    
    # Open in editor
    edit_file "$output_path"
    
    # Build site if not a draft
    if [ "$draft_mode" = false ]; then
        if ((VERBOSE)); then echo "New page created. Performing full site rebuild (clean + force)..."; fi
        if ! ./scripts/build/main.sh --clean-output --force-rebuild; then
            echo -e "${RED}Error: Failed to build the site after creating the page.${NC}"
            exit 1
        fi
        if ((VERBOSE)); then echo -e "${GREEN}Page '$title' created successfully and site rebuilt.${NC}"; fi
    else
        if ((VERBOSE)); then echo -e "${GREEN}Draft page '$title' saved successfully.${NC}"; fi
    fi
}

# Function to edit a file
edit_file() {
    local file="$1"
 
    if ((VERBOSE)); then 
        $EDITOR "$file"
    else
        $EDITOR "$file" &>/dev/null
    fi
    
    if [ "$?" -eq 0 ]; then
        if ((VERBOSE)); then echo -e "${GREEN}File saved: $file${NC}"; fi
    else
        echo -e "${RED}Error: Failed to edit file${NC}"
        exit 1
    fi
}

# Run the create page function
create_page "$@" 
