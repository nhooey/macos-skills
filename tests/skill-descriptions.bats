#!/usr/bin/env bats
# Frontmatter descriptions across skills/*/SKILL.md, checked with yq's YAML
# parser. Every description must be a single physical YAML line with zero
# embedded newlines, at most 20 words and 150 characters, without "Covers ..."
# inventories or always-on phrasing ("whenever", "every").

setup() {
  SKILLS="$BATS_TEST_DIRNAME/../skills"
}

@test "every skill description is a single terse YAML line within budget" {
  shopt -s nullglob
  skills=("$SKILLS"/*/SKILL.md)
  [ "${#skills[@]}" -gt 0 ]

  for skill in "${skills[@]}"; do
    # Single physical YAML line (no block scalars or wrapped continuations).
    raw_line=$(awk '/^---$/{n++; next} n==1 && /^description:/{print; exit}' "$skill")
    [ -n "$raw_line" ]
    [[ "$raw_line" != "description: |" ]]
    [[ "$raw_line" != "description: >" ]]
    [[ "$raw_line" != "description: |-" ]]
    [[ "$raw_line" != "description: >-" ]]

    desc=$(yq --front-matter=extract '.description' "$skill")
    [ -n "$desc" ]
    [[ "$desc" != *$'\n'* ]]

    char_len=$(yq --front-matter=extract '.description | length' "$skill")
    [ "$char_len" -le 150 ]

    word_count=$(printf '%s\n' "$desc" | wc -w | tr -d ' ')
    [ "$word_count" -ge 10 ]
    [ "$word_count" -le 20 ]

    [[ "$desc" != *"Covers "* ]]
    [[ "$desc" != *"whenever"* ]]
    [[ "$desc" != *"Whenever"* ]]
    [[ "$desc" != *"every"* ]]
    [[ "$desc" != *"Every"* ]]
  done
}
