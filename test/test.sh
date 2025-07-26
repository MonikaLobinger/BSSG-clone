#!/usr/bin/env bash
echo "========= Starting testsuite ===================================================="
#
# Setting GLOBALS
    testdir="$(dirname $(realpath "${BASH_SOURCE[0]}"))"
    devldir="${testdir%/*}" # /media/monika/HOME/OneDrive/Notes/Projekte/Development/BSSG
        export devldir
    origdir="/home/monika/test/BSSG" # /home/monika/test/BSSG
        export origdir
    outputdir="$testdir/output"
        export outputdir
    VERBOSE=0
        export VERBOSE
#
# Help function
    help() {
        echo "BSSG - Test Suite"
        echo "================="
        echo ""
        echo "Usage: $0 [options]"
        echo ""
        echo "Global Options:"
        echo "  -h, --help                 Show help"
        echo "  -v, --verbose              Increase verbosity by 1, initial it is 0"
        echo "  -vv                        Increase verbosity by 2, initial it is 0"
        echo "  -s, --silent               set verbosity to 0"
        echo ""
        echo "  On multible verbose and silent options: The latter wins."
        echo ""
    }
#
# Reading opts
    declare -a OTHER_ARGS # Array to hold arguments not related to --config
    while [[ $# -gt 0 ]]; do
        key="$1"
        case $key in
        -s|--silent) 
            VERBOSE=0
            shift # past argument
            ;;
        -v|--verbose) 
            if (( VERBOSE )); then ((VERBOSE++)); else VERBOSE=1; fi
            shift # past argument
            ;;
        -vv) 
            if (( VERBOSE )); then ((VERBOSE+=2)); else VERBOSE=2; fi
            shift # past argument
            ;;
        -vvv) 
            if (( VERBOSE )); then ((VERBOSE+=3)); else VERBOSE=3; fi
            shift # past argument
            ;;
        -vvvv) 
            if (( VERBOSE )); then ((VERBOSE+=4)); else VERBOSE=4; fi
            shift # past argument
            ;;
        -vvvvv) 
            if (( VERBOSE )); then ((VERBOSE+=5)); else VERBOSE=5; fi
            shift # past argument
            ;;
        -h|--help)
            help
            exit 0
            ;;
        *)    # unknown option or command
            OTHER_ARGS+=("$1") # save it in an array for later
            shift # past argument
            ;;
        esac
    done
    set -- "${OTHER_ARGS[@]}"
#
# Sources
    . ./test/scripts/_helpers.sh
    . ./test/scripts/check_environment.sh
    . ./test/scripts/check_site.sh
    . ./test/scripts/setup_site.sh
#
# Test Settings
    initial_site_files="config.sh.local"
    initial_site_files+=" templates/header.html"
    initial_site_files+=" templates/footer.html"
# Setting up orig
    rm -rf $origdir/env
    rm -rf $devldir/env
    mkdir $origdir/env
    mkdir $devldir/env
    check_environment
    setup_site "testblog" "$initial_site_files"
    check_environment
    check_site "testblog"
# Tests
    orig_dura=""
    orig_dura_file="$HOME/bssg_duration.txt"
    rm -f $orig_dura_file
    touch $orig_dura_file
## post 1. post
    out "[TEST]" "post 1. post" "$RED$YellowYellow$BOLD"
    push "$origdir"
    ./bssg.sh --config "$origdir/env/testblog/config.sh.local" post \
        -t "My first Post" \
        -c "My first content" >&/dev/null
    pop

    push "$devldir"
    ./bssg.sh --config "$devldir/env/testblog/config.sh.local" --silent post \
        -t "My first Post" \
        -c "My first content"
    pop
    vout " BSSG" "Created post" "$BLUE"

    check_site "testblog"
    
## rebuild 1 post
    out "[TEST]" "rebuild 1 post" "$RED$YellowYellow$BOLD"
    push "$origdir"
    ./bssg.sh --config "./env/testblog/config.sh.local" build --clean-output --force-rebuild > /dev/null 2>&1
    echo -n "$(mark " orig")"
    read orig_dura < "$orig_dura_file"
    echo -e "${GREEN}$orig_dura${NC}"
    pop

    push "$devldir"
    echo -n "$(mark " devl")"
    ./bssg.sh --config "./env/testblog/config.sh.local" --silent build --clean-output --force-rebuild
    pop
    vout " BSSG" "Rebuilt" "$BLUE"

    check_site "testblog"

## post 2. post
    out "[TEST]" "post 2. post" "$RED$YellowYellow$BOLD"
    push "$origdir"
    ./bssg.sh --config "$origdir/env/testblog/config.sh.local" post \
        -t "My second Post" \
        -c "My second content" >&/dev/null
    pop

    push "$devldir"
    ./bssg.sh --config "$devldir/env/testblog/config.sh.local" --silent post \
        -t "My second Post" \
        -c "My second content"
    pop
    vout " BSSG" "Created post" "$BLUE"

    check_site "testblog"

## rebuild 2 posts
    out "[TEST]" "rebuild 2 posts" "$RED$YellowYellow$BOLD"
    push "$origdir"
    ./bssg.sh --config "./env/testblog/config.sh.local" build --clean-output --force-rebuild > /dev/null 2>&1
    echo -n "$(mark " orig")"
    read orig_dura < "$orig_dura_file"
    echo -e "${GREEN}$orig_dura${NC}"
    pop

    push "$devldir"
    echo -n "$(mark " devl")"
    ./bssg.sh --config "./env/testblog/config.sh.local" --silent build --clean-output --force-rebuild
    pop
    vout " BSSG" "Rebuilt" "$BLUE"

    check_site "testblog"

## rebuild 32 posts
    cp -r ./test/prefabricated/src/* "$origdir"/env/testblog/src
    cp -r ./test/prefabricated/src/* "$devldir"/env/testblog/src
    out "[TEST]" "rebuild 32 posts" "$RED$YellowYellow$BOLD"
    push "$origdir"
    ./bssg.sh --config "./env/testblog/config.sh.local" build --clean-output --force-rebuild > /dev/null 2>&1
    echo -n "$(mark " orig")"
    read orig_dura < "$orig_dura_file"
    echo -e "${GREEN}$orig_dura${NC}"
    pop

    push "$devldir"
    echo -n "$(mark " devl")"
    ./bssg.sh --config "./env/testblog/config.sh.local" --silent build --clean-output --force-rebuild
    pop
    vout " BSSG" "Rebuilt" "$BLUE"

    check_site "testblog"

#

