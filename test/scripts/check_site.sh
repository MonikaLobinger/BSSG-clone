#!/usr/bin/env bash
if (( ! _check_site_sourced )); then
_check_site_sourced=1
#
# Sources
    . ./test/scripts/_helpers.sh
    . ./test/scripts/check_environment.sh
#
vout "=========" "Loading check_site.sh ================================================="
#
# :: Succeeds if site para1  are identical besides path names in $ORIGDIR and $DEVLDIR
check_site() {
    start_function "$FUNCNAME $1"

    check_environment

    if [ ! -d "$DIFFDIR" ]; then
        error "$DIFFDIR does not exist"
        exit 2
    fi

    local site=$1
    local status=0

        command  "rm -rf $DIFFDIR/$site"
    if((!DRY)); then rm -rf "$DIFFDIR/$site"; fi
        command  "mkdir $DIFFDIR/$site"
    if((!DRY)); then mkdir "$DIFFDIR/$site"; fi

    treediff "$ORIGDIR/env/$site" "$DEVLDIR/env/$site" "$DIFFDIR/$site"

    if(($?)); then
        status=1
    fi
    
    push "$DEVLDIR/env/$site"
    for entry in $( find . -type f); do 
        if [[ "${entry##*.}" == "md5" ]]; then 
            vout "SKIPPING" "$entry"
            continue; 
        fi
        filediff "$ORIGDIR/env/$site" "$DEVLDIR/env/$site" "$entry" "$DIFFDIR/$site"
        if(($?)); then 
            status=1
        fi
    done
    pop

    if((!status)); then
        success "Site \"$DEVLDIR/env/$site\" is ok"
    fi
    end_function
    return $status
  }
#
fi # _check_site_sourced
