if (( ! html_sourced )); then 
if ((FFF)); then echo "!!!!!!!!!!!!!!!!!!!!!!!!!! $VERBOSE          html.sh: $0"; fi
html_sourced=1
INDENT=4
blanks() {
    local depth=$1
    printf -- ' %.0s' $(seq 1 $((depth * INDENT)) )
}

new_line() {
    local newline=$1
    if(( newline )); then
        echo ""
    else
        echo -n ""
    fi
}

indent_lines() {
    local depth=$1
    local lines=$2
    local line
    local indent=$(blanks $depth)

    while IFS= read -r line
    do
        echo "$indent$line"
    done <<< "$lines"
}

html_insert_block() {
    local newline=$1
    local block=$2
    new_line $newline
    echo "$block"
}
export -f html_insert_block

html_create_placeholder_menu_item() {
    local newline=$1
    local depth=$2
    local url="$3"
    local name="$4"
    local indent=$(blanks $depth)

    new_line $newline
    echo "$indent<a href=\"${url}\">${name}</a>"
}
export -f html_create_placeholder_menu_item

html_create_placeholder_footer_item() {
    local newline=$1
    local depth=$2
    local url="$3"
    local name="$4"
    local add_middot="${5:-1}"
    local indent=$(blanks $depth)

    new_line $newline
    echo -n "$indent<a href=\"${url}\">${name}</a>"
    if ((add_middot)); then
        echo " &middot;"
    else
        echo ""
    fi
}
export -f html_create_placeholder_footer_item

html_create_placeholder_css_link() {
    local newline=$1
    local depth=$2
    local url="$3"
    local indent=$(blanks $depth)

    new_line $newline
    echo "$indent<link rel=\"stylesheet\" href=\"$url\">"
}
export -f html_create_placeholder_css_link

html_create_placeholder_block_simple_schema_json_ld() {
    local newline=$1
    local depth=$2 depth2=$((depth+1)) depth3=$((depth+2))
    local page_type="$3"
    local page_title="$4"
    local page_desc="$5"
    local page_url="$6"
    local site_title="$7"
    local site_url="$8"
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3)
    
    # sed 's/"/\\"/g'  ?? or ?? sed 's/"/\"/g'
    local title="$(echo "$page_title" | sed 's/"/\"/g')"
    new_line $newline
    echo "$indent<script type=\"application/ld+json\"> {"
        echo "$indent2\"@context\": \"https://schema.org\","
        echo "$indent2\"@type\": \"$page_type\","
        echo "$indent2\"name\": \"$title\","
        if [ -n "$page_desc" ]; then 
        echo "$indent2\"description\": \"$page_desc\","
        fi
        echo "$indent2\"url\": \"$page_url\","
        echo "$indent2\"isPartOf\": {"
            echo "$indent3\"@type\": \"WebSite\","
            echo "$indent3\"name\": \"$site_title\","
            echo "$indent3\"url\": \"$site_url\""
        echo "$indent2}"
    echo "$indent} </script>"
}
export -f html_create_placeholder_block_simple_schema_json_ld

html_create_placeholder_block_index_schema_json_ld() {
    local newline=$1
    local depth=$2 depth2=$((depth+1)) depth3=$((depth+2))
    local page_type="$3"
    local page_title="$4"
    local page_desc="$5"
    local page_url="$6"
    local search="$7"
    local site_title="$8"
    local site_url="$9"
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3)
    
    # sed 's/"/\\"/g'  ?? or ?? sed 's/"/\"/g'
    local title="$(echo "$page_title" | sed 's/"/\"/g')"
    new_line $newline
    echo "$indent<script type=\"application/ld+json\"> {"
        echo "$indent2\"@context\": \"https://schema.org\","
        echo "$indent2\"@type\": \"$page_type\","
        echo "$indent2\"name\": \"$title\","
        echo "$indent2\"description\": \"$page_desc\","
        echo "$indent2\"url\": \"$page_url\","
        echo "$indent2\"potentialAction\": {"
            echo "$indent3\"@type\": \"SearchAction\","
            echo "$indent3\"target\": \"$search\","
            echo "$indent3\"query-input\": \"required name=search_term_string\""
        echo "$indent2},"
        echo "$indent2\"publisher\": {"
            echo "$indent3\"@type\": \"Organization\","
            echo "$indent3\"name\": \"$site_title\","
            echo "$indent3\"url\": \"$site_url\""
        echo "$indent2}"
    echo "$indent} </script>"
}
export -f html_create_placeholder_block_index_schema_json_ld

html_create_placeholder_block_post_schema_json_ld() {
    local newline=$1
    local depth=$2 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) 
    local page_title="$3"
    local iso_date="$4"
    local iso_lastmod_date="$5"
    local author_name="$6"
    local author_email="$7"
    local site_title="$8"
    local site_url="$9"
    local meta_desc="${10}"
    local page_url="${11}"
    local image_url="${12}"
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4)

    new_line $newline
    # sed 's/"/\\"/g'
    # ?? or ??
    # sed 's/"/\"/g'
    local title="$(echo "$page_title" | sed 's/"/\"/g')"
    local desc="$(echo "$meta_desc" | sed 's/"/\"/g')"
    echo "$indent<script type=\"application/ld+json\"> {"
        echo "$indent2\"@context\": \"https://schema.org\","
        echo "$indent2\"@type\": \"Article\","
        echo "$indent2\"headline\": \"$title\","
        echo "$indent2\"datePublished\": \"$iso_date\","
        echo "$indent2\"dateModified\": \"$iso_lastmod_date\","
        echo "$indent2\"author\": {"
            echo "$indent3\"@type\": \"Person\","
            echo -n "$indent3\"name\": \"$author_name\""
            if [ -n "$author_email" ]; then
                echo ","
                echo "$indent3\"email\": \"$author_email\""
            else
                echo ""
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
        echo -n "$indent2}"
        if [ -n "$image_url" ]; then
        echo ","
        echo "$indent2\"image\": {"
            echo "$indent3\"@type\": \"ImageObject\","
            echo "$indent3\"url\": \"$image_url\" "
        echo "$indent2}"
        else
            echo ""
        fi
    echo "$indent} </script>"
}
export -f html_create_placeholder_block_post_schema_json_ld

html_create_block_tags() {
    local segment="$1"
    local depth=0 depth2=$((depth+1))
    local indent=$(blanks $depth) indent2=$(blanks $depth2)

    if [[ "$segment" == "START" ]]; then
        echo "$indent<div class=\"tags\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local name="$3"
        new_line 1
        echo "$indent2<a href=\"$url\" class=\"tag\">$name</a>"
    elif [[ "$segment" == "END" ]]; then
        new_line 1
        echo "$indent</div>"
    fi
}
export -f html_create_block_tags

html_create_block_related_posts() {
    local segment="$1"
    local depth=0 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)

    if [[ "$segment" == "START" ]]; then
        local msg="$2"
        echo "$indent<section class=\"related-posts\">"
        echo "$indent2<h3>\"$msg\"</h3>"
        echo "$indent2<div class=\"related-posts-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local title="$3"
        local desc="$4"
        new_line 1
        echo "$indent3<article class=\"related-post\">"
            echo "$indent4<h4><a href=\"$url\">$title</a></h4>"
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
    local segment="$1"
    local msg_published_on="$2"
    local date="$3"
    local formatted_date="$4"
    local msg_by="$5"
    local author="$6"
    local reading_time="$7"
    local msg_updated_on="$8"
    local lastmod="$9"
    local formatted_lastmod="${10}"
    local depth=0 depth2=$((depth+1)) depth3=$((depth+2))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3)

    echo "$indent<div class=\"page-meta\">"
    echo "$indent2<p class=\"meta\">${msg_published_on}: "
    echo "${indent3}<time datetime=\"$date\">$formatted_date</time> ${msg_by}"
    echo "${indent3}<strong>$author</strong>"
    echo "$indent2</p>"
    echo -n "$indent2<p class=\"meta reading-time\">"
    if [ "$formatted_date" != "$formatted_lastmod" ]; then
        echo -n "${msg_updated_on}: <time datetime=\"$lastmod\">$formatted_lastmod</time> &bull; "
    fi
    echo -n "${reading_time}"
    echo "</p>"
    echo "$indent</div>"
}
export -f html_create_block_meta_post

html_create_block_image() {
    local segment="$1"
    local url="$2"
    local alt="$3"
    local caption="$4"
    local depth=0 depth2=$((depth+1)) depth3=$((depth+2))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3)

    echo "$indent<div class=\"featured-image\">"
    echo "${indent2}<img src=\"$url\" alt=\"$alt\">"
    echo "$indent2<div class=\"image-caption\">"
    echo "${indent3}${caption}"
    echo "$indent2</div>"
    echo "$indent</div>"
}
export -f html_create_block_image

html_create_final_page() {
    local title="$1"
    local content="$2"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) 
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3)

    new_line 1
    echo "$indent<article class=\"page\">"
    echo "${indent2}<h1>$title</h1>"
    echo "${indent2}<div class=\"page-content\">"
    if [ -n  "$content" ]; then
        new_line 1
        echo "$indent3<!-- BSSGBLOCK CONTENT -->"
        echo "$(indent_lines $depth3 "$content")"
    fi
    echo "${indent2}</div>"
    echo "$indent</article>"
}
export -f html_create_final_page

html_create_final_post() {
    local title="$1"
    local content="$2"
    local meta="$3"
    local image="$4"
    local tags="$5"
    local related="$6"
    local depth=3 depth2=$((depth+1))
    local indent=$(blanks $depth) indent2=$(blanks $depth2)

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

html_create_main_archive_index() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)

    if [[ "$segment" == "START" ]]; then
        local title="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK MAIN_ARCHIVE_INDEX -->"
        echo "${indent}<h1>$title</h1>"
        echo "${indent}<div class=\"archives-list year-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
            local url="$2"
            local title="$3"
            echo "${indent2}<h2><a href=\"$url\">$title</a></h2>"
            echo "${indent2}<ul class=\"month-list-detailed\">" 
    elif [[ "$segment" == "SUBENTRY" ]]; then
                local url="$2"
                local name="$3"
                local cnt="$4"
                local show_posts="$5"
                if (( show_posts )); then
                echo "$indent3<li>"
                    echo "$indent4<a href=\"$url\">$name ($cnt)</a>"
                    echo "$indent4<ul class=\"post-list-condensed-inline\">"
                else
                echo "$indent3<li><a href=\"$url\">$name ($cnt)</a></li>"
                fi
    elif [[ "$segment" == "SUBSUBENTRY" ]]; then
                        local url="$2"
                        local date="$3"
                        local name="$4"
                        echo "$indent5<li><a href=\"$url\">[$date] $name</a></li>"
    elif [[ "$segment" == "ENDSUBENTRY" ]]; then
                    echo "$indent4</ul>"
                echo "$indent3</li>"
    elif [[ "$segment" == "ENDENTRY" ]]; then
            echo "$indent2</ul>"
    elif [[ "$segment" == "END" ]]; then
        echo "$indent</div>"
    fi

}
export -f html_create_main_archive_index

html_create_year_archive_index() {
    local segment="$1"
    local depth=3 depth2=$((depth+1))
    local indent=$(blanks $depth) indent2=$(blanks $depth2)

    if [[ "$segment" == "START" ]]; then
        local title="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK YEAR_ARCHIVE_INDEX -->"
        echo "${indent}<h1>$title</h1>"
        echo "${indent}<ul class=\"month-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local name="$3"
        local cnt="$4"
        echo "${indent2}<li><a href=\"$url\">$name ($cnt)</a></li>"
    elif [[ "$segment" == "END" ]]; then
        echo "$indent</ul>"
    fi
}
export -f html_create_year_archive_index

html_create_month_archive_index() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)

    if [[ "$segment" == "START" ]]; then
        local title="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK MONTH_ARCHIVE_INDEX -->"
        echo "${indent}<h1>$title</h1>"
        echo "${indent}<div class=\"posts-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local title="$3"
        local msg_published_on="$4"
        local date="$5"
        local msg_by="$6"
        local author="$7"
        echo "${indent2}<article>"
        echo "${indent3}<h3><a href=\"$url\">$title</a></h3>"
        echo "${indent3}<div class=\"meta\">$msg_published_on $date $msg_by <strong>$author</strong></div>"
    elif [[ "$segment" == "ENTRYIMAGE" ]]; then
        local post_url="$2"
        local image_url="$3"
        local alt_text="$4"
        local figcaption_content="$5"
        echo "${indent3}<figure class=\"featured-image tag-image\">"
        echo "${indent4}<a href=\"${post_url}\">"
        echo "${indent5}<img src=\"$image_url\" alt=\"$alt_text\" />"
        echo "${indent4}</a>"
        echo "${indent4}<figcaption>$figcaption_content</figcaption>"
        echo "${indent3}</figure>"
    elif [[ "$segment" == "ENTRYSUMMARY" ]]; then
        local description="$2"
        echo "${indent3}<div class=\"summary\">"
        echo "$(indent_lines $depth4 "$description")"
        echo "${indent3}</div>"
    elif [[ "$segment" == "ENDENTRY" ]]; then
        echo "${indent2}</article>"
    elif [[ "$segment" == "END" ]]; then
        echo "$indent</div>"
    fi
}

html_create_author_page() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)
    
    if [[ "$segment" == "START" ]]; then
        local msg_by="$2"
        local author="$3"
        local show_rss=$4
        local url="$5"
        local msg="$6"
        new_line 1
        echo "$indent<!-- BSSGBLOCK AUTHOR_PAGE -->"
        echo "${indent}<h1>$msg_by $author</h1>"
        if (( show_rss )); then
            echo "${indent}<p><a href=\"$url\">$msg</a></p>"
        fi
        echo "${indent}<div class=\"posts-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local title="$3"
        local date="$4"
        local formatted_date="$5"
        local description="$6"
        local image="$7"
        local image_caption="$8"
        new_line 1
        echo "${indent2}<article>"
        echo "${indent3}<h2><a href=\"$url\">$title</a></h2>"
        echo "${indent3}<div class=\"meta\">"
        echo "${indent4}<time datetime=\"$date\">$formatted_date</time>"
        echo "${indent3}</div>"
        if [ -n "$description" ]; then
            echo "${indent3}<p class=\"summary\">"
            echo "$(indent_lines $depth4 "$description")"
            echo "${indent3}</p>"
        fi
        if [ -n "$image" ]; then
            echo "${indent3}<div class=\"author-image\">"
            echo "${indent4}<img src=\"$image\" alt=\"$image_caption\" loading=\"lazy\">"
            echo "$(indent_lines $depth4 "$description")"
            echo "${indent3}</div>"
        fi

        echo "${indent2}</article>"
    elif [[ "$segment" == "END" ]]; then
        new_line 1
        echo "${indent}</div>"
    fi
}
export -f html_create_author_page

html_create_authors_index_page() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)
    
    if [[ "$segment" == "START" ]]; then
        local msg_authors="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK AUTHORS_INDEX -->"
        echo "${indent}<h1>$msg_authors</h1>"
        echo "${indent}<div class=\"tags-list\">" # Reuse tags styling
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local name="$3"
        local cnt="$4"
        new_line 1
        echo "${indent2}<a href=\"$url\">$name <span class=\"tag-count\">($cnt)</span></a>"
    elif [[ "$segment" == "END" ]]; then
        new_line 1
        echo "${indent}</div>"
    fi
}
export -f html_create_authors_index_page

html_create_single_tags_page() {
    segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)
    
    if [[ "$segment" == "START" ]]; then
        local msg_tag="$2"
        local tag="$3"
        new_line 1
        echo "$indent<!-- BSSGBLOCK SINGLE_TAG_PAGE -->"
        echo "${indent}<h1>$msg_tag: $tag</h1>"
        echo "${indent}<div class=\"posts-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        new_line 1
        local url="$2"
        local title="$3"
        local msg_date="$4"
        local date="$5"
        local msg_author="$6"
        local author="$7"
        echo "${indent2}<article>"
        echo "${indent3}<h3><a href=\"$url\">$title</a></h3>"
        echo "${indent3}<div class=\"meta\">$msg_date $date $msg_author <strong>$author</strong></div>"
    elif [[ "$segment" == "ENTRYIMAGE" ]]; then
        local post_url="$2"
        local image_url="$3"
        local alt_text="$4"
        local figcaption_content="$5"
        echo "${indent3}<figure class=\"featured-image tag-image\">"
        echo "${indent4}<a href=\"${post_url}\">"
        echo "${indent5}<img src=\"$image_url\" alt=\"$alt_text\" />"
        echo "${indent4}</a>"
        echo "${indent4}<figcaption>$figcaption_content</figcaption>"
        echo "${indent3}</figure>"
    elif [[ "$segment" == "ENTRYSUMMARY" ]]; then
        local description="$2"
        echo "${indent3}<div class=\"summary\">"
        echo "$(indent_lines $depth4 "$description")"
        echo "${indent3}</div>"
    elif [[ "$segment" == "ENDENTRY" ]]; then
        echo "${indent2}</article>"
    elif [[ "$segment" == "END" ]]; then
        local url="$2"
        local msg="$3"
        new_line 1
        echo "${indent}</div>"
        echo "${indent}<p><a href=\"$url\">$msg</a></p>"
    fi
}
export -f html_create_single_tags_page

html_create_tags_index_page() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)
    
    if [[ "$segment" == "START" ]]; then
        local msg_tags="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK TAGS_INDEX -->"
        echo "${indent}<h1>$msg_tags</h1>"
        echo "${indent}<div class=\"tags-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local name="$3"
        local cnt="$4"
        echo "${indent2}<a href=\"$url\">$name <span class=\"tag-count\">($cnt)</span></a>"
    elif [[ "$segment" == "END" ]]; then
        echo "${indent}</div>"
    fi
}
export -f html_create_tags_index_page

html_create_pages_index() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)
    
    if [[ "$segment" == "START" ]]; then
        local msg_pages="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK PAGES_INDEX -->"
        echo "${indent}<h1>$msg_pages</h1>"
        echo "${indent}<div class=\"posts-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local title="$3"
        echo "$indent2<article>"
        echo "${indent3}<h3><a href=\"$url\">$title</a></h3>"
        echo "$indent2</article>"
    elif [[ "$segment" == "END" ]]; then
        echo "${indent}</div>"
    fi
}
export -f html_create_pages_index

html_create_custom_index() {
    local segment="$1"
    local depth=3 depth2=$((depth+1)) depth3=$((depth+2)) depth4=$((depth+3)) depth5=$((depth+4))
    local indent=$(blanks $depth) indent2=$(blanks $depth2) indent3=$(blanks $depth3) indent4=$(blanks $depth4) indent5=$(blanks $depth5)
    
    if [[ "$segment" == "START" ]]; then
        local msg_posts="$2"
        new_line 1
        echo "$indent<!-- BSSGBLOCK PAGES_INDEX -->"
        echo "${indent}<h1>$msg_posts</h1>"
        echo "${indent}<div class=\"posts-list\">"
    elif [[ "$segment" == "ENTRY" ]]; then
        local url="$2"
        local title="$3"
        local msg_published_on="$4"
        local date="$5"
        local msg_by="$6"
        local author="$7"
        echo "$indent2<article>"
        echo "${indent3}<h3><a href=\"$url\">$title</a></h3>"
        echo "${indent3}<div class=\"meta\">$msg_published_on $date ${author_name:+$msg_by $author_name}</div>"
    elif [[ "$segment" == "ENTRYIMAGE" ]]; then
        local post_url="$2"
        local image_url="$3"
        local alt_text="$4"
        local img_title="$5"
        echo "${indent3}<div class=\"featured-image index-image\">"
        echo "${indent4}<a href=\"$post_url\">"
        echo "${indent5}<img src=\"$image_url\" alt=\"$alt_text\" title=\"$img_title\" />"
        echo "${indent4}</a>"
        echo "${indent3}</div>"
    elif [[ "$segment" == "ENTRYSUMMARY" ]]; then
        local description="$2"
        echo "${indent3}<div class=\"summary\">"
        echo "$(indent_lines $depth4 "$description")"
        echo "${indent3}</div>"
    elif [[ "$segment" == "ENDENTRY" ]]; then
        echo "$indent2</article>"
    elif [[ "$segment" == "END" ]]; then
        echo "${indent}</div>"
    elif [[ "$segment" == "PAGSTART" ]]; then
        echo "${indent}<div class=\"pagination\">"
    elif [[ "$segment" == "PAGPREV" ]]; then
        local url="$2"
        local msg="$3"
        echo "$indent2<a href=\"$url\" class=\"prev\">&laquo; $msg</a>"
    elif [[ "$segment" == "PAGCURR" ]]; then
        local info="$2"
        echo "$indent2<span class=\"page-info\">$info</span>"
    elif [[ "$segment" == "PAGNEXT" ]]; then
        local url="$2"
        local msg="$3"
        echo "$indent2<a href=\"$url\" class=\"next\">$msg &raquo;</a>"
    elif [[ "$segment" == "PAGEND" ]]; then
        echo "${indent}</div>"
    fi
}
export -f html_create_custom_index
fi # html_sourced