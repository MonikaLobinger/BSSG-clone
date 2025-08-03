#!/usr/bin/env bash
if (( ! _helpers_sourced )); then
_helpers_sourced=1
if ((VERBOSE)); then
echo "=========" "Loading _helpers.sh ==================================================="; fi
# Sources
    . ./scripts/build/utils.sh
#

# Colors
    # No Coloring
    NC='\033[0m'
    # color attributes
    BOLD='\033[1m'
    MILD='\033[2m'
    UNDERLINE='\033[4m'
    BLINK='\033[5m'
    REVERSE='\033[7m'
    # Foreground Colors
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    BLUE='\033[0;34m'
    MAGENTA='\033[35m'
    PURPLE='\e[38;5;56m'
    CYAN='\e[38;5;51m'
    DARKGREEN='\e[38;5;22m'
    YELLOWYELLOW='\e[38;5;226m'
    WHITE='\033[37m'
    GREY='\e[38;5;8m'
    BLACK='\033[30m'
    BLACKBLACK='\e[38;5;0m'
    # Background colors
    Red='\033[41m'
    Green='\033[42m'
    Yellow='\033[43m'
    Blue='\033[44m'
    Magenta='\033[45m'
    Purple='\e[48;5;56m'
    Cyan='\e[48;5;51m'
    DarkGreen='\e[48;5;22m'
    YellowYellow='\e[48;5;226m'
    White='\e[48;5;15m'
    Grey='\e[48;5;8m'
    Black='\033[40m'
    BlackBlack='\e[48;5;0m'
    #Light Background Colors
    Thistle1='\e[48;5;225m'
    MistyRose1='\e[48;5;224m'
    DarkSeaGreen1='\e[48;5;158m'
    LightCyan1='\e[48;5;195m'
    Wheat1='\e[48;5;229m'
    Cornsilk1='\e[48;5;230m'
    Honeydew2='\e[48;5;194m'
    Grey89='\e[48;5;254m'
#
# Other globals
    declare -a fu_colors
    fu_colors+=("$NC")           # Loading
    fu_colors+=("$YellowYellow") # TEST
    fu_colors+=("$Wheat1")
    fu_colors+=("$LightCyan1")
    fu_colors+=("$White")
    fu_colors+=("$Honeydew2")
    fu_colors+=("$Thistle1")
    fu_colors+=("$MistyRose1")
    fu_colors+=("$DarkSeaGreen1")
    fu_colors+=("$Cornsilk1")
    FUNCTION_DEPTH=0
    declare -a evenodd
    evenodd+=(0)
    evenodd+=(0)
    evenodd+=(0)
    evenodd+=(0)
    evenodd+=(0)
    evenodd+=(0)

    MARKLEN=12
    FILLLEN=80
    TRIMLEN=22
    DEPTHMAP=5
#
# :: Returns colored para1 trimmed/extended to MARKLEN-1 &colored blank
  # :para: 1/STRING/mark - string that will be shortenend or extended
  # :para: 2/STRING/color - color string for terminal output, e.g. '\033[0;34m'
  # :para: 3/BOOLEAN/do_extend_color - 0 or 1;append $NC to output, default is 1
  # :desc: Trims or extends {mark} to length of MARKLEN-1 and appends a blank
  #        Colors this string with {color} and prints it out
  #        If {do_extend_color} is not given or is 0 coloring is stopped with
  #        printing $NC out.
  #        If the colored result is printed out using echo, option -e is not
  #        required
  #        If DEPTHMAP is set, DEPTHMAP char at the left show function depth
function mark {
    local do_extend_color=$3
    local len=$((MARKLEN-1))

    if ((DEPTHMAP && VERBOSE)); then
        local loading="===="
        local startfu="[START]"
        local endfu="----"
        local fu
        local point="·"
        local maxdepth=$DEPTHMAP
        local depth=$FUNCTION_DEPTH
        if ((depth<1)); then depth=1; point=" "; fi
        if ((depth>$((maxdepth-1)))); then depth=$((maxdepth-1)); fi
        if [[ $1 =~ ^"$loading" ]]; then
            evenodd[0]=0
            fu=$(printf -- ' %.0s' $(seq 1 $maxdepth ) )
        else
            evenodd[0]=1
            if [[ $1 =~ ^"$endfu" ]]; then
                fu=$(printf -- '<%.0s' $(seq 1 $depth ))
            elif [[ $1 =~ ^"$startfu" ]]; then
                fu=$(printf -- '>%.0s' $(seq 1 $depth ))
            else
                fu=$(printf -- "$point"'%.0s' $(seq 1 $depth ))
            fi
            fu+=$(printf -- ' %.0s' $(seq $depth $((maxdepth-1)) ))
        fi
        echo -ne "${fu_colors[$((FUNCTION_DEPTH*2+${evenodd[$FUNCTION_DEPTH]}))]}${fu}${NC}"
    fi

    local m="$1"
    local cfg="[CONFIG]"
    local test="[TEST]"
    local failure="[FAILURE]"
    if [[ $m =~ ^"$test" ]]; then
        m=$(printf -- '%3d'"$1" $SETUP_COUNTER)
    elif [[ $m == "$failure" ]]; then
        m=$(printf -- '%3d'" FAILURE" $SETUP_COUNTER)
    fi
    if [[ ${#m} -gt $len ]]; then
        echo -en "${2}${m:0:$((len))} "
    elif [[ ${#m} -lt $len ]]; then
        local blanks=$((len-${#m}))
        echo -en "${2}$m"
        printf -- ' %.0s' $(seq 1 $((len-${#m})) )
        echo -en " "
    else
        echo -en "${2}$m "
    fi
    if((${do_extend_color:=1})); then
        echo -e "$NC"
    else
        echo -e ""
    fi
  }
#
# :: Returns first word of para1 in bold
  # :para: 1/STRING/text - string where the first word will become bold
function bold1 {
    text="$1"
    if [[ ${text%% *} == ${text#* } ]]; then
        echo -e "$BOLD$(escape_nl "$text")$NC"
    else
        echo -e "$BOLD$(escape_nl "${text%% *}")$NC $(escape_nl "${text#* }")"
    fi
  }
#
# :: Returns para1 extended to FILLLEN-MARKLEN-1, no trimming
  # :para: 1/STRING/text   - string that will be extended
  # :para: 2/CHAR/fillchar - overwrites character to fill with, can be unset
  # :para: 3/INT/length    - overwrites default length, can be unset
  # :desc: {text} seperated by a blank is extended with hyphens to
  #        len FILLLEN-MARKLEN-1 and printed out.
  #        {text} which is longer will not be trimmed
function fill {
    local len=$((FILLLEN-MARKLEN-1))
    local c="-"
    if [[ -n $2 ]]; then c="$2"; fi
    if (( $3 )); then len="$3"; fi
    if [[ ${#1} -lt $len-1 ]]; then
        echo -n "$(escape_nl "$1") "
        if [[ $c == " " ]]; then        
            printf -- ' %.0s' $(seq 1 $((len-1-${#1})) )
        else
            printf -- ''$c'%.0s' $(seq 1 $((len-1-${#1})) )
        fi
        echo ""
    elif [[ ${#1} -lt $len ]]; then
        echo "$(escape_nl "$1") "
    else
        echo "$(escape_nl "$1")"
    fi
  }
#
# :: Returns para1 trimmed at the beginning to TRIMLEN
  # :para: 1/STRING/text - string that will be trimmed
  # :desc: {text} longer than TRIMLEN will be trimmed at the front to
  #        TRIMLEN-3 and three points will be inserted at the front
function trim1 {
    if [[ ${#1} -gt $((TRIMLEN)) ]]; then
        echo "...${1: -$((TRIMLEN-3))}"
    else
        echo "$1"
    fi
  }
#
# :: Returns para1 trimmed in the middle to TRIMLEN
  # :para: 1/STRING/text - string that will be trimmed
  # :desc: {text} longer than TRIMLEN will be trimmed at character 5 to
  #        TRIMLEN-3, three points will be inserted at trim position
function trim2 {
    # $1 text
    local l=5
    local m=0
    if [[ $TRIMLEN -gt $l ]]; then
        m=$((TRIMLEN-l))
    else
        l=$TRIMMLEN
    fi
    if [[ ${#1} -gt $((l+m)) ]]; then
        echo "${1:0:$l}...${1: -$((m-3))}"
    else
        echo "$1"
    fi
  }
#
# :: Returns path para1 shortened to its last part
  # :para: 1/PATH/path - path the will be shortened
function path2name {
    local path="$1"
    local name
    path="${path/archive/arch}"
    path="${path/primary/pri}"
    path="${path/secondary/sec}"
    if [[ $path =~ "/./" ]]; then
        if [[ $path =~ "/./src/" ]]; then
            path="src/${path#*./src/}"
        elif [[ $path =~ "/./output/" ]]; then
            path="out/${path#*./output/}"
        elif [[ $path =~ "/./templates/" ]]; then
            path="tmp/${path#*./templates/}"
        elif [[ $path =~ "/./.bssg_cache/" ]]; then
            path="cch/${path#*./.bssg_cache/}"
        else
            path="${path#*./}"
        fi
    else
        path="$(basename $(dirname $path))/$(basename $path)"
    fi
    name="${path////_}"
    name="${name//./_}"
    # if [[ "$1" =~ "$origdir" ]]; then echo "$name <== \"$1\"" >&2; fi
    echo "$name"
  }
#
# :: Returns para1, newline replaced escaped nl
function escape_nl {
    echo "$1" | sed 's|\\n|\\\\n|g'
}
#
function post_markdown_filename_from_title() {
    local title="$1"
    local slug date_now filename

    slug=$(generate_slug "$title")
    date_now=$(date +%Y-%m-%d)
    filename="$date_now-$slug.md"
    echo "$filename"
}
#
# :: Echos ERROR mark in red and then para1 to stdout
error() {
    echo -e "$(mark [ERROR] $RED)$1" >&1
  }
#
# :: Echos yellow WARNING mark  and then para1 to stdout if VERBOSE
warning() {
    if((!DRY && VERBOSE)); then
        echo -e "$(mark [WARNING] $YELLOW)$1" >&1
    fi
  }
#
# :: Echos green SUCCESS mark  and then para1 to stdout if VERBOSE
success() {
    if((!DRY && VERBOSE)); then
        echo -e "$(mark [SUCCESS] $GREEN)$1" >&1
    fi
  }
#
# :: Echos blue INFO mark  and then para1 to stdout if VERBOSE>1
info() {
    if((VERBOSE>1)); then
        echo -e "$(mark [INFO] $BLUE)$1" >&1
    fi
  }
#
# :: Echos para1 as mark and para2 in red to stdout
red() {
    echo -e "$(mark "$1" $RED 0)$2${NC}" >&1
  }
#
# :: Echos para1 as mark and para2 in yellow to stdout
yellow() {
    echo -e "$(mark "$1" $YELLOW 0)$2${NC}" >&1
  }
#
# :: Echos para1 as mark and para2 in green to stdout
green() {
    echo -e "$(mark "$1" $GREEN 0)$2${NC}" >&1
  }
#
# :: Echos para1 as mark and para2 in blue to stdout
blue() {
    echo -e "$(mark "$1" $BLUE 0)$2${NC}" >&1
  }
#
# :: Echos para1 as mark and then para2 to stdout
  # :desc: if para3 is set, it is the color
out() {
    local sameline=$4
    if(($sameline)); then
        echo -en "$(mark "$1" "$3")$2${NC}\r" >&1
    else
        echo -e "$(mark "$1" "$3")$2${NC}" >&1
    fi
  }
#
# :: Echos para1 as mark and then para2 to stdout if VERBOSE
  # :desc: if para3 is set, it is the color
vout() {
    if((VERBOSE>0)); then
        echo -e "$(mark "$1" "$3")$2${NC}" >&1
    fi
  }
#
# :: Echos para1 as mark and then para2 to stdout if VERBOSE>1
  # :desc: if para3 is set, it is the color
vvout() {
    if((VERBOSE>1)); then
        echo -e "$(mark "$1" "$3")$2${NC}" >&1
    fi
  }
#
# :: Echos blue START mark and then filled para1  to stdout if VERBOSE
start_function() {
    ((FUNCTION_DEPTH++))
    if((${evenodd[$FUNCTION_DEPTH]})); then
        evenodd[$FUNCTION_DEPTH]=0;
    else
        evenodd[$FUNCTION_DEPTH]=1;
    fi
    if((VERBOSE>=FUNCTION_DEPTH)); then
        echo -e "$(mark "[START]" "$BLUE")$(bold1 "$(fill "$(escape_nl "$1")")")" >&1
    fi
  }
#
# ::
end_function() {
    if((VERBOSE>=FUNCTION_DEPTH)); then
        echo -e "$(mark "---------------" "$BLUE")" >&1
    fi
    ((FUNCTION_DEPTH--))
}
#
# :: Echos test header given command name in para1, using vars scenario and case
header() {
    cmd="$(fill "$1" ' ' 8)"
    if(($2)); then
        szenname="$(fill "$scenario" ' ' 8)"
    else
        szenname="$(fill "($scenario)" ' ' 8)"
    fi

    echo -e "$szenname $cmd $BOLD$case$NC ($test_file)"
}
#
# :: Echos blue COMMAND mark and then para1  to stdout if VERBOSE>1
command() {
    local dry=$DRY
    local no_dry=$2
    if((no_dry)); then dry=0; fi 
    if((VERBOSE && VERBOSE>=FUNCTION_DEPTH)); then
        if((dry)); then
            echo -e "$(mark [DRY] $BLUE)$1" >&1
        else
            echo -e "$(mark [COMMAND] $BLUE)$1" >&1
        fi
    fi
  }
#
# :: pushd to para1, and, if VERBOSE>1 blue mark PUSHD and pwd
push() {
    pushd "$1" >/dev/null
    if((VERBOSE && VERBOSE>=FUNCTION_DEPTH)); then
        echo -en "$(mark [PUSHD] $BLUE)"
        pwd
    fi
}
#
# :: popd, and, if VERBOSE>1 blue mark POPD and pwd
pop() {
    popd >/dev/null
    if((VERBOSE && VERBOSE>=FUNCTION_DEPTH)); then
        echo -en "$(mark [POPD] $BLUE)"
        pwd
    fi
}
#
# :: Removes all files which are not contained in para2
remove_files_beside() {
    start_function "$FUNCNAME $1 FILES"

    local dir="$1"
    local files_to_stay="$2"
    local file
    local file_to_stay
    local stay

    push "$dir"
        command  "find . -type f" 1
    for file in $(find . -type f); do 
        stay=0
        for file_to_stay in $files_to_stay; do 
            if [[ ${file#*/} == "$file_to_stay" ]]; then
                stay=1
            fi
        done
        if ((!stay)); then
                command  "rm $file"
            if((!DRY)); then rm $file; fi
        fi
    done
    pop

    end_function
  }
#
# :: Copies recursive para1 to para2, but only files in para3; directories stay
create_recursive_only() {
    start_function "$FUNCNAME $1 $2 FILES"

    local from="$1"
    local to="$2"
    local files="$3"

        command  "rm -rf $to"
    if((!DRY)); then rm -rf "$to"; fi
        command  "cp -r $from $to" 1
    cp -r "$from" "$to"
    remove_files_beside "$to" "$files"

    end_function
}
#
# :: Adds a linebreak in file before and after pattern
nl_before_after() {
    local file="$1"
    local pattern="$2"

    sed -i 's|\('"$pattern"'\)|\n\1\n|g;' "$file"
}
#
# :: Adds a linebreak in file before pattern
nl_before() {
    local file="$1"
    local pattern="$2"

    sed -i 's|\('"$pattern"'\)|\n\1|g;' "$file"
}
#
# :: Adds a linebreak in file after pattern
nl_after() {
    local file="$1"
    local pattern="$2"

    sed -i 's|\('"$pattern"'\)|\1\n|g;' "$file"
}
#
# :: adds one second to SCNDS, resets to 0 on 60; depending on para1 extension
change_time_globals_depending_on_extension() {
    local file="$1"
    local ext="${file##*.}"
    local extensions=" md "
    if [[ "$extensions" == *" $ext "* ]]; then
        ((SCNDS++))
        if ((SCNDS>59)); then 
            SCNDS=0
            ((MINUTES++))
            if ((SCNDS>59)); then 
                MINUTES=0
            fi
        fi
    fi
}
#
# :: replaces minutes in date strings (hh:mm:ss) with MINUTES and seconds with SCNDS
unify_time() {
    local file="$1"
    local scnds="$(printf -- '%02d' $SCNDS)"
    local minutes="$(printf -- '%02d' $MINUTES)"
    sed -i 's|\([0-9]\{2\}:\)\([0-9]\{2\}:\)\([0-9]\{2\}\)|\1'$minutes':'$scnds'|g' "$file"
}
#
# :: replaces pattern with replacement
replace_with() {
    local file="$1"
    local pattern="$2"
    local replacement="$3"

    sed -i 's|'"$pattern"'|'"$replacement"'|'g "$file"

}
#
# :: removes pattern from file
remove_from_file() {
    local file="$1"
    local pattern="$2"

    sed -i 's|'"$pattern"'||'g "$file"
}
#
# :: removes leading and trailing blanks from lines in file
trim_in_file() {
    local file="$1"

    sed -i 's|^ *||;s| *$||' "$file"
}
#
# :: removes empty lines from file
remove_empty_lines() {
    local file="$1"

    sed -i '/^ *$/d' "$file"
}
#
#:: Error output in LOG_FILE; and on screen if LONG_ERROR_OUTPUT
  # :desc: the diff_file will be deleted with its full containing directory if 
  #        another case is tested afterwards using the same site name.
  #        But erroneous output should be reviewable after test runs.
  #        So it whole containing directory will be copied to $LOG_DIR,
  #        with the old path extended with hh-mm-ss
extended_error_output() {
    local diff_function="$1"
    local orig_path="$2"
    local devl_path="$3"
    local file="$4"
    local diff_file="$5"
    local unified_orig
    local unified_devl
    # keep differences as errors
        local diff_sub_path="${diff_file#*$DIFFDIR/}"
        diff_sub_path="${diff_sub_path%/*}"
        local error_dir="$LOG_DIR/${diff_sub_path}-${SETUP_COUNTER}"
        cp -rT "$DIFFDIR/$diff_sub_path" "$error_dir"
        diff_file=${diff_file/$DIFFDIR\/$diff_sub_path/$error_dir}
        if [[ ! -d "$error_dir/env" ]]; then 
            mkdir -p "$error_dir/env/orig"
            mkdir "$error_dir/env/devl"
        fi
        cp -rT "$orig_path" "$error_dir/env/orig"
        cp -rT "$devl_path" "$error_dir/env/devl"
    if((LONG_ERROR_OUTPUT)); then
        out "" "compared to \"$orig_path/$file\" "
        out "" "besides the already unified differences"
        if [[ $diff_function == "filediff" ]]; then
            unified_orig="$6"
            unified_devl="$7"
            unified_orig=${unified_orig/$DIFFDIR\/$diff_sub_path/$error_dir}
            unified_devl=${unified_devl/$DIFFDIR\/$diff_sub_path/$error_dir}
            out "" "The unified files are:"
            out "" "\"$unified_orig\""
            out "" "\"$unified_devl\""
        fi
        out "" ""
        out "" "See the differences file"
        out "" "\"$diff_file\", where"
        out "" "    > is an entry added to devl, "
        out "" "    < is an entry missing in devl and"
        out "" "    <> is a changed entry, where the first line is from orig"
        out "" "Content of differences file:"
        echo -ne "$RED"
        cat "$diff_file"
        echo -ne "$NC"
        out "" "End of differences file"
    fi
    echo "" >> "$LOG_FILE"
    echo "          [${diff_function}:] \"$devl_path/$file\" differs from original" >> "$LOG_FILE"
    echo "          See the differences file \"$diff_file\"" >> "$LOG_FILE"
    echo "          Where: >| lines should not be there" >> "$LOG_FILE"
    echo "                 <| lines are missing" >> "$LOG_FILE"
    echo "                 <> the 2nd line should be as the first" >> "$LOG_FILE"
    cat "$diff_file" >> "$LOG_FILE"
    echo "          ====End of differences file" >> "$LOG_FILE"
}
#
# :: Succeeds, if files para1 and para2 don't differ
filediff() {
    start_function "$FUNCNAME $(trim2 $1)  $(trim2 $2)  $BOLD$3$NC $(trim2 $4)"
    local origdir="$1"
    local devldir="$2"
    local file="$3"
    local diffdir="$4"
    local status=0
    local _orig="$diffdir/orig_$(path2name $origdir/$file).txt"
    local _devl="$diffdir/devl_$(path2name $devldir/$file).txt"
    local _diff="$diffdir/$(path2name $devldir/$file).diff"
    if [[ -f "$_orig" ]]; then  warning "$_orig exists"; fi
    if [[ -f "$_devl" ]]; then  warning "$_devl exists"; fi
    if [[ -f "$_diff" ]]; then  warning "$_diff exists"; fi

    if [[ ! -f "$origdir/$file" ]] ; then
        error "[filediff] $origdir/$file does not exist"
        status=1
        return $status
    fi
    if [[ ! -f "$devldir/$file" ]]; then
        error "[filediff] $devldir/$file does not exist"
        status=1
        return $status
    fi
    change_time_globals_depending_on_extension $file

    push "$origdir"
        command "sed '/# DIFF_OK/d' $file > $_orig" 1
    sed '/# DIFF_OK/d' "$file" > "$_orig"
    if((!DRY)); then 
        nl_before_after    "$_orig" "{"
        nl_before_after    "$_orig" "}"
        nl_before          "$_orig" "<[a-z]"
        nl_before          "$_orig" "</[a-z]"
        nl_after           "$_orig" "summary\">"
        nl_after           "$_orig" '"[@a-zA-Z]*": [^,]*,'
        unify_time         "$_orig"
        replace_with       "$_orig" "$origdir" "/DIRECTORY"
        remove_from_file   "$_orig" '<!--.*-->'
        trim_in_file       "$_orig"
        remove_empty_lines "$_orig"
    fi
    pop

    push "$devldir"
        command "sed '/# DIFF_OK/d' $file > $_devl" 1
    sed '/# DIFF_OK/d' "$file" > "$_devl"
    if((!DRY)); then 
        nl_before_after    "$_devl" "{"
        nl_before_after    "$_devl" "}"
        nl_before          "$_devl" "<[a-z]"
        nl_before          "$_devl" "</[a-z]"
        nl_after           "$_orig" "summary\">"
        nl_after           "$_devl" '"[@a-zA-Z]*": [^,]*,'
        unify_time         "$_devl"
        replace_with       "$_devl" "$devldir" "/DIRECTORY"
        remove_from_file   "$_devl" '<!--.*-->'
        trim_in_file       "$_devl"
        remove_empty_lines "$_devl"
    fi
    pop
    #
        command  "diff --ignore-trailing-space --ignore-space-change --ignore-blank-lines [FORMATOPTS]' $(trim1 $_orig) $(trim1 $_devl) > $(trim1 $_diff)"
    if((!DRY)); then diff \
        --ignore-trailing-space \
        --ignore-space-change \
        --ignore-blank-lines \
        --unchanged-group-format='' \
        --old-group-format='<|  %<' \
        --new-group-format='>|  %>' \
        --changed-group-format='<> %<   %>' \
        "$_orig"  "$_devl" > "$_diff"; fi
    #
    if(($?)); then
        status=1
        if((ERROR_OUTPUT || LONG_ERROR_OUTPUT)); then
            error "[filediff:] $BOLD\"$devldir/$file\"$NC differs"          
        fi
        extended_error_output "filediff" "$origdir" "$devldir" "$file" "$_diff" "$_orig" "$_devl"
    fi

    end_function
    return $status
  }
#
# :: Succeeds, if para1 and para2 don't differ deep in entry name and types
  # :desc: checkes whether para1 and para2 exists and are directories
  #        and then checks whether thy recursively have the same entries 
  #        those entries have to be equal in name, type and access rights, but 
  #        not in other respects, especially not in content, date, owner or size
treediff() {
    start_function "$FUNCNAME $(trim2 $1)  $(trim2 $2)  $(trim2 $3)"
    local origdir="$1"
    local devldir="$2"
    local diffdir="$3"
    local status=0
    local _orig="$diffdir/orig_$(path2name $origdir).txt"
    local _devl="$diffdir/devl_$(path2name $devldir).txt"
    local _diff="$diffdir/$(path2name $devldir).diff"
    if [[ -f "$_orig" ]]; then  warning "$_orig exists"; fi
    if [[ -f "$_devl" ]]; then  warning "$_devl exists"; fi
    if [[ -f "$_diff" ]]; then  warning "$_diff exists"; fi

    if [[ ! -d "$origdir" ]] ; then
        error "[treediff] $origdir does not exist"
        status=1
        return $status
    fi
    if [[ ! -d "$devldir" ]]; then
        error "[treediff] $devldir does not exist"
        status=1
        return $status
    fi
    push "$origdir"
        command  "tree -ap . > $_orig" 1
    tree -ap . > "$_orig"
    pop

    push "$devldir"
        command "tree -ap . > $_devl" 1
    tree -ap . > "$_devl"
    pop
    #
        command  "diff --unchanged-group-format='' --old-group-format='<|  %<' --new-group-format='>|  %>' --changed-group-format='<> %<   %>'  $(trim1 $_orig) $(trim1 $_devl) > $(trim1 $_diff)"
    if((!DRY)); then diff \
        --unchanged-group-format='' \
        --old-group-format='<|  %<' \
        --new-group-format='>|  %>' \
        --changed-group-format='<> %<   %>' \
        "$_orig" "$_devl" > "$_diff"; fi
    #
    if(($?)); then
        status=1
        if((ERROR_OUTPUT || LONG_ERROR_OUTPUT)); then
            error "[treediff:] $BOLD\"$devldir/\"$NC differs"
        fi
        extended_error_output "treediff" "$origdir" "$devldir" "/" "$_diff"
    fi

    end_function
    return $status
  }
#
# :: Succeeds, if para1 and para2 have the same entries in name and type
  # :desc: checkes whether para1 and para2 exists and are directories
  #        and then checks whether thy have the same direct entries 
  #        those entries have to be equal in name and type, but not in other 
  #        respects, especially not in content, date, owner or size
dirdiff() {
    start_function "$FUNCNAME $(trim2 $1)  $(trim2 $2)  $(trim2 $3)"
    local origdir="$1"
    local devldir="$2"
    local diffdir="$3"
    local status=0
    local ok_diff
    local _orig="$diffdir/orig_$(path2name $origdir).txt"
    local _devl="$diffdir/devl_$(path2name $devldir).txt"
    local _diff="$diffdir/$(path2name $devldir).diff"
    if [[ -f "$_orig" ]]; then  warning "$_orig exists"; fi
    if [[ -f "$_devl" ]]; then  warning "$_devl exists"; fi
    if [[ -f "$_diff" ]]; then  warning "$_diff exists"; fi

    if [[ ! -d "$origdir" ]] ; then
        error "[dirdiff] $origdir does not exist"
        status=1
        return $status
    fi
    if [[ ! -d "$devldir" ]]; then
        error "[dirdiff] $devldir does not exist"
        status=1
        return $status
    fi
    push "$origdir"
        command  "ls -1AF . > $_orig" 1
    ls -1AF . > "$_orig"
    pop

    push "$devldir"
        command "ls -1AF . > $_devl" 1
    ls -1AF . > "$_devl"
    pop
    #
        command  "diff --unchanged-group-format='' --old-group-format='<|  %<' --new-group-format='>|  %>' --changed-group-format='<> %<   %>' $(trim1 $_orig) $(trim1 $_devl) > $(trim1 $_diff)"
    if((!DRY)); then diff \
        --unchanged-group-format='' \
        --old-group-format='<|  %<' \
        --new-group-format='>|  %>' \
        --changed-group-format='<> %<   %>' \
        "$_orig" "$_devl" > "$_diff"; fi
    #
    if(($?)); then
        status=1
        if((ERROR_OUTPUT || LONG_ERROR_OUTPUT)); then
            error "[dirdiff:] $BOLD\"$devldir/\"$NC differs"
        fi
        extended_error_output "dirdiff" "$origdir" "$devldir" "/" "$_diff"
    fi

    end_function
    return $status
  }

#
# Example output
: << EXAMPLE
    error                "[always]    ERROR"
    warning              "[VERBOSE>0] WARNING"
    success              "[VERBOSE>0] SUCCESS"
    info                 "[VERBOSE>1] INFO"
    red     "mit mark"   "[always]    red"
    yellow  ""           "[always]    yellow"
    green   ""           "[always]    green"
    blue    "mit mark"   "[always]    blue"
    out     ""           "[always]    out"
    vout    ""           "[VERBOSE>0] vout"
    vvout   "mit mark"   "[VERBOSE>1] vvout"
    vvout   "" ""
    vvout   "devldir"    ":$devldir"
    vvout   "origdir"    ":$origdir"
    vvout   "diffdir"  ":$diffdir"
    vvout   "VERBOSE"    ":$VERBOSE"
    vvout   "" ""
EXAMPLE
fi # _helpers_sourced
