#!/usr/bin/env bash
#
# Sources
    . ./test/scripts/_helpers.sh
#
vout "=========" "Loading setup_sites.sh ================================================"
#
# :: 
setup_site() {
    start_function "$FUNCNAME $1 initial_files"

    initial_files="$2"
    if [ ! -d "$devldir/env" ]; then
        error "\"$devldir/env\" does not exist"
        exit 2
    fi
    if [ ! -d "$devldir/test/testinit" ]; then
        error "\"$devldir/test/testinit\" does not exist"
        exit 2
    fi
    for initial_file in $initial_files; do 
        if [ ! -f "$devldir/test/testinit/$initial_file" ]; then
            error "\"$devldir/test/testinit/$initial_file\" does not exist"
            exit 2
        fi
    done

    local site="$1"
    local status=0

        command  "rm -rf $devldir/env/$site"
    rm -rf "$devldir/env/$site"
        command  "cp -r $devldir/test/testinit $devldir/env/$site"
    cp -r "$devldir/test/testinit" "$devldir/env/$site"
        command  "sed --in-place 's|testinit|'$site'|' $devldir/env/$site/config.sh.local"
    sed --in-place 's|test/testinit|env/'$site'|' "$devldir/env/$site/config.sh.local"

        command  "rm -rf $origdir/env/$site"
    rm -rf "$origdir/env/$site"
        command  "cp -r $origdir/test/testinit $origdir/env/$site"
    cp -r "$devldir/env/$site" "$origdir/env/$site"
        command  "sed --in-place 's|testinit|'$site'|' $origdir/env/$site/config.sh.local"
    sed --in-place 's|'$devldir'|'$origdir'|' "$origdir/env/$site/config.sh.local"

    if((!status)); then
        success "Created \"$origdir/env/$site\" and \"$devldir/env/$site\""
    fi
    end_function
    return $status
}

