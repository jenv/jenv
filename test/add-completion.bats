#!/usr/bin/env bats

setup() {
  export JENV_ROOT="$BATS_TEST_TMPDIR/jenv"
  export PATH="$BATS_TEST_DIRNAME/../libexec:$PATH"
  mkdir "$JENV_ROOT"
  cd "$BATS_TEST_TMPDIR"
}

@test "jenv completions add preserves spaces in the directory prefix" {
  mkdir "Java Builds"
  touch "Java Backup"
  run jenv completions add "Java B"
  [ "$status" -eq 0 ]
  [ "$output" = "Java Builds/" ]
}

@test "jenv completions add handles absent and unmatched prefixes" {
  mkdir jdks
  run jenv completions add
  [ "$status" -eq 0 ]
  [[ "$output" = *"jdks/"* ]]

  run jenv completions add missing
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}
