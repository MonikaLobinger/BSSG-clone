#!/usr/bin/env bash
if (( ! _check_environment_sourced )); then
_check_environment_sourced=1
#
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading check_environment.sh =========================================="
#
# :: Succeeds if $ORIGDIR/env and $DEVLDIR/env are identical besides path names
check_environment() {
    start_function "$FUNCNAME"

    if [ ! -d "$DIFFDIR" ]; then
        error "$DIFFDIR does not exist"
        exit 2
    fi
    if [ ! -d "$ORIGDIR/env" ]; then
        error "$ORIGDIR/env does not exist"
        exit 2
    fi
    if [ ! -d "$DEVLDIR/env" ]; then
        error "$DEVLDIR/env does not exist"
        exit 2
    fi

    local status=0

        command  "rm -rf $DIFFDIR/env"
    if((!DRY)); then rm -rf "$DIFFDIR/env"; fi
        command  "mkdir $DIFFDIR/env"
    if((!DRY)); then mkdir "$DIFFDIR/env"; fi

    dirdiff "$ORIGDIR/env" "$DEVLDIR/env" "$DIFFDIR/env"

    if(($?)); then
        status=1
    fi

    push "$DEVLDIR/env"
    for entry in $( find . -maxdepth 1 -type f); do 
        filediff "$ORIGDIR/env" "$DEVLDIR/env" "$entry" "$DIFFDIR/env"
        if(($?)); then 
            status=1
        fi
    done
    pop
    
    if((!status)); then
        success "Base Environment \"$DEVLDIR/env\" is ok"
    fi
    end_function
    return $status
  }
#
fi # _check_environment_sourced