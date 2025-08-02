#!/usr/bin/env bash
# Sources
    . ./test/scripts/_helpers.sh
    . ./test/scripts/check_site.sh
    . ./test/scripts/setup_site.sh
    . ./test/scripts/command_build.sh
    . ./test/scripts/command_page.sh
    . ./test/scripts/command_post.sh
    . ./test/scripts/command_server.sh
#
# Globals
    _initial_site_files="config.sh.local templates/header.html templates/footer.html"

vout "=========" "Loading blog32_posts_test.sh =========================================="
#
# ::
case_32_posts_push() {    # for automatic execution "case_" at begin of line
    local scenario="push"         # exogenous for function header
    local case="32 posts"         # exogenous for function header
    # test setup definitions
      setup() {
          setup_site "blog32" "$_initial_site_files"
          cp ./test/prefabricated/src/post{01..32}.md "$ORIGDIR"/env/blog32/src
          cp ./test/prefabricated/src/post{01..32}.md "$DEVLDIR"/env/blog32/src
          check_site "blog32"; st=$?
        }
    # init lines - same for all cases in all files
      local test_file="$(basename "$BASH_SOURCE")"
      local st=0
      if ((!$(do_run "$scenario")));then 
          return $st; 
      fi
      setup
    # test commands
      if((! st));then test_build  "blog32" $_rebuild $_clean ;st=$?; fi
      if((! st));then test_server "blog32"                   ;st=$?; fi

    return $st
  }
#
# ::
case_32_posts_time() {    # for automatic execution "case_" at begin of line
    local scenario="time"         # exogenous for function header
    local case="dur 32 posts"     # exogenous for function header
    # test setup definitions
      setup() {
          setup_site "blog32" "$_initial_site_files"
          cp ./test/prefabricated/src/post{01..32}.md "$ORIGDIR"/env/blog32/src
          cp ./test/prefabricated/src/post{01..32}.md "$DEVLDIR"/env/blog32/src
          check_site "blog32"; st=$?
        }
    # init lines - same for all cases in all files
      local test_file="$(basename "$BASH_SOURCE")"
      local st=0
      if ((!$(do_run "$scenario")));then 
          return $st; 
      fi
      setup
    # test commands
      if((! st));then time_build  "blog32" $_rebuild    $_clean    ;st=$?; fi
      if((! st));then time_build  "blog32" $_no_rebuild $_no_clean ;st=$?; fi
      if((! st));then time_build  "blog32" $_rebuild    $_clean    ;st=$?; fi

    return $st
  }
#