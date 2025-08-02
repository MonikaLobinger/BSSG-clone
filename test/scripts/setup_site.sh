#!/usr/bin/env bash
#
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading setup_sites.sh ================================================"
#
# :: 
setup_site() {
    local initial_files="$2"
    start_function "$FUNCNAME $1 initial_files"
    ((SETUP_COUNTER++))

    if [ ! -d "$DEVLDIR/env" ]; then
        error "\"$DEVLDIR/env\" does not exist"
        exit 2
    fi
    if [ ! -d "$DEVLDIR/test/testinit" ]; then
        error "\"$DEVLDIR/test/testinit\" does not exist"
        exit 2
    fi
    for initial_file in $initial_files; do 
        if [ ! -f "$DEVLDIR/test/testinit/$initial_file" ]; then
            error "\"$DEVLDIR/test/testinit/$initial_file\" does not exist"
            exit 2
        fi
    done

    local site="$1"
    local status=0

    create_recursive_only "$DEVLDIR/test/testinit" "$ORIGDIR/env/$site" "$initial_files"
        command  "sed --in-place 's|testinit|'$site'|' $ORIGDIR/env/$site/config.sh.local"
    if((!DRY)); then sed --in-place 's|'$DEVLDIR'|'$ORIGDIR'|' "$ORIGDIR/env/$site/config.sh.local"; fi
        command  "sed --in-place 's|test/testinit|env/'$site'|' $ORIGDIR/env/$site/config.sh.local"
    if((!DRY)); then sed --in-place 's|test/testinit|env/'$site'|' "$ORIGDIR/env/$site/config.sh.local"; fi

    create_recursive_only "$DEVLDIR/test/testinit" "$DEVLDIR/env/$site" "$initial_files"
        command  "sed --in-place 's|testinit|'$site'|' $DEVLDIR/env/$site/config.sh.local"
    if((!DRY)); then sed --in-place 's|test/testinit|env/'$site'|' "$DEVLDIR/env/$site/config.sh.local"; fi

    if((!status)); then
        success "Created \"$ORIGDIR/env/$site\" and \"$DEVLDIR/env/$site\""
    fi
    end_function
    return $status
}

