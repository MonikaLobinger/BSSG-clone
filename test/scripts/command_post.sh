#!/usr/bin/env bash
if (( ! command_post_sourced )); then
command_post_sourced=1
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading test_post.sh =================================================="
#
# :: 
post() {
    start_function "$FUNCNAME $1 \"$2\" \"$3\""
    local site="$1"
    local cmd_title="$2"
    local cmd_content="$3"
    local asdraft="$4"
    local status=0

    local oldeditor="$EDITOR"
    EDITOR="sleep 0.5"
    if [[ -f "$2" ]]; then # Edit draft
        local draftfile="$2"
        local oldstr="$3"
        local newstr="$4"

        push "$ORIGDIR"
            command "./bssg.sh post $draftfile &>/dev/null"
        if((!DRY)); then ./bssg.sh post $draftfile &>/dev/null; fi
            command "sed -i 's|'$oldstr'|'$newstr'|' $draftfile"
        if((!DRY)); then sed -i 's|'"$oldstr"'|'"$newstr"'|' "$draftfile"; fi
        pop

        push "$DEVLDIR"
            command "./bssg.sh post $draftfile &>/dev/null"
        if((!DRY)); then ./bssg.sh post $draftfile &>/dev/null; fi
            command "sed -i 's|'$oldstr'|'$newstr'|' $draftfile"
        if((!DRY)); then sed -i 's|'"$oldstr"'|'"$newstr"'|' "$draftfile"; fi
        pop

        vout " BSSG" "Edited draft" "$BLUE"
    else
        local opt_draft=""
        if((asdraft)); then opt_draft="--draft"; fi
        push "$ORIGDIR"
            command "./bssg.sh --config $ORIGDIR/env/$site/config.sh.local post $opt_draft -t $cmd_title -c $(escape_nl "$cmd_content") &>/dev/null"
        if((!DRY)); then ./bssg.sh --config "$ORIGDIR/env/$site/config.sh.local" post \
            $opt_draft -t "$cmd_title" -c "$cmd_content" &>/dev/null; fi
        pop

        push "$DEVLDIR"
            command "./bssg.sh --config $DEVLDIR/env/$site/config.sh.local --silent post $opt_draft -t $cmd_title -c $(escape_nl "$cmd_content")"
        if((!DRY)); then ./bssg.sh --config "$DEVLDIR/env/$site/config.sh.local" --silent post \
            $opt_draft -t "$cmd_title" -c "$cmd_content"; fi
        pop

        if((asdraft)); then
            vout " BSSG" "Created post draft" "$BLUE"
        else
            vout " BSSG" "Created post" "$BLUE"
        fi
    fi

    EDITOR="$oldeditor"
    end_function
    return $status
  }
#
# :: 
test_post() {
    local test_name="$(header "post")"
    local site="$1"
    local carriage_return=1
    if((VERBOSE)); then carriage_return=0; fi

    out "[TEST]" "$test_name" "$BLACKBLACK$YellowYellow$BOLD" $carriage_return
    post "$@"
    check_site "$site"
    if(($?)); then
        out "[FAILURE]" "$test_name" "$YELLOWYELLOW$Red$BOLD"
    else
        out "[TEST] ✔" "$test_name" "$DARKGREEN$YellowYellow$BOLD"
    fi
  }
#
fi # command_post_sourced
