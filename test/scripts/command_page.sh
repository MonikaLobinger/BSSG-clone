#!/usr/bin/env bash
if (( ! command_page_sourced )); then
command_page_sourced=1
# Sources
    . ./test/scripts/_helpers.sh
    . ./scripts/build/utils.sh
#
vout "=========" "Loading test_page.sh =================================================="
#
# :: 
page1() {
    page "$1" $_no_secondary "$3" "$4"
  }
#
# :: 
page2() {
    page "$1" $_secondary "$3" "$4"
  }
#
# :: 
page() {
    start_function "$FUNCNAME $1 $2 \"$3\" \"$4\""
    local site="$1"
    local secondary_page=$2
    local cmd_title="$3"
    local cmd_content="$4"
    local status=0
    local secondary=""
    local filename="$(generate_slug "$cmd_title").md"
    if((secondary_page)); then secondary=" -s"; fi
    
    local oldeditor="$EDITOR"
    EDITOR="sleep 0.5"

    push "$ORIGDIR"
        command "./bssg.sh --config $ORIGDIR/env/$site/config.sh.local page $secondary <<< $cmd_title &>/dev/null"
    if((!DRY)); then ./bssg.sh --config "$ORIGDIR/env/$site/config.sh.local" page $secondary <<< "$cmd_title" &>/dev/null; fi
        command "sed -i 's|Your content here...|'$(escape_nl "$cmd_content")'|' $ORIGDIR/env/$site/pages/$filename"
    if((!DRY)); then sed -i 's|Your content here...|'"$cmd_content"'|' "$ORIGDIR/env/$site/pages/$filename"; fi
    pop

    push "$DEVLDIR"
        command "./bssg.sh --config $DEVLDIR/env/$site/config.sh.local --silent page $secondary <<< $cmd_title &>/dev/null;"
    if((!DRY)); then ./bssg.sh --config "$DEVLDIR/env/$site/config.sh.local" --silent page $secondary <<< "$cmd_title" &>/dev/null; fi
        command "sed -i 's|Your content here...|'$(escape_nl "$cmd_content")'|' $DEVLDIR/env/$site/pages/$filename"
    if((!DRY)); then sed -i 's|Your content here...|'"$cmd_content"'|' "$DEVLDIR/env/$site/pages/$filename"; fi
    pop

    EDITOR="$oldeditor"
    vout " BSSG" "Created page" "$BLUE"
    end_function
    return $status
  }
#
# :: 
test_page1() {
    test_page "$1" $_no_secondary "$3" "$4"
  }
#
# :: 
test_page2() {
    test_page "$1" $_secondary "$3" "$4"
  }
#
# :: 
test_page() {
    local test_name="$(header "page")"
    local site="$1"
    local carriage_return=1
    if((VERBOSE)); then carriage_return=0; fi

    out "[TEST]" "$test_name" "$BLACKBLACK$YellowYellow$BOLD" $carriage_return
    page "$@"
    check_site "$site"
    if(($?)); then
        out "[FAILURE]" "$test_name" "$YELLOWYELLOW$Red$BOLD"
    else
        out "[TEST] ✔" "$test_name" "$DARKGREEN$YellowYellow$BOLD"
    fi
  }
#
fi # command_page_sourced
