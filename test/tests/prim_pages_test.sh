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

vout "=========" "Loading prim_pages_test.sh ============================================"
#
# ::
case_first_primpage_work() {  # for automatic execution "case_" at begin of line
    local scenario="work"         # exogenous for function header
    local case="first primpage"   # exogenous for function header
    # test setup definitions
      local tst_title="NochNeSeite"
      local tst_content="Riesiger Inhalt\ntotal wichtige Sachen\nAlles exklusiv"
      setup() {
          setup_site "site" "$_initial_site_files"
          check_site "site"; st=$?
        }
    # init lines - same for all cases in all files
      local test_file="$(basename "$BASH_SOURCE")"
      local st=0
      if ((!$(do_run "$scenario")));then 
          return $st; 
      fi
      setup
    # test commands
      if((! st));then test_page1  "site" "$tst_title" "$tst_content"             ;st=$?; fi
      if((! st));then test_build  "site" $_rebuild $_clean                       ;st=$?; fi

    return $st
  }
#
# ::
case_snd_primpage_commit() {  # for automatic execution "case_" at begin of line
    local scenario="commit"       # exogenous for function header
    local case="second primpage"  # exogenous for function header
    # test setup definitions
      local tst_title="Another Side"
      local tst_content="much important content\nbelieve me or not"
      setup() {
          local title1="NochNeSeite"
          local content1="Riesiger Inhalt\ntotal wichtige Sachen\nAlles exklusiv"
          setup_site "site" "$_initial_site_files"
          page1      "site" "$title1" "$content1"
          check_site "site"; st=$?
        }
    # init lines - same for all cases in all files
      local test_file="$(basename "$BASH_SOURCE")"
      local st=0
      if ((!$(do_run "$scenario")));then 
          return $st; 
      fi
      setup
    # test commands
      if((! st));then test_page1  "site" "$tst_title" "$tst_content"             ;st=$?; fi
      if((! st));then test_build  "site" $_rebuild $_clean                       ;st=$?; fi
      if((! st));then test_server "site"                                          ;st=$?; fi

    return $st
  }
#
