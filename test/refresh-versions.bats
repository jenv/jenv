#!/usr/bin/env bats

@test "refresh-versions replaces a spaced alias for a JDK path containing spaces" {
  jenv_source="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  export PATH="$jenv_source/libexec:$PATH"
  export JENV_ROOT="$BATS_TEST_TMPDIR/jenv"
  jdk="$BATS_TEST_TMPDIR/JDK with spaces"
  mkdir -p "$JENV_ROOT/versions" "$jdk/bin"

  cat > "$jdk/bin/java" <<'JAVA'
#!/usr/bin/env bash
printf '%s\n' 'openjdk version "23.0.1"' 'OpenJDK 64-Bit Server VM' >&2
JAVA
  chmod +x "$jdk/bin/java"
  ln -s "$jdk" "$JENV_ROOT/versions/old alias"
  touch -t 200001010000 "$JENV_ROOT/old alias.time"

  run jenv refresh-versions

  [ "$status" -eq 0 ]
  [ ! -L "$JENV_ROOT/versions/old alias" ]
  [ "$(readlink "$JENV_ROOT/versions/openjdk64-23.0.1")" = "$jdk" ]
}
