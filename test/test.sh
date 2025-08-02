#!/usr/bin/env bash
echo "========= Starting tests ========================================================"
#
# Setting GLOBALS
    testdir="$(dirname $(realpath "${BASH_SOURCE[0]}"))"
    DEVLDIR="${testdir%/*}" # /media/monika/HOME/OneDrive/Notes/Projekte/Development/BSSG
        export DEVLDIR
    ORIGDIR="/home/monika/test/BSSG" # /home/monika/test/BSSG
        export ORIGDIR
    DIFFDIR="$testdir/differ"
        export DIFFDIR
    VERBOSE=0
        export VERBOSE
    DRY=0
        export DRY
    ORIG_DURA_FILE="$HOME/bssg_duration.txt"
        export ORIG_DURA_FILE
    ERROR_OUTPUT=1
        export ERROR_OUTPUT
    LONG_ERROR_OUTPUT=1
        export LONG_ERROR_OUTPUT
    LOCAL_SERVER="socat"
        export LOCAL_SERVER
    SCNDS=0
        export SCNDS
    LOG_DIR="${testdir}/errors"
        export LOG_DIR
    LOG_FILE="${LOG_DIR}/errors.log"
        export LOG_FILE
    TEST_SCENARIOS=" work commit push deploy manual time "
        export TEST_SCENARIOS
    TEST_SCENARIO="work"
        export TEST_SCENARIO
    SETUP_COUNTER=0
        export SETUP_COUNTER
    temp_file="${LOG_DIR}/temp.log"
    declare -a configurations
    selected_configurations="0"
#
# Help function
    help() {
        echo "BSSG - Test Suite"
        echo "================="
        echo ""
        echo "Usage: $0 [options] [scenario]"
        echo ""
        echo "Global Options:"
        echo "  -c, --config <no>          Select configuration <no>; can be repeated"
        echo "  -C, --Config               show dialog to select configuration(s)"
        echo "  -l, --list                 list configurations"
        echo "  -d, --dry                  Don't execute commands, only print according to VERBOSE"
        echo "  -h, --help                 Show help"
        echo "  -v, --verbose              Increase verbosity by 1, initial it is 0"
        echo "  -vv                        Increase verbosity by 2, initial it is 0"
        echo "  ...                        "
        echo "  -vvvvv                     Increase verbosity by 5, initial it is 0"
        echo "  -s, --silent               set verbosity to 0"
        echo "  On multiple verbose and silent options: The latter wins."
        echo ""
        echo "Argument [scenario] - Default if not given is \"work\""
        echo "    has to be one of:$TEST_SCENARIOS"
        echo "    \"deploy contains \"push\", \"push\" contains \"commit\" and "
        echo "    \"commit\" contains \"work\" "
        echo "    \"manual\" and \"time\" are not in the hierarchy, not contained by any other"
        echo "    \"time\" can be used to show build times for orig and devl"
        echo "    With \"manual\" a single testcase (or more) temporarily can be marked for run"
        echo ""
        echo "tst will run with selected scenario for all selected configurations."
        echo "The default configuration is (0) DEFAULT. It stays selected when adding configurations"
        echo "with --config option. It can be unchoosen in the dialog called on --Config option."
        echo ""
    }
#
# :: Gibt die Höhe eines Zentiydialogs mit lines Einträgen zurück
  # :name: zenity_height
  # :type: function
  # :para: 1/number - Anzahl der Zeilen
  # :retu: Höhe des Zenitydialogs 
function zenity_height {
    # Min Height: 160, reicht für 2 Einträge, 
    # pro Eintrag mehr 25-26 zu Height hinzu
    # Die Höhe 160 wird auf jeden Fall angezeigt
    local zenity_version=$(zenity --version)
    local lines=$1
    local min_h=110
    local line_h=25
    local h
    if [[ ${zenity_version%%.*} == "4" ]]; then
      line_h=40
    fi
    (( h=min_h + (lines * line_h) ))
    echo $h
  }
#
# :: 
fill_configurations() {
    configurations=()
    configurations+=('DEFAULT- ')
    configurations+=('theme-THEME="glassmorphism"')
    configurations+=('timedate-TIMEZONE="GMT"; SHOW_TIMEZONE="true"; DATE_FORMAT="%A, on %d. %B %Y  %H:%M:%S"')
    configurations+=('postsperpage-POSTS_PER_PAGE=7')
    configurations+=('rssfull-RSS_ITEM_LIMIT=7; RSS_INCLUDE_FULL_CONTENT="true"; RSS_FILENAME="feed.xml"')
    configurations+=('no_archive-ENABLE_ARCHIVES=false')
    configurations+=('archive_all-ARCHIVES_LIST_ALL_POSTS=true')
    configurations+=('author-ENABLE_AUTHOR_PAGES=true; ENABLE_AUTHOR_RSS=true; SHOW_AUTHORS_MENU_THRESHOLD=1')
    configurations+=('slug_format-URL_SLUG_FORMAT="Year/Month/slug"')
    configurations+=('tag-rss-ENABLE_TAG_RSS="false"')
    configurations+=('language-SITE_LANG="de"')
    configurations+=('related_no-ENABLE_RELATED_POSTS=false')
    configurations+=('related_count-RELATED_POSTS_COUNT=5')
  }
fill_configurations
#
# :: 
show_configurations() {
    local line key value i nr
    for (( i=0; i<${#configurations[@]}; i++ )); do
        line="${configurations[i]}"
        key="${line%-*}"
        value="${line#*-}"
        nr="$(printf -- '%02d' $i)"
        key="$(printf -- '%-15s' $key)"
        echo  "($nr) $key: $value"
    done
  }
#
# ::
select_configurations() {
    local i line key value select dlg_entries cnt h choosen
    for (( i=0; i<${#configurations[@]}; i++ )); do
        line="${configurations[i]}"
        key="${line%-*}"
        value="${line#*-}"
        select=False
        if [[ $selected_configurations == "$i" || 
              $selected_configurations =~ ^"$i|" || 
              $selected_configurations =~ "|$i"$ || 
              $selected_configurations =~ "|$i|" ]]; then 
            select=True; 
        fi
        dlg_entries+=($select "$i" "$key" "$value" )
    done
    cnt=$(( ${#dlg_entries[@]} / 4 ))
    h=$(zenity_height $cnt)
    choosen=$(zenity --list --checklist  \
      --width=1000 --height=$h \
      --title="Configurations for consecutive suite runs" \
      --text="Select, under which configuration suite should be tested. \
        Each configuration change will be applied to clean default configuration." \
      --column="Doit" --column="Nr" --column="Script" --column="Beschreibung" "${dlg_entries[@]}")

    echo "$choosen"
  }
#
# Reading opts
    declare -a OTHER_ARGS # Array to hold arguments not related to --config
    while [[ $# -gt 0 ]]; do
        key="$1"
        case $key in
        -c|--config) 
            if [[ -z "$2" || ! "$2" =~ ^[0-9]+$ ]]; then 
                echo -e "${RED}Error: --config option requires a number argument.${NC}" >&1
                exit 1
            else 
                ____number="$2"
                while [[ $____number =~ ^0 ]]; do ____number=${____number#*0};  done
                selected_configurations+="|$____number"
            fi
            shift
            shift
            ;;
        -C|--Config) 
            selected_configurations="$(select_configurations)"
            shift
            ;;
        -d|--dry) 
            DRY=1
            shift
            ;;
        -h|--help)
            help
            exit 0
            ;;
        -l|--list) 
            show_configurations
            exit 0
            ;;
        -s|--silent) 
            VERBOSE=0
            shift
            ;;
        -v|--verbose) 
            if (( VERBOSE )); then ((VERBOSE++)); else VERBOSE=1; fi
            shift
            ;;
        -vv) 
            if (( VERBOSE )); then ((VERBOSE+=2)); else VERBOSE=2; fi
            shift
            ;;
        -vvv) 
            if (( VERBOSE )); then ((VERBOSE+=3)); else VERBOSE=3; fi
            shift
            ;;
        -vvvv) 
            if (( VERBOSE )); then ((VERBOSE+=4)); else VERBOSE=4; fi
            shift
            ;;
        -vvvvv) 
            if (( VERBOSE )); then ((VERBOSE+=5)); else VERBOSE=5; fi
            shift
            ;;
        *)    # unknown option or command
            if [[ $key == "-"* ]]; then
                help
                exit 0
            else
                OTHER_ARGS+=("$1") # save it in an array for later
                shift
            fi
            ;;
        esac
    done
    set -- "${OTHER_ARGS[@]}"
#
# Sources
    . ./test/scripts/_helpers.sh
    . ./test/scripts/check_environment.sh
#
# Reading args
    if [[ -n $1 ]]; then 
        if [[ "$TEST_SCENARIOS" == *" $1 "* ]]; then
            TEST_SCENARIO="$1"
        else
            error "Wrong TEST_SCENARIO: $1"
            out "" "Valid scenarios are:$TEST_SCENARIOS"
            exit
        fi
    else
        TEST_SCENARIO="work"
        out "" "Using TEST_SCENARIO: $TEST_SCENARIO"
    fi   
#
# Constants
    readonly _draft=1
    readonly _no_draft=0
    readonly _secondary=1
    readonly _no_secondary=0
    readonly _rebuild=1
    readonly _no_rebuild=0
    readonly _clean=1
    readonly _no_clean=0
        export _draft _no_draft _secondary _no_secondary _rebuild _no_rebuild _clean _no_clean
#
# :: returns (echos) 1 if para1 is greater or equal TEST_SCENARIO
do_run() {
    function scenario2int {
        local scenario="$1"
        local int_scenario=0

        case $scenario in
        work) 
            int_scenario=1
            ;;
        commit) 
            int_scenario=2
            ;;
        push) 
            int_scenario=3
            ;;
        deploy) 
            int_scenario=4
            ;;
        *)  
            ;;
        esac

        echo "$int_scenario"
      }
    local local_scenario=$(scenario2int "$1")
    local global_scenario=$(scenario2int "$TEST_SCENARIO")

    if((!local_scenario)); then
        if [[ "$1" == "$TEST_SCENARIO" ]]; then
            echo 1
        else
            echo 0
        fi
    elif((global_scenario>=local_scenario)); then
        echo 1
    else
        echo 0
    fi
  }
export -f do_run
#
# ::
setup_clean_environment() {
    if((!DRY)); then rm -rf $ORIGDIR/env; fi
    if((!DRY)); then rm -rf $DEVLDIR/env; fi
    if((!DRY)); then mkdir $ORIGDIR/env; fi
    if((!DRY)); then mkdir $DEVLDIR/env; fi
    ((SETUP_COUNTER++))
  }
# Structure
  # test_scenario : "work" "commit" "push" "deploy" "manual" "time"
  # "work" contained in "commit" contained in "push" contained in "deploy"
  # "manual" and "time" are extra.
  # With "manual" one test case can be marked temporarily during development.
  # Test cases marked with "time" should only call test command time_build.
  #
  # test_suite
  #     test_case
  #     ...
  #     test_case
  #         test_command call
  #         ...
  #         test_command call 
  # 
  # test_suite has two meanings:
  # - It contains all test_cases - in this meaning there exists only one
  # - It runs with specific configuration settings - those are many
  #
  # A test_case is some test command calls put together, e.g. building after 
  #    posting 
  # Each case has a scenario assigned - it will only run when the called 
  # scenario is equal or higher the own scenario
  # Test cases are realized as functions. If the name of the function begins 
  # with "case_" and is at directly at the beginning of a line, the test_case
  # will be called automatically (using eval) when tst is called.
  #
  # test_command (e.g. test_post) has two meanings
  # - the command definition in test files, e.g command_post.sh - only one
  # - the call of the command with arguments - those are many
  #
  # 
#
# :: Prints Header line for test outputs
print_output_header_line() {
    if [[ $TEST_SCENARIO == "time" ]]; then return; fi

    local scenario="scenario"
    local test_file="test_file.sh"
    local case="case name"
    out " nr stat" "$(header "command" 1)" "$BLACKBLACK$YellowYellow$BOLD"
    scenario="(------)"
    test_file="------------"
    case="---------"
    out "-----------" "$(header "--------" 1)" "$BLACKBLACK$YellowYellow$BOLD"
  }
#
# ::
change_config_file() {
    local settings="$1"
    local setting=""
    local key
    while [[ "${setting}" != "${settings}" ]]; do 
        setting=${settings%%; *}; 
        settings=${settings#*; }
        key=${setting%%=*};
        sed -i 's|'"$key"'=.*|'"$setting"'|' test/testinit/config.sh.local
        # cat test/testinit/config.sh.local | grep "${key}="
    done
  }
#
# ::
set_configuration() {
    local idx="$1"
    local line="${configurations[$idx]}"
    local key="${line%-*}"
    local value="${line#*-}"
    change_config_file "$value"
    if(($(du "$LOG_FILE" | awk '{printf $1}'))); then
        echo "configuration ($idx) $key: $value" >> "$LOG_FILE"
    else
        echo "configuration ($idx) $key: $value" > "$temp_file"
    fi
    local bg="$Wheat1"
    bg="$none"
    out " [CONFIG]" "$bg$BOLD$(fill "$idx $key" ' ') $NC" "$bg$BOLD"
  }
#
# ::
reset_configuration() {
    cp test/testinit/config.sh.local.original test/testinit/config.sh.local
    if(($(du "$LOG_FILE" | awk '{printf $1}'))); then
        if [[ -f "$temp_file" ]]; then
            cat "$LOG_FILE" >> "$temp_file"
            mv "$temp_file" "$LOG_FILE"
        fi
        echo "============= end of configuration ============================================"  >> "$LOG_FILE";
        echo ""  >> "$LOG_FILE";
        echo ""  >> "$LOG_FILE";
    else
        rm "$temp_file"
    fi
    echo ""
}
#
# :: Setting up for a full new run (clearing LOG_FILE)
begin_testing() {
    if((!DRY)); then rm -f  "$ORIG_DURA_FILE"; fi
    if((!DRY)); then touch  "$ORIG_DURA_FILE"; fi
    if((!DRY)); then rm -rf "$DIFFDIR"; fi
    if((!DRY)); then mkdir  "$DIFFDIR"; fi
    if((!DRY)); then rm -rf "$LOG_DIR"; fi
    if((!DRY)); then mkdir  "$LOG_DIR"; fi
    if((!DRY)); then rm -f  "$LOG_FILE"; fi
    if((!DRY)); then touch  "$LOG_FILE"; fi
    SETUP_COUNTER=0
    setup_clean_environment
    check_environment
  }
#
# :: End of all tests, printing LOG_FILE on errors
end_testing() {
    if(($(du "$LOG_FILE" | awk '{printf $1}'))); then
        cat "$LOG_FILE"
        touch "$LOG_DIR"
    else
        rm "$LOG_FILE"
        rmdir "$LOG_DIR"
    fi
    # Do not remove environment, so it can be reviewed after tests
  }
#
# :: run the suite
run_suite() {
    print_output_header_line
    for file in $(ls ./test/tests) ; do
        . ./test/tests/$file
        for command in `awk -F '(' '/^case_[[:alnum:]_]+*/ {print $1}' "./test/tests/$file"`; do
            eval $command
        done
    done
  }
#
# :: run
    LONG_ERROR_OUTPUT=0
    #ERROR_OUTPUT=0
    begin_testing
    cfgs="$selected_configurations"
    while [[ "${cfg}" != "${cfgs}" ]]; do cfg=${cfgs%%|*}; cfgs=${cfgs#*|}
        set_configuration "$cfg"
        run_suite
        reset_configuration
    done
    end_testing
#
