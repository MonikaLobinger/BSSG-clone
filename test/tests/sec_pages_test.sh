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
    _initial_blog_files="config.sh.local templates/header.html templates/footer.html"

vout "=========" "Loading sec_pages_test.sh ============================================="
#
# ::
case_first_sndpage_commit() { # for automatic execution "case_" at begin of line
    local scenario="commit"       # exogenous for function header
    local case="first sndpage"    # exogenous for function header
    # test setup definitions
      local tst_title="NochNeSeite"
      local tst_content="Riesiger Inhalt\ntotal wichtige Sachen\nAlles exklusiv"
      setup() {
          local title1="My first Post"
          local content1="My first content"
          setup_site "blog" "$_initial_blog_files"
          post       "blog" "$title1" "$content1"
          check_site "blog"; st=$?
        }
    # init lines - same for all cases in all files
      local test_file="$(basename "$BASH_SOURCE")"
      local st=0
      if ((!$(do_run "$scenario")));then 
          return $st; 
      fi
      setup
    # test commands
      if((! st));then test_page2  "blog" "$tst_title" "$tst_content" ;st=$?; fi
      if((! st));then test_build  "blog" $_rebuild $_clean                       ;st=$?; fi
      if((! st));then test_server "blog"                                         ;st=$?; fi

    return $st
  }
#
# ::
case_snd_sndpage_push() {     # for automatic execution "case_" at begin of line
    local scenario="push"         # exogenous for function header
    local case="second sndpage"   # exogenous for function header
    # test setup definitions
      local tst_title="Another Side"
      local tst_content="much important content\nbelieve me or not"
      setup() {
          local title1="My first Post"
          local content1="My first content"
          local title2="NochNeSeite"
          local content2="Riesiger Inhalt\ntotal wichtige Sachen\nAlles exklusiv"
          setup_site "blog" "$_initial_blog_files"
          post       "blog" "$title1" "$content1"
          page2      "blog" "$title2" "$content2"
          check_site "blog"; st=$?
        }
    # init lines - same for all cases in all files
      local test_file="$(basename "$BASH_SOURCE")"
      local st=0
      if ((!$(do_run "$scenario")));then 
          return $st; 
      fi
      setup
    # test commands
      if((! st));then test_page2  "blog" "$tst_title" "$tst_content" ;st=$?; fi
      if((! st));then test_build  "blog" $_rebuild $_clean                       ;st=$?; fi
      if((! st));then test_server "blog"                                         ;st=$?; fi

    return $st
  }
#