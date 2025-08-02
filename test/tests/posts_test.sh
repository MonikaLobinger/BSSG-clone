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

vout "=========" "Loading posts_test.sh ================================================="
#
# ::
case_first_post_work() {      # for automatic execution "case_" at begin of line
    local scenario="work"         # exogenous for function header
    local case="first post"       # exogenous for function header
    # test setup definitions
      local tst_title="My first Post"
      local tst_content="My first content"
      setup() {
          setup_site "blog" "$_initial_blog_files"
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
      if((! st));then test_post   "blog" "$tst_title" "$tst_content"             ;st=$?; fi
      if((! st));then test_build  "blog" $_rebuild $_clean                       ;st=$?; fi

    return $st
  }
#
# ::
case_snd_post_commit() {      # for automatic execution "case_" at begin of line
    local scenario="commit"       # exogenous for function header
    local case="snd post"         # exogenous for function header
    # test setup definitions
      local tst_title="My second Post"
      local tst_content="My second content"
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
      if((! st));then test_post   "blog" "$tst_title" "$tst_content"             ;st=$?; fi
      if((! st));then test_build  "blog" $_rebuild $_clean                       ;st=$?; fi

    return $st
  }
#
# ::
case_first_draft_push() {     # for automatic execution "case_" at begin of line
    local scenario="push"         # exogenous for function header
    local case="first draft"      # exogenous for function header
    # test setup definitions
      local tst_title="My first Postdraft"
      local tst_content="JOUJOU\nOGIG"
      setup() {
          setup_site "blog" "$_initial_blog_files"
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
      if((! st));then test_post   "blog" "$tst_title" "$tst_content" $_draft     ;st=$?; fi
      if((! st));then test_build  "blog" $_rebuild $_clean                       ;st=$?; fi
      if((! st));then test_server "blog"                                         ;st=$?; fi

    return $st
  }
#
# ::
case_edit_draft_push() {      # for automatic execution "case_" at begin of line
    local scenario="push"         # exogenous for function header
    local case="edit draft"       # exogenous for function header
    # test setup definitions
      local drafttitle="My first Postdraft"
      local filename=env/blog/drafts/$(post_markdown_filename_from_title "$drafttitle")
      local old="JOUJOU"
      local new="Lets dance"
      setup() {
          local title1="My first Post"
          local content1="My first content"
          local content2="JOUJOU\nOGIG"
          setup_site "blog" "$_initial_blog_files"
          post       "blog" "$title1" "$content1"
          post       "blog" "$drafttitle" "$content2" $_draft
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
      if((! st));then test_post   "blog" "$filename" "$old" "$new"               ;st=$?; fi
      if((! st));then test_build  "blog" $_rebuild $_clean                       ;st=$?; fi
      if((! st));then test_server "blog"                                         ;st=$?; fi

    return $st
  }
#
