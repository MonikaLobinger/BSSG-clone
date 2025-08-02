#!/usr/bin/env bash
if (( ! command_build_sourced )); then
command_build_sourced=1
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading test_build.sh ================================================="
# :: 
build() {
    start_function "$FUNCNAME $1 $1 $3 $4"
    local site="$1"
    local force_rebuild=$2
    local clean_output=$3
    local show_dur=$4
    local status=0

    local orig_dura=""
    local rebuild=""
    local clean=""

    if((force_rebuild)); then rebuild="--force-rebuild"; fi
    if((clean_output));  then clean="--clean-output";fi

    push "$ORIGDIR"
        command "./bssg.sh --config ./env/$site/config.sh.local build $rebuild $clean &>/dev/null"
    if((!DRY)); then ./bssg.sh --config "./env/$site/config.sh.local" build $rebuild $clean &>/dev/null; fi
    if ((show_dur)); then
        echo -n "$(mark " orig")"
        read orig_dura < "$ORIG_DURA_FILE"
        echo -e "${GREEN}$orig_dura${NC}"
    fi
    pop

    push "$DEVLDIR"
        command "./bssg.sh --config ./env/$site/config.sh.local --silent build $rebuild $clean"
    if((!DRY)); then ./bssg.sh --config "./env/$site/config.sh.local" --silent build $rebuild $clean; fi
    if ((show_dur)); then
        echo -n "$(mark " devl")"
        read orig_dura < "$ORIG_DURA_FILE"
        echo -e "${GREEN}$orig_dura${NC}"
    fi
    pop

    if((force_rebuild)); then
        vout " BSSG" "Rebuilt" "$BLUE"
    else
        vout " BSSG" "Built" "$BLUE"
    fi
    end_function
    return $status
  }
#
# :: 
test_build() {
    local force_rebuild=$2
    local test_name
    if((force_rebuild)); then
        test_name="$(header "rebuild")"
    else
        test_name="$(header "build")"
    fi
    local site="$1"
    local carriage_return=1
    if((VERBOSE)); then carriage_return=0; fi

    out "[TEST]" "$test_name" "$BLACKBLACK$YellowYellow$BOLD" $carriage_return
    build "$@" 0
    check_site "$site"
    if(($?)); then
        out "[FAILURE]" "$test_name" "$YELLOWYELLOW$Red$BOLD"
    else
        out "[TEST] ✔" "$test_name" "$DARKGREEN$YellowYellow$BOLD"
    fi
  }
#
# :: 
time_build() {
    local force_rebuild=$2
    local test_name
    if((force_rebuild)); then
        test_name="$(header "rebuild")"
    else
        test_name="$(header "build")"
    fi
    local site="$1"

    out "[time]" "$test_name" "$BLACKBLACK$BOLD"
    build "$@" 1
  }
#
fi # command_build_sourced
