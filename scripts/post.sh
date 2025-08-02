#!/usr/bin/env bash
#
# BSSG - Post Creation Script
# Create and manage blog posts
#
# Developed by Stefano Marinelli (stefano@dragas.it)
# Project Homepage: https://bssg.dragas.net
#
# Globals used: 
# bssg.sh: VERBOSE VOPT IS_DRAFT BSSG_SCRIPT_DIR
# utils.sh: determine_editor generate_slug
# utils.sh:VI_FALLBACK VI_MESSAGE EDITOR
# config.sh: YELLOW RED GREEN NC
# config.sh: DRAFTS_DIR SRC_DIR REBUILD_AFTER_POST
# 
# Callstack: (--> source, --- call)
# ./bssg.sh
#     --> ./scripts/build/config_loader.sh
#         --> ./scripts/build/utils.sh
#         --> ./config.sh
#     --- ./scripts/post.sh
#         --- ./scripts/build/main.sh
#
# Calling main.sh one time with BSSG_SCRIPT_DIR and the other time using BASH_SOURCE[0]


if ((FFF)); then echo "!!!!!!!!!!!!!!!!!!!!!!!!!! $VERBOSE          post.sh: $0"; fi

set -e

if ! declare -F determine_editor > /dev/null; then
    echo "Error: 'determine_editor' function not found in '$0'. " >&2
    echo "       It should have been exported by 'utils.sh'." >&2
    echo "       'utils.sh' should have been (directly or indirectly) sourced by calling script." >&2
    exit 1
fi

determine_editor # sets VI_FALLBACK, VI_MESSAGE and EDITOR

# Function to display usage information
usage() {
    echo "Usage: $0 [options] | [draft_file]"
    echo ""
    echo "Creates a new post."
    echo ""
    echo "Interactive Mode (Default):"
    echo "  $0                 Start interactive post creation."
    echo "  $0 <draft_file>    Continue editing a draft file interactively."
    echo "  $0 -html           Start interactive post creation in HTML format."
    echo ""
    echo "Command-Line Mode:"
    echo "  Options:"
    echo "    -t <title>       Specify the post title (required)."
    echo "    -T <tags>        Specify comma-separated tags."
    echo "    -c <content>     Provide post content directly as a string."
    echo "    -f <file>        Read post content from the specified file."
    echo "    --stdin          Read post content from standard input."
    echo "    -s <slug>        Specify the slug (generated from title if omitted)."
    echo "    --html           Create the post in HTML format (default is Markdown)."
    echo "    -d, --draft      Save the post as a draft in '$DRAFTS_DIR'."
    echo "    --build          Force a site build after creating the post, even if REBUILD_AFTER_POST is false."
    echo ""
    echo "  Notes:"
    echo "    - Exactly one of -c, -f, or --stdin must be provided for content."
    echo "    - If using command-line mode, do not provide a draft_file argument."
    exit 1
}

# Function for writing the markup template to file $1
fill_post_markup_template() {
    local output_path="$1"
    local title="$2"
    local post_tags="$3"
    local display_date="$4"
    local slug="$5"
    local initial_content="$6"

    cat > "$output_path" << EOF
---
title: $title
date: $display_date
lastmod: $display_date
tags: 
slug: $slug
image:
image_caption:
description:
author_name:
author_email:
---

$initial_content
EOF
}

# Function for writing the html template to file $1
fill_post_html_template() {
    local output_path="$1"
    local title="$2"
    local post_tags="$3"
    local display_date="$4"
    local slug="$5"
    local initial_content="$6"

    cat > "$output_path" << EOF
<!DOCTYPE html>
<html>
<head>
    <title>$title</title>
    <meta name="tags" content="">
    <meta name="date" content="$display_date">
    <meta name="lastmod" content="$display_date">
    <meta name="slug" content="$slug">
    <meta name="author_name" content="">
    <meta name="author_email" content="">
</head>
<body>
    <h1>$title</h1>
    $initial_content
</body>
</html>
EOF
}

# Function for interactive post creation
interactive_post() {
    local html_mode=false
    local draft_mode=false
    local draft_file=""

    # Parse arguments for interactive mode
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -html|--html)
                html_mode=true
                shift
                ;;
            -d|--draft)
                draft_mode=true # Though handled globally now, keep for potential future interactive use
                shift
                ;;
            *)
                # Assume it's a draft file if it exists
                if [ -f "$1" ] && [[ "$1" == *"$DRAFTS_DIR"* ]]; then
                    draft_file="$1"
                elif [ -n "$1" ]; then
                     echo -e "${YELLOW}Warning: Argument '$1' ignored in interactive mode unless it's an existing draft file.${NC}"
                fi
                shift
                ;;
        esac
    done

    # Create drafts directory if it doesn't exist
    mkdir -p "$DRAFTS_DIR"

    # If a draft file is specified, edit it
    if [ -n "$draft_file" ]; then
        if ((VERBOSE)); then echo "Editing existing draft: $draft_file"; fi
        edit_file "$draft_file"
        exit 0
    fi

    # Get post title
    local title
    echo $VOPT "${YELLOW}Enter post title:${NC}";
    read -r title

    if [ -z "$title" ]; then
        echo -e "${RED}Error: Title cannot be empty${NC}"
        exit 1
    fi

    # Generate slug
    local slug
    slug=$(generate_slug "$title")

    # Get current date
    local date_now
    date_now=$(date +%Y-%m-%d-%H-%M-%S) # Used for filename timestamp if needed

    # Format date for display and metadata (keeping time with timezone)
    local display_date
    display_date=$(date "+%Y-%m-%d %H:%M:%S %z")

    # Create filename - use date without time for filename to keep it cleaner
    local filename_base
    filename_base="$(echo "$date_now" | cut -d'-' -f1-3)-$slug"

    local filename
    if [ "$html_mode" = true ]; then
        filename="$filename_base.html"
    else
        filename="$filename_base.md"
    fi

    local output_path
    # Draft mode for interactive is less common, but possible
    # The main script logic handles the -d/--draft flag positioning
    if [ "$IS_DRAFT" = true ]; then
        output_path="$DRAFTS_DIR/$filename"
        if ((VERBOSE)); then echo "Saving as draft: $output_path"; fi
    else
        output_path="$SRC_DIR/$filename"
        if ((VERBOSE)); then echo "Saving post: $output_path"; fi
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
        fill_post_html_template "$output_path" "$title" "" "$display_date" "$slug" "$initial_content"
    else
        local initial_content="Your content here..."
        if [ "$VI_FALLBACK" = true ]; then
            # Assign the message directly
            initial_content="$VI_MESSAGE"
        fi
        fill_post_markup_template "$output_path" "$title" "" "$display_date" "$slug" "$initial_content"
    fi

    # Open in editor
    edit_file "$output_path"

    # Build site if not a draft and REBUILD_AFTER_POST is true
    if [ "$IS_DRAFT" = false ] && [ "$REBUILD_AFTER_POST" = true ]; then
        if ((VERBOSE)); then echo "Building the site (REBUILD_AFTER_POST=true)..."; fi
        if ! "$BSSG_SCRIPT_DIR/scripts/build/main.sh"; then
            echo -e "${RED}Error: Failed to build the site after creating the post.${NC}" >&2
            # Consider if we should exit here or just warn
            exit 1 # Exit on build failure after interactive post
        fi
        if ((VERBOSE)); then echo -e "${GREEN}Post '$title' created successfully and site rebuilt.${NC}"; fi
    elif [ "$IS_DRAFT" = false ]; then
        if ((VERBOSE)); then echo -e "${GREEN}Post '$title' created successfully. Rebuild skipped (REBUILD_AFTER_POST=false).${NC}"; fi
    else
        if ((VERBOSE)); then echo -e "${GREEN}Draft '$title' saved successfully in interactive mode.${NC}"; fi # Message for draft saving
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
    if [ "$?" -ne 0 ]; then
       echo -e "${RED}Error: Editor '$EDITOR' failed or exited with non-zero status while editing '$file'.${NC}" >&2
       # Decide if this should be a fatal error. Usually yes.
       exit 1
    fi

    # Check if the file is empty or contains only whitespace after editing
    # This can happen if the user quits the editor without saving or saves an empty file
    if [ ! -s "$file" ] || ! grep -q '[^[:space:]]' "$file"; then
        echo -e "${YELLOW}Warning: File '$file' appears empty or contains only whitespace after editing.${NC}" >&2
        # Ask the user if they want to keep the empty file or delete it?
        # For now, we'll keep it, but this could be enhanced.
    fi

    if((VERBOSE)); then echo -e "${GREEN}File editing session finished for: $file${NC}"; fi
}

# --- Main Script Logic ---

# Define non exported variables for command-line arguments
POST_TITLE=""
POST_TAGS=""
POST_CONTENT=""
CONTENT_FILE=""
USE_STDIN=false
POST_SLUG=""
HTML_MODE=false
IS_DRAFT=false
INTERACTIVE_MODE=true # Assume interactive unless command-line args are found
DRAFT_FILE_ARG="" # To capture potential draft file argument
FORCE_BUILD=false # Flag to force build via command line

# Simple argument parsing loop (more portable than getopts for long options)
while [[ $# -gt 0 ]]; do
    case "$1" in
        -t)
            POST_TITLE="$2"
            INTERACTIVE_MODE=false
            shift 2
            ;;
        -T)
            POST_TAGS="$2"
            INTERACTIVE_MODE=false
            shift 2
            ;;
        -c)
            POST_CONTENT="$2"
            INTERACTIVE_MODE=false
            shift 2
            ;;
        -f)
            CONTENT_FILE="$2"
            INTERACTIVE_MODE=false
            shift 2
            ;;
        --stdin)
            USE_STDIN=true
            INTERACTIVE_MODE=false
            shift 1
            ;;
        -s)
            POST_SLUG="$2"
            INTERACTIVE_MODE=false
            shift 2
            ;;
        -d|--draft)
            IS_DRAFT=true
            # Don't set interactive_mode=false here, draft can be used with interactive
            shift 1
            ;;
        -html|--html)
            HTML_MODE=true
            # Don't set interactive_mode=false here, html can be used with interactive
            shift 1
            ;;
        -h|--help)
            usage
            ;;
        --build)
            FORCE_BUILD=true
            INTERACTIVE_MODE=false # Implies command-line mode
            shift 1
            ;;
        *)
            # If it's not an option, assume it could be a draft file for interactive mode
            # Check if it looks like an option first
            if [[ "$1" == -* ]]; then
                 echo -e "${RED}Error: Unknown option '$1'${NC}" >&2
                 usage
            fi
             # Check if it's a file that exists (could be a draft)
             if [ -f "$1" ]; then
                 DRAFT_FILE_ARG="$1"
                 # If a draft file is given, it implies interactive mode or editing an existing draft.
                 # Let the interactive_post function handle it.
                 INTERACTIVE_MODE=true
             else
                 # It's not a file and not an option we recognize in non-interactive mode
                 if [ "$INTERACTIVE_MODE" = false ]; then
                    echo -e "${RED}Error: Unexpected argument '$1' in command-line mode.${NC}" >&2
                    usage
                 fi
                 # If still in potential interactive mode, let interactive_post decide later
             fi
            shift 1
            ;;
    esac
done

# --- Execute based on mode ---

if [ "$INTERACTIVE_MODE" = true ]; then
    # Pass relevant flags and potential draft file to interactive mode
    interactive_args=()
    if [ "$HTML_MODE" = true ]; then interactive_args+=("--html"); fi
    # IS_DRAFT is handled globally, no need to pass -d
    if [ -n "$DRAFT_FILE_ARG" ]; then interactive_args+=("$DRAFT_FILE_ARG"); fi

    if ((VERBOSE)); then echo "Starting interactive post creation..."; fi
    interactive_post "${interactive_args[@]}"
else
    # --- Non-Interactive (Command-Line) Mode ---
    if ((VERBOSE)); then echo "Running in command-line mode..."; fi

    # Validate arguments
    if [ -z "$POST_TITLE" ]; then
        echo -e "${RED}Error: Title (-t) is required for command-line posting.${NC}" >&2
        usage
    fi

    content_sources=0
    if [ -n "$POST_CONTENT" ]; then content_sources=$((content_sources + 1)); fi
    if [ -n "$CONTENT_FILE" ]; then content_sources=$((content_sources + 1)); fi
    if [ "$USE_STDIN" = true ]; then content_sources=$((content_sources + 1)); fi

    if [ "$content_sources" -ne 1 ]; then
        echo -e "${RED}Error: Exactly one content source (-c, -f, or --stdin) must be provided.${NC}" >&2
        usage
    fi

    # Read content
    if [ -n "$CONTENT_FILE" ]; then
        if [ ! -f "$CONTENT_FILE" ]; then
            echo -e "${RED}Error: Content file '$CONTENT_FILE' not found.${NC}" >&2
            exit 1
        fi
        POST_CONTENT=$(cat "$CONTENT_FILE")
    elif [ "$USE_STDIN" = true ]; then
        echo "Reading content from stdin..."
        POST_CONTENT=$(cat)
    # else content is already in $POST_CONTENT from -c
    fi

    # Get date and slug
    date_now=$(date +%Y-%m-%d-%H-%M-%S)
    display_date=$(date "+%Y-%m-%d %H:%M:%S %z")
    if [ -z "$POST_SLUG" ]; then
        POST_SLUG=$(generate_slug "$POST_TITLE")
    fi

    # Determine filename and path
    filename_base="$(echo "$date_now" | cut -d'-' -f1-3)-$POST_SLUG"
    file_ext=".md"
    if [ "$HTML_MODE" = true ]; then
        file_ext=".html"
    fi
    filename="$filename_base$file_ext"

    output_dir="$SRC_DIR"
    if [ "$IS_DRAFT" = true ]; then
        output_dir="$DRAFTS_DIR"
        mkdir -p "$output_dir" # Ensure draft dir exists
    fi
    output_path="$output_dir/$filename"

    # Check if file already exists
    if [ -f "$output_path" ]; then
        echo -e "${RED}Error: File '$output_path' already exists.${NC}" >&2
        exit 1
    fi

    if ((VERBOSE)); then echo "Creating post: $output_path"; fi

    # Create post file content
    if [ "$HTML_MODE" = true ]; then
        fill_post_html_template "$output_path" "$POST_TITLE" "$POST_TAGS" "$display_date" "$POST_SLUG" "$POST_CONTENT"
    else
        fill_post_markup_template "$output_path" "$POST_TITLE" "$POST_TAGS" "$display_date" "$POST_SLUG" "$POST_CONTENT"
    fi

    if ((VERBOSE)); then echo -e "${GREEN}Successfully created post: $output_path${NC}"; fi

    # Build site if not a draft and (REBUILD_AFTER_POST is true OR --build flag is set)
    if [ "$IS_DRAFT" = false ] && { [ "$REBUILD_AFTER_POST" = true ] || [ "$FORCE_BUILD" = true ]; }; then
        if ((VERBOSE)); then echo "Building the site (REBUILD_AFTER_POST=$REBUILD_AFTER_POST, FORCE_BUILD=$FORCE_BUILD)..."; fi
        # Assuming bssg.sh is in the parent directory of scripts/
        BSSG_SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." &> /dev/null && pwd )"
        if ! "$BSSG_SCRIPT_DIR/scripts/build/main.sh"; then
            echo -e "${RED}Error: Failed to build the site after creating the post.${NC}" >&2
            # Exit non-zero on build failure after command-line post
            exit 1
        fi
        if ((VERBOSE)); then echo -e "${GREEN}Site rebuilt successfully.${NC}"; fi
    elif [ "$IS_DRAFT" = false ] && [ "$REBUILD_AFTER_POST" = false ] && [ "$FORCE_BUILD" = false ]; then
         if ((VERBOSE)); then echo -e "${YELLOW}Rebuild skipped (REBUILD_AFTER_POST=false and --build not specified).${NC}"; fi
    else
         if ((VERBOSE)); then echo -e "${GREEN}Draft saved successfully.${NC}"; fi
    fi

fi

exit 0
