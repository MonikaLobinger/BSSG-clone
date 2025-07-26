#!/usr/bin/env bash
#
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading check_environment.sh =========================================="
#
# :: Succeeds if $origdir/env and $devldir/env are identical besides path names
check_environment() {
    start_function "$FUNCNAME"

    if [ ! -d "$outputdir" ]; then
        error "$outputdir does not exist"
        exit 2
    fi
    if [ ! -d "$origdir/env" ]; then
        error "$origdir/env does not exist"
        exit 2
    fi
    if [ ! -d "$devldir/env" ]; then
        error "$devldir/env does not exist"
        exit 2
    fi

    local status=0

        command  "rm -rf $outputdir/env"
    rm -rf "$outputdir/env"
        command  "mkdir $outputdir/env"
    mkdir "$outputdir/env"

    dirdiff "$origdir/env" "$devldir/env" "$outputdir/env"

    if(($?)); then
        status=1
    fi

    push "$devldir/env"
    for entry in $( find . -maxdepth 1 -type f); do 
        filediff "$origdir/env" "$devldir/env" "$entry" "$outputdir/env"
        if(($?)); then 
            status=1
        fi
    done
    pop
    
    if((!status)); then
        success "Base Environment \"$devldir/env\" is ok"
    fi
    end_function
    return $status
}
#
