#!/usr/bin/env bash
if (( ! _helpers_sourced )); then
if ((VERBOSE)); then
echo "=========" "Loading _helpers.sh ==================================================="; fi
_helpers_sourced=1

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
    YELLOWYELLOW='\e[38;5;226m'
    WHITE='\033[37m'
    GREY='\e[38;5;8m'
    BLACK='\033[30m'
    # Background colors
    Red='\033[41m'
    Green='\033[42m'
    Yellow='\033[43m'
    Blue='\033[44m'
    Magenta='\033[45m'
    Purple='\e[48;5;56m'
    Cyan='\e[48;5;51m'
    YellowYellow='\e[48;5;226m'
    White='\e[48;5;15m'
    Grey='\e[48;5;8m'
    Black='\033[40m'
    #Light Background Colors
    Thistle1='\e[48;5;225m'
    MistyRose1='\e[48;5;224m'
    DarkSeaGreen1='\e[48;5;158m'
    LightCyan1='\e[48;5;195m'
    Wheat1='\e[48;5;229m'
    Cornsilk1='\e[48;5;230m'
    Honeydew2='\e[48;5;194m'
    Grey89='\e[48;5;254m'

declare -a fu_colors
fu_colors+=("$YellowYellow")
fu_colors+=("$Cyan")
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

MARKLEN=10
FILLLEN=80
TRIMLEN=22
MINIMAP=5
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
  #        If MINIMAP is set, MINIMAP char at the left show function depth
function mark {
    local do_extend_color=$3
    local len=$((MARKLEN-1))

    if ((MINIMAP)); then
        local loading="===="
        local startfu="[START]"
        local endfu="----"
        local fu
        local point="·"
        local maxdepth=$MINIMAP
        local depth=$FUNCTION_DEPTH
        if ((depth<1)); then depth=1; point=" "; fi
        if ((depth>$((maxdepth-1)))); then depth=$((maxdepth-1)); fi
        if [[ $1 =~ ^"$loading" ]]; then
            fu=$(printf -- ' %.0s' $(seq 1 $maxdepth ) )
        else
            if [[ $1 =~ ^"$endfu" ]]; then
                fu=$(printf -- '<%.0s' $(seq 1 $depth ))
            elif [[ $1 =~ ^"$startfu" ]]; then
                fu=$(printf -- '>%.0s' $(seq 1 $depth ))
            else
                fu=$(printf -- "$point"'%.0s' $(seq 1 $depth ))
            fi
            fu+=$(printf -- ' %.0s' $(seq $depth $((maxdepth-1)) ))
        fi
        echo -ne "${fu_colors[$((depth*2+${evenodd[$depth]}))]}${fu}${NC}"
    fi

    if [[ ${#1} -gt $len ]]; then
        echo -en "${2}${1:0:$((len))} "
    elif [[ ${#1} -lt $len ]]; then
        local blanks=$((len-${#1}))
        echo -en "${2}$1"
        printf -- ' %.0s' $(seq 1 $((len-${#1})) )
        echo -en " "
    else
        echo -en "${2}$1 "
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
        echo -e "$BOLD$text$NC"
    else
        echo -e "$BOLD${text%% *} $NC${text#* }"
    fi
  }
#
#
# :: Returns para1 extended to FILLLEN-MARKLEN-1, no trimming
  # :para: 1/STRING/text - string that will be extended
  # :desc: {text} seperated by a blank is extended with hyphens to
  #        len FILLLEN-MARKLEN-1 and printed out.
  #        {text} which is longer will not be trimmed
function fill {
    local len=$((FILLLEN-MARKLEN-1))

    if [[ ${#1} -lt $len ]]; then
        echo -n "$1 "
        printf -- '-%.0s' $(seq 1 $((len-${#1})) )
        echo ""
    else
        echo "$1"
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
# :: Prints ERROR mark in red and then para1 to stdout
error() {
    echo -e "$(mark [ERROR] $RED)$1" >&1
  }
#
# :: Prints yellow WARNING mark  and then para1 to stdout if VERBOSE
warning() {
    if((VERBOSE)); then
        echo -e "$(mark [WARNING] $YELLOW)$1" >&1
    fi
  }
#
# :: Prints green SUCCESS mark  and then para1 to stdout if VERBOSE
success() {
    if((VERBOSE)); then
        echo -e "$(mark [SUCCESS] $GREEN)$1" >&1
    fi
  }
#
# :: Prints blue INFO mark  and then para1 to stdout if VERBOSE>1
info() {
    if((VERBOSE>1)); then
        echo -e "$(mark [INFO] $BLUE)$1" >&1
    fi
  }
#
# :: Prints para1 as mark and para2 in red to stdout
red() {
    echo -e "$(mark "$1" $RED 0)$2${NC}" >&1
  }
#
# :: Prints para1 as mark and para2 in yellow to stdout
yellow() {
    echo -e "$(mark "$1" $YELLOW 0)$2${NC}" >&1
  }
#
# :: Prints para1 as mark and para2 in green to stdout
green() {
    echo -e "$(mark "$1" $GREEN 0)$2${NC}" >&1
  }
#
# :: Prints para1 as mark and para2 in blue to stdout
blue() {
    echo -e "$(mark "$1" $BLUE 0)$2${NC}" >&1
  }
#
# :: Prints para1 as mark and then para2 to stdout
  # :desc: if para3 is set, it is the color
out() {
    echo -e "$(mark "$1" "$3")$2${NC}" >&1
  }
#
# :: Prints para1 as mark and then para2 to stdout if VERBOSE
  # :desc: if para3 is set, it is the color
vout() {
    if((VERBOSE>0)); then
        echo -e "$(mark "$1" "$3")$2${NC}" >&1
    fi
  }
#
# :: Prints para1 as mark and then para2 to stdout if VERBOSE>1
  # :desc: if para3 is set, it is the color
vvout() {
    if((VERBOSE>1)); then
        echo -e "$(mark "$1" "$3")$2${NC}" >&1
    fi
  }
#
# :: Prints blue START mark and then filled para1  to stdout if VERBOSE
start_function() {
    ((FUNCTION_DEPTH++))
    if((${evenodd[$FUNCTION_DEPTH]})); then
        evenodd[$FUNCTION_DEPTH]=0;
    else
        evenodd[$FUNCTION_DEPTH]=1;
    fi
    if((VERBOSE>=FUNCTION_DEPTH)); then
        echo -e "$(mark "[START]" "$BLUE")$(bold1 "$(fill "$1")")" >&1
    fi
  }
#
# ::
end_function() {
    if((VERBOSE>FUNCTION_DEPTH)); then
        echo -e "$(mark "---------------" "$BLUE")" >&1
    fi
    ((FUNCTION_DEPTH--))
}
#
# :: Prints blue COMMAND mark and then para1  to stdout if VERBOSE>1
command() {
    if((VERBOSE>1)); then
        echo -e "$(mark [COMMAND] $BLUE)$1" >&1
    fi
  }
#
# :: pushd to para1, and, if VERBOSE>1 blue mark PUSHD and pwd
push() {
    pushd "$1" >/dev/null
    if((VERBOSE>1)); then
        echo -en "$(mark [PUSHD] $BLUE)"
        pwd
    fi
}
#
# :: popd, and, if VERBOSE>1 blue mark POPD and pwd
pop() {
    popd >/dev/null
    if((VERBOSE>1)); then
        echo -en "$(mark [POPD] $BLUE)"
        pwd
    fi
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
# :: replaces minutes in date strings (hh:mm:ss) with 59 and seconds with 44
unify_time() {
    local file="$1"

    sed -i 's|\([0-9]\{2\}:\)\([0-9]\{2\}:\)\([0-9]\{2\}\)|\159:44|g' "$file"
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
# :: Succeeds, if files para1 and para2 don't differ
filediff() {
    start_function "$FUNCNAME $(trim2 $1)  $(trim2 $2)  $3 $(trim2 $4)"
    local origdir="$1"
    local devldir="$2"
    local file="$3"
    local outputdir="$4"
    local status=0
    local _orig="orig_$(path2name $origdir/$file).txt"
    local _devl="devl_$(path2name $devldir/$file).txt"
    local _diff="$(path2name $devldir/$file).diff"
    if [[ -f "$_orig" ]]; then  warn "$_orig exists"; fi
    if [[ -f "$_devl" ]]; then  warn "$_devl exists"; fi
    if [[ -f "$_diff" ]]; then  warn "$_diff exists"; fi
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
    sed '/# DIFF_OK/d' "$origdir/$file" > "$outputdir/$_orig"
    nl_before_after    "$outputdir/$_orig" "{"
    nl_before_after    "$outputdir/$_orig" "}"
    nl_before          "$outputdir/$_orig" "<[a-z]"
    nl_before          "$outputdir/$_orig" "</[a-z]"
    nl_after           "$outputdir/$_orig" '"[@a-zA-Z]*": [^,]*,'
    unify_time         "$outputdir/$_orig"
    replace_with       "$outputdir/$_orig" "$origdir" "/DIRECTORY"
    remove_from_file   "$outputdir/$_orig" '<!--.*-->'
    trim_in_file       "$outputdir/$_orig"
    remove_empty_lines "$outputdir/$_orig"

    sed '/# DIFF_OK/d' "$devldir/$file" > "$outputdir/$_devl"
    nl_before_after    "$outputdir/$_devl" "{"
    nl_before_after    "$outputdir/$_devl" "}"
    nl_before          "$outputdir/$_devl" "<[a-z]"
    nl_before          "$outputdir/$_devl" "</[a-z]"
    nl_after           "$outputdir/$_devl" '"[@a-zA-Z]*": [^,]*,'
    unify_time         "$outputdir/$_devl"
    replace_with       "$outputdir/$_devl" "$devldir" "/DIRECTORY"
    remove_from_file   "$outputdir/$_devl" '<!--.*-->'
    trim_in_file       "$outputdir/$_devl"
    remove_empty_lines "$outputdir/$_devl"

        command  "diff --ignore-trailing-space --ignore-space-change --ignore-blank-lines [FORMATOPTS]' $(trim1 $outputdir/$_orig) $(trim1 $outputdir/$_devl) > $(trim1 $outputdir/$_diff)"
    diff \
        --ignore-trailing-space \
        --ignore-space-change \
        --ignore-blank-lines \
        --unchanged-group-format='' \
        --old-group-format='<  %<' \
        --new-group-format='>  %>' \
        --changed-group-format='<> %<   %>' \
        "$outputdir/$_orig"  "$outputdir/$_devl" > "$outputdir/$_diff"
    if(($?)); then
        status=1
        error "[filediff:] \"$origdir/$file\" has differences compared to  "
        out "" "\"$devldir/$file\" besides the path specific differences"
        out "" ""
        out "" "The unified files are:"
        out "" "\"$outputdir/$_orig\""
        out "" "\"$outputdir/$_devl\""
        out "" ""
        out "" "See the differences file"
        out "" "\"$outputdir/$_diff\", where"
        out "" "    > is an added entry, "
        out "" "    < is a missing entry and"
        out "" "    <> is a changed entry"
        out "" "Content of differences file:"
        echo -ne "$RED"
        cat "$outputdir/$_diff"
        echo -ne "$NC"
        out "" "End of differences file"
        exit
    fi

    end_function
    return $status
  }
#
# :: Succeeds, if directories para1 and para2 don't differ deep
treediff() {
    start_function "$FUNCNAME $(trim2 $1)  $(trim2 $2)  $(trim2 $3)"
    local origdir="$1"
    local devldir="$2"
    local outputdir="$3"
    local status=0
    local _orig="orig_$(path2name $origdir).txt"
    local _devl="devl_$(path2name $devldir).txt"
    local _diff="$(path2name $devldir).diff"
    if [[ -f "$_orig" ]]; then  warn "$_orig exists"; fi
    if [[ -f "$_devl" ]]; then  warn "$_devl exists"; fi
    if [[ -f "$_diff" ]]; then  warn "$_diff exists"; fi

    push "$origdir"
        command  "tree -a . > $outputdir/$_orig"
    tree -a . > "$outputdir/$_orig"
    pop

    push "$devldir"
        command "tree -a . > $outputdir/$_devl"
    tree -a . > "$outputdir/$_devl"
    pop

        command  "diff --unchanged-group-format='' --old-group-format='<  %<' --new-group-format='>  %>' --changed-group-format='<> %<   %>'  $(trim1 $outputdir/$_orig) $(trim1 $outputdir/$_devl) > $(trim1 $outputdir/$_diff)"
    diff \
        --unchanged-group-format='' \
        --old-group-format='<  %<' \
        --new-group-format='>  %>' \
        --changed-group-format='<> %<   %>' \
        "$outputdir/$_orig" "$outputdir/$_devl" > "$outputdir/$_diff"
    if(($?)); then
        status=1
        error "[treediff:] \"$devldir\" has differences in entries to  "
        out "" "\"$origdir\" besides the test specific files and directories"
        out "" "See the differences file"
        out "" "\"$outputdir/$_diff\", where"
        out "" "    > is an added entry, "
        out "" "    < is a missing entry and"
        out "" "    <> is a changed entry"
        out "" "Content of differences file:"
        echo -ne "$RED"
        cat "$outputdir/$_diff"
        echo -ne "$NC"
        out "" "End of differences file"
    fi

    end_function
    return $status
  }
#
# :: Succeeds, if directories para1 and para2 don't differ
dirdiff() {
    start_function "$FUNCNAME $(trim2 $1)  $(trim2 $2)  $(trim2 $3)"
    local origdir="$1"
    local devldir="$2"
    local outputdir="$3"
    local status=0
    local ok_diff
    local _orig="orig_$(path2name $origdir).txt"
    local _devl="devl_$(path2name $devldir).txt"
    local _diff="$(path2name $devldir).diff"
    if [[ -f "$_orig" ]]; then  warn "$_orig exists"; fi
    if [[ -f "$_devl" ]]; then  warn "$_devl exists"; fi
    if [[ -f "$_diff" ]]; then  warn "$_diff exists"; fi

    push "$origdir"
        command  "ls -1A . > $outputdir/$_orig"
    ls -1A . > "$outputdir/$_orig"
    pop

    push "$devldir"
        command "ls -1A . > $outputdir/$_devl"
    ls -1A . > "$outputdir/$_devl"
    pop

        command  "diff --unchanged-group-format='' --old-group-format='<  %<' --new-group-format='>  %>' --changed-group-format='<> %<   %>' $(trim1 $outputdir/$_orig) $(trim1 $outputdir/$_devl) > $(trim1 $outputdir/$_diff)"
    diff --unchanged-group-format='' --old-group-format='<  %<' --new-group-format='>  %>' --changed-group-format='<> %<   %>' \
        "$outputdir/$_orig" "$outputdir/$_devl" > "$outputdir/$_diff"

    if(($?)); then
        status=1
        error "[dirdiff:] \"$devldir\" differs from  "
        out "" "\"$origdir\" "
        out "" "See the differences file"
        out "" "\"$outputdir/$_diff\", where"
        out "" "    > is an added entry, "
        out "" "    < is a missing entry and"
        out "" "    <> is a changed entry"
        out "" "Content of differences file:"
        echo -ne "$RED"
        cat "$outputdir/$_diff"
        echo -ne "$NC"
        out "" "End of differences file"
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
    vvout   "outputdir"  ":$outputdir"
    vvout   "VERBOSE"    ":$VERBOSE"
    vvout   "" ""
EXAMPLE
fi # _helpers_sourced
