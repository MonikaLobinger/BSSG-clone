if (( ! html_sourced )); then 
if ((FFF)); then echo "!!!!!!!!!!!!!!!!!!!!!!!!!! $VERBOSE          html.sh: $0"; fi
html_sourced=1
INDENT=4
blanks() {
    depth=$1
    printf -- ' %.0s' $(seq 1 $((depth * INDENT)) )
}

new_line() {
    newline=$1
    if(( newline )); then
        echo ""
    else
        echo -n ""
    fi
}

indent_lines() {
    depth=$1
    lines=$2
    indent=$(blanks $depth)

    while IFS= read -r line
    do
        echo "$indent$line"
    done <<< "$lines"
}

html_insert_block() {
    newline=$1
    block=$2
    new_line $newline
    echo "$block"
}
export -f html_insert_block

html_create_placeholder_menu_item() {
    newline=$1
    depth=$2
    url="$3"
    name="$4"

    new_line $newline
    echo "$(blanks $depth)<a href=\"${url}\">${name}</a>"
}
export -f html_create_placeholder_menu_item

html_create_placeholder_footer_item() {
    newline=$1
    depth=$2
    url="$3"
    name="$4"

    new_line $newline
    echo "$(blanks $depth)<a href=\"${url}\">${name}</a> &middot;"
}
export -f html_create_placeholder_footer_item

html_create_placeholder_css_link() {
    newline=$1
    depth=$2
    url="$3"

    new_line $newline
    echo "$(blanks $depth)<link rel=\"stylesheet\" href=\"$url\">"
}
export -f html_create_placeholder_css_link

html_create_block_tags() {
    segment="$1"
    url="$2"
    tag_slug="$3"
    tag="$4"
    indent=""
    indent2=$(blanks 1 )

    if [[ "$segment" == "START" ]]; then
        echo "$indent<div class=\"tags\">"
    elif  [[ "$segment" == "ENTRY" ]]; then
        new_line 1
        echo "$indent2<a href=\"$url/tags/$tag_slug/\" class=\"tag\">$tag</a>"
    elif [[ "$segment" == "END" ]]; then
        new_line 1
        echo "$indent</div>"
    fi
}
export -f html_create_block_tags

html_create_block_related_posts() {
    segment="$1"
    site_url="$2"
    post_url="$3"
    title="$4"
    desc="$5"
    indent=""
    indent2=$(blanks 1 )
    indent3=$(blanks 2 )
    indent4=$(blanks 3 )
    indent5=$(blanks 4 )

    if [[ "$segment" == "START" ]]; then
        msg_related_posts="$2"
        echo "$indent<section class=\"related-posts\">"
        echo "$indent2<h3>\"$msg_related_posts\"</h3>"
        echo "$indent2<div class=\"related-posts-list\">"
    elif  [[ "$segment" == "ENTRY" ]]; then
        new_line 1
        echo "$indent3<article class=\"related-post\">"
            echo "$indent4<h4><a href=\"${site_url}${post_url}\">$title</a></h4>"
            if [[ -n "$desc" ]]; then
                echo "$indent4<p>"
                echo "${indent5}${desc}"
                echo "$indent4</p>"
            fi
        echo "$indent3</article>"
    elif [[ "$segment" == "END" ]]; then
        new_line 1
        echo "$indent2</div>"
        echo "$indent</section>"
    fi
}
export -f html_create_block_related_posts

html_create_block_meta_post() {
    segment="$1"
    msg_published_on="$2"
    date="$3"
    formatted_date="$4"
    msg_by="$5"
    author="$6"
    reading_time="$7"
    msg_updated_on="$8"
    lastmod="$9"
    formatted_lastmod="${10}"
    indent=""
    indent2=$(blanks 1 )
    indent3=$(blanks 2 )

    echo "$indent<div class=\"page-meta\">"
    echo "$indent2<p class=\"meta\">"
    echo "${indent3}${msg_published_on}: "
    echo "${indent3}<time datetime=\"$date\">$formatted_date</time>"
    echo "${indent3}${msg_by} <strong>$author</strong>"
    echo "$indent2</p>"
    echo "$indent2<p class=\"meta reading-time\">"
    if [ "$formatted_date" != "$formatted_lastmod" ]; then
        echo "${indent3}${msg_updated_on}: <time datetime=\"$lastmod\">$formatted_lastmod</time> &bull; "
    fi
    echo "${indent3}${reading_time}"
    echo "$indent2</p>"
    echo "$indent</div>"
}
export -f html_create_block_meta_post

html_create_block_image() {
    segment="$1"
    url="$2"
    alt="$3"
    caption="$4"
    indent=""
    indent2=$(blanks 1 )
    indent3=$(blanks 2 )

    echo "$indent<div class=\"featured-image\">"
    echo "${indent2}<img src=\"$url\" alt=\"$alt\">"
    echo "$indent2<div class=\"image-caption\">"
    echo "${indent3}${caption}"
    echo "$indent2</div>"
    echo "$indent</div>"
}
export -f html_create_block_image

html_create_final_page() {
    title="$1"
    content="$2"
    depth=3
    depth2=$(( depth + 1 ))
    indent=$(blanks $depth)
    indent2=$(blanks $depth2)

    new_line 1
    echo "$indent<article class=\"page\">"
    echo "${indent2}<h1>$title</h1>"
    if [ -n  "$content" ]; then
        new_line 1
        echo "$indent2<!-- BSSGBLOCK CONTENT -->"
        echo "$(indent_lines $depth2 "$content")"
    fi
    echo "$indent</article>"
}
export -f html_create_final_page

html_create_final_post() {
    title="$1"
    content="$2"
    meta="$3"
    image="$4"
    tags="$5"
    related="$6"
    depth=3
    depth2=$(( depth + 1 ))
    indent=$(blanks $depth)
    indent2=$(blanks $depth2)

    new_line 1
    echo "$indent<article class=\"post\">"
    echo "${indent2}<h1>$title</h1>"
    if [ -n  "$meta" ]; then
        new_line 1
        echo "$indent2<!-- BSSGBLOCK META -->"
        echo "$(indent_lines $depth2 "$meta")"
    fi
    if [ -n  "$image" ]; then
        new_line 1
        echo "$indent2<!-- BSSGBLOCK IMAGE -->"
        echo "$(indent_lines $depth2 "$image")"
    fi
    if [ -n  "$content" ]; then
        new_line 1
        echo "$indent2<!-- BSSGBLOCK CONTENT -->"
        echo "$(indent_lines $depth2 "$content")"
    fi
    if [ -n  "$tags" ]; then
        new_line 1
        echo "$indent2<!-- BSSGBLOCK TAGS -->"
        echo "$(indent_lines $depth2 "$tags")"
    fi
    if [ -n  "$related" ]; then
        new_line 1
        echo "$indent2<!-- BSSGBLOCK RELATED -->"
        echo "$(indent_lines $depth2 "$related")"
    fi
    echo "$indent</article>"
}
export -f html_create_final_post

html_create_placeholder_block_page_schema_json_ld() {
    newline=$1
    depth=$2
    page_title="$3"
    page_url="$4"
    site_title="$5"
    site_url="$6"
    indent=$(blanks $depth)
    indent2=$(blanks $(( depth + 1 )) )
    indent3=$(blanks $(( depth + 2 )) )
    
    new_line $newline
    printf "$indent<script type=\"application/ld+json\"> {
$indent2\"@context\": \"https://schema.org\",
$indent2\"@type\": \"WebPage\",
$indent2\"name\": \"%s\",
$indent2\"url\": \"%s\",
$indent2\"isPartOf\": {
$indent3\"@type\": \"WebSite\",
$indent3\"name\": \"%s\",
$indent3\"url\": \"%s\"
$indent2}
$indent} </script>" \
    "$(echo "$page_title" | sed 's/"/\"/g')" \
    "$page_url" \
    "$site_title" \
    "$site_url"
}
export -f html_create_placeholder_block_page_schema_json_ld

html_create_placeholder_block_post_schema_json_ld() {
    newline=$1
    depth=$2
    page_title="$3"
    iso_date="$4"
    iso_lastmod_date="$5"
    author_name="$6"
    author_email="$7"
    site_title="$8"
    site_url="$9"
    meta_desc="${10}"
    page_url="${11}"
    image_url="${12}"
    indent=$(blanks $depth)
    indent2=$(blanks $(( depth + 1 )) )
    indent3=$(blanks $(( depth + 2 )) )
    indent4=$(blanks $(( depth + 3 )) )

    new_line $newline
    # sed 's/"/\\"/g'
    # ?? or ??
    # sed 's/"/\"/g'
    title="$(echo "$page_title" | sed 's/"/\"/g')"
    desc="$(echo "$meta_desc" | sed 's/"/\"/g')"
    echo "$indent<script type=\"application/ld+json\"> {"
    echo "$indent2\"@context\": \"https://schema.org\","
    echo "$indent2\"@type\": \"Article\","
    echo "$indent2\"headline\": \"$title\","
    echo "$indent2\"datePublished\": \"$iso_date\","
    echo "$indent2\"dateModified\": \"$iso_lastmod_date\","
    echo "$indent2\"author\": {,"
    echo "$indent3\"@type\": \"Person\","
    echo "$indent3\"name\": \"$author_name\","
    if [ -n "$author_email" ]; then
        echo "$indent3\"email\": \"$author_email\","
    fi
    echo "$indent2},"
    echo "$indent2\"publisher\": {"
    echo "$indent3\"@type\": \"Organization\","
    echo "$indent3\"name\": \"$site_title\","
    echo "$indent3\"logo\": {"
    echo "$indent4\"@type\": \"ImageObject\","
    echo "$indent4\"url\": \"$site_url/logo.png\""
    echo "$indent3}"
    echo "$indent2},"
    echo "$indent2\"description\": \"$desc\","
    echo "$indent2\"mainEntityOfPage\": {"
    echo "$indent3\"@type\": \"WebPage\","
    echo "$indent3\"@id\": \"${site_url}${page_url}\""
    echo "$indent2}"
    if [ -n "$image_url" ]; then
        echo "$indent2\"image\": {"
        echo "$indent3\"@type\": \"ImageObject\","
        echo "$indent3\"url\": \"$image_url\" "
        echo "$indent2}"
    fi
    echo "$indent} </script>"

}
export -f html_create_placeholder_block_post_schema_json_ld

fi # html_sourced