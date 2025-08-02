#!/usr/bin/env bash
if (( ! command_server_sourced )); then
command_server_sourced=1
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading test_server.sh ================================================"
# :: 
server() {
    start_function "$FUNCNAME $1"
    local site="$1"
    local status=0

    local orig_dura=""
    local rebuild=""
    local clean=""


    unset ORIG_SERVER DEVL_SERVER orig_psid devl_psid

    push "$ORIGDIR"
        command "coproc ORIG_SERVER (./bssg.sh --config ./env/$site/config.sh.local server &>/dev/null)"
    if((!DRY)); then coproc ORIG_SERVER (./bssg.sh --config "./env/$site/config.sh.local" server &>/dev/null); fi
        command "orig_psid=\$(ps -a | grep $LOCAL_SERVER | awk '{print \$1}')"
    if((!DRY)); then while((! orig_psid)); do
        orig_psid=$(ps -a | grep "$LOCAL_SERVER" | awk '{print $1}')
    done; fi
        command "kill \$orig_psid # $orig_psid"
    if((!DRY)); then kill $orig_psid; fi
    ps -a | grep "$ORIG_SERVER_PID" >/dev/null
    if((!$?)); then # Sometimes it is there and sometimes not
            sleep 0.1 # give coproc ORIG_SERVER time to clean up, that no warning appear
            command "kill \$ORIG_SERVER_PID # $ORIG_SERVER_PID"
            echo -ne "$YELLOWYELLOW$Red$BOLD" # if warning, show Yellow on Red
        if((!DRY)); then kill $ORIG_SERVER_PID; fi
            echo -ne "$NC"
    fi
    pop
    

    push "$DEVLDIR"
        command "coproc DEVL_SERVER (./bssg.sh --config ./env/$site/config.sh.local --silent server &>/dev/null)"
    if((!DRY)); then coproc DEVL_SERVER (./bssg.sh --config "./env/$site/config.sh.local" --silent server &>/dev/null); fi
        command "devl_psid=\$(ps -a | grep $LOCAL_SERVER | awk '{print \$1}')"
    if((!DRY)); then while((! devl_psid)); do
        devl_psid=$(ps -a | grep "$LOCAL_SERVER" | awk '{print $1}')
    done; fi
        command "kill \$devl_psid # $devl_psid"
    if((!DRY)); then kill $devl_psid; fi
    ps -a | grep "$DEVL_SERVER_PID" >/dev/null
    if((!$?)); then # Sometimes it is there and sometimes not
            sleep 0.1 # give coproc DEVL_SERVER time to clean up, that no warning appear
            command "kill \$DEVL_SERVER_PID # $DEVL_SERVER_PID"
            echo -ne "$YELLOWYELLOW$Red$BOLD"  # if warning, show Yellow on Red
        if((!DRY)); then kill $DEVL_SERVER_PID; fi
            echo -ne "$NC"
    fi
    pop


    vout " BSSG" "Server started and stopped." "$BLUE"
    end_function
    return $status
  }
#
# :: 
test_server() {
    local test_name="$(header "server")"
    local site="$1"
    local carriage_return=1
    if((VERBOSE)); then carriage_return=0; fi

    out "[TEST]" "$test_name" "$BLACKBLACK$YellowYellow$BOLD" $carriage_return
    server "$@"
    check_site "$site"
    if(($?)); then
        out "[FAILURE]" "$test_name" "$YELLOWYELLOW$Red$BOLD"
    else
        out "[TEST] ✔" "$test_name" "$DARKGREEN$YellowYellow$BOLD"
    fi
  }
#
fi # command_server_sourced
