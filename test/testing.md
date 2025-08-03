# Testing

> [!IMPORTANT]
> Correct [error](#correction-in-bssg-version-0320) in BSSG Version 0.32.0 in `ORIDIR`, otherwise nearly all tests will fail.

![most simple test](resources/most_simple_test.png)

With the test command `tst` output of changed scripts can be automatically compared with output of an other BSSG. The command `tst` has to be called from within the BSSG directory.

All test files are in directory `./test`, besides the softlink `tst`, which links to `./test/test.sh`. At line 8 the 2nd BSSG has to be set as value of `ORIGDIR` (original BSSG directory). The current BSSG is referenced as `DEVLDIR` (development BSSG directory).

The tests create output in `ORIGDIR/env`, `DEVLDIR/env` and `DEVLDIR/test/differ`. Both `env` directories should be the same besides ignorable differences, as e.g. current time, line breaks or html comments. Other differences are reported as errors and logged in file `DEVLDIR/errors/errors.log`. 

When starting the command `tst` everything in `ORIGDIR/env` and `DEVLDIR/env` is 
deleted.  This is not done at the end of the command, so the output of the last test can be reviewed. Additionally, if a test fails because of differences both `env` directories of this test are copied to subdirectories of DEVLDIR/errors/env/orig, resp DEVLDIR/errors/env/devl. So exactly the environments in which the differences occur are preserved.

## tst command cli
The command `tst` can be called without any arguments, than it will run [scenario](#scenario) "work" in [configuration](#configuration) "DEFAULT".

```
Usage: ./tst [options] [scenario]
```
### Option help
```
Usage: ./tst -h
Usage: ./tst --help
```
Shows help screen and exits.
### Option verbose
```
Usage: ./tst -v [options] [scenario]
Usage: ./tst --verbose [options] [scenario]
Usage: ./tst -vv [options] [scenario]
...
Usage: ./tst -vvvvv [options] [scenario]
```
Increases value of variable `VERBOSE`. This option can be repeated. If `VERBOSE` is greater than 0 success and warning messages are shown. If `VERBOSE` is greater than 1 info messages are shown. 

Additionally function calls are shown in depth depending on value of `VERBOSE`.

Default verbosity is 0. Then only error messages are shown and basic test output, as in the picture at the beginning of this document.
#### Verbosity of 1
![Verbosity 1](resources/verbose1.png)
#### Verbosity of 3
![Verbosity 3](resources/verbose3.png)
### Option silent
```
Usage: ./tst -s [options] [scenario]
Usage: ./tst --silent [options] [scenario]
```
Resets value of variable `VERBOSE` to 0. If both options `silent` and `verbose` are used, the latter wins.
### Option dry
```
Usage: ./tst -d -v [options] [scenario]
Usage: ./tst --dry --verbose [options] [scenario]
```
Sets value of variable `DRY` to 1. This option is only useful if `VERBOSE` is set. 

In dry mode most commands are not executed. Especially diff or rm commands are not executed. On the other hand directories are created. warning and success messages are not printed in dry mode.

![Dry](resources/dry.png)
### Option list
```
Usage: ./tst -l
Usage: ./tst --list
```
Lists available [configurations](#configuration) and exits. The Number of the configuration is the number in columns 2 and 3. 

![List](resources/list.png)
### Option Config Dialog
```
Usage: ./tst -C [options] [scenario]
Usage: ./tst --Config [options] [scenario]
```
Shows a dialog, in which the [configurations](#configuration) can be selected, in which the tests should run. 

![Configurations Dialog](resources/cfgdlg.png)
### Option config number
```
Usage: ./tst -c <no> [options] [scenario]
Usage: ./tst --config <no> [options] [scenario]
```
Adds the configuration `<no>` to the list of [configurations](#configuration) in which the tests will run. The configuration 0 is the default configuration. It can be only deselected using the [config dialog](#option-config-dialog). 

Be careful, non existing numbers will execute the tests in default configuration 0. There will be no warning.
### Argument scenario
The first (and only) argument specifies, which [scenario](#scenario) will run. The default scenario is "work". The value has to be one of: `work commit push deploy manual time`. With a wrong scenario an error message is shown and command exits.
![wrong scenario](resources/wrongscen.png)
## running command
When a test runs its name is displayed. If it succeeds a check mark is appended to its name and then next test will run.
![running](resources/running.png)
### Failures
The `tst` command does not stop on failing tests. Failing tests will be marked. After all tests for all configurations did run the error file ./test/errors/errors.log is printed out.
![Failures](resources/failure.png)

### Random errors
Sometimes a test fails on one run and succeeds in a next run where no code has
changed. May be this is due to variables which are not declared local in original BSSG or it is a sorting issue of posts/pages with the same creation time.
## Structure
Test commands are called in test cases. A test case has a scenario assigned. A test suite are all test cases in a tests directory. We have only one tests directory: ./test/tests. We have only one suite.

When starting the tst command all tst cases of the suite  with the scenario or contained scenarios will run in each selected configuration. Are 3 configurations selected, the suite will run 3 times. It will run all the three times with the same scenario.
### Command
A test command is basically a bssg.sh command executed on both environments - the original bssg and the development bssg. Then the resulting environments are compared which makes the test.

It is a bit more complicated, as some commands require additional actions, e.g. kill the server after some time or simulate editing of a draft.
### Test case
A test case puts some commands together, e.g. posting and rebuilding. Or adding many prefabricated posts and build and start the server. The test cases are in files in the directory `test/tests`. 

They will be found and started automatically using eval if the name of the case definition (which is a function) starts with `case_` and the function definition starts at the beginning of the line.
### Scenario
Executing all test cases will take quite a time. During development one wants to test often but simple. Assigning the scenario "work" to only some short tests allows that.

#### Scenario deploy
The scenario "deploy" contains all tests of scenario "deploy" and those of scenarios "push", "commit" and "work".

Sometimes the timing for killing the server does not work. This is no problem.

![deploy](resources/deploy.png)

#### Scenario push
The scenario "push" contains all tests of scenario "push" and those of scenarios "commit" and "work".

![push](resources/push.png)

#### Scenario commit
The scenario "commit" contains all tests of scenario "commit" and those of scenario  "work".

![commit](resources/commit.png)

#### Scenario work
The scenario "work" contains all tests of scenario "work".

![work](resources/work.png)

#### Scenario manual
The scenario "manual" could be used to temporarily mark a singe test and execute it.

![manual](resources/manual.png)

#### Scenario time
The scenario "time" does not compare the environments, but prints out the build time.

![time](resources/time.png)
### Configuration
The tests use the configuration file `config.sh.local`. The default configuration uses it with the default values. Other configurations change one value or some values in the configuration file. Existing configurations can be listed with the -l or --list option.

Configurations can either be selected with the -C or --Config option, which displays a selection dialog. 
![Running multiple configurations](resources/run_configurations.png)
Or they can be selected with the -c or --config option, which can be applied more than once.
![Running multiple configurations](resources/run_configurations2.png)

## Temporary
### Correction in BSSG Version 0.32.0
There is an error in `ORIGDIR/scripts/build/generate_posts.sh`. The tests will
only succeed if this error is corrected.

Replace
```
  \"image\": {
    \"@type\": \"ImageObject\",
    \"url\": \"$image_url\"
  }}")
```
with
```
  \"image\": {
    \"@type\": \"ImageObject\",
    \"url\": \"$image_url\"
  \}}")
```

The difference is added backslash in the last of the four code lines above.
