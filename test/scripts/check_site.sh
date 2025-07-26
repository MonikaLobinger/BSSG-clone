#!/usr/bin/env bash
#
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading check_site.sh ================================================="
#
# Check starting conditions
    if [ ! -d "$outputdir" ]; then
        error "$outputdir does not exist"
        exit
    fi
#
# Cleaning up
    rm -f "$outputdir/*"
#
# :: Succeeds if site para1  are identical besides path names in $origdir and $devldir
check_site() {
    start_function "$FUNCNAME"

    if [ ! -d "$outputdir" ]; then
        error "$outputdir does not exist"
        exit 2
    fi

    local site=$1
    local status=0

        command  "rm -rf $outputdir/$site"
    rm -rf "$outputdir/$site"
        command  "mkdir $outputdir/$site"
    mkdir "$outputdir/$site"

    treediff "$origdir/env/$site" "$devldir/env/$site" "$outputdir/$site"

    if(($?)); then
        status=1
    fi
    
    push "$devldir/env/$site"
    for entry in $( find . -type f); do 
        if [[ "${entry##*.}" == "md5" ]]; then 
            vout "SKIPPING" "$entry"
            continue; 
        fi
        filediff "$origdir/env/$site" "$devldir/env/$site" "$entry" "$outputdir/$site"
        if(($?)); then 
            status=1
        fi
    done
    pop

    if((!status)); then
        success "Site \"$devldir/env/$site\" is ok"
    fi
    end_function
    return $status
}
#
