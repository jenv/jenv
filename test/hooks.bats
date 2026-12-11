#!/usr/bin/env bats

setup() {
  jenv_source="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  export PATH="$jenv_source/libexec:$PATH"
  export JENV_ROOT="$BATS_TEST_TMPDIR/jenv"
  export JENV_VERSION=demo
  export JENV_TEST_JAVA="$BATS_TEST_TMPDIR/replacement-java"

  first="$BATS_TEST_TMPDIR/first hook path"
  second="$BATS_TEST_TMPDIR/second"
  export JENV_HOOK_PATH="$first:$second"
  mkdir -p "$first/which" "$second/which" "$JENV_ROOT/versions/demo/bin"
  printf '#!/usr/bin/env bash\nexit 0\n' > "$JENV_TEST_JAVA"
  chmod +x "$JENV_TEST_JAVA"
  printf '%s\n' 'JENV_COMMAND_PATH="$JENV_TEST_JAVA"' > "$first/which/replace command.bash"
  printf '%s\n' ':' > "$second/which/keep.bash"
}

@test "hooks preserves spaces in entries of the colon-delimited search path" {
  run jenv hooks which
  [ "$status" -eq 0 ]
  [ "$output" = "$first/which/replace command.bash"$'\n'"$second/which/keep.bash" ]
}

@test "which loads a hook whose filename contains spaces" {
  run jenv which java
  [ "$status" -eq 0 ]
  [ "$output" = "$JENV_TEST_JAVA" ]
}
