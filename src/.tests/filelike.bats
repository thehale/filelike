#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

bats_require_minimum_version 1.5.0

setup() {
	FILELIKE="$BATS_TEST_DIRNAME/../filelike"

	unset "${!GIT_@}"

	cd "${BATS_TEST_TMPDIR:?}"
	git init --quiet .
}

track() {
	git add --intent-to-add "$@"
}

track_more_than_a_pipe_holds() {
	local long_name
	long_name="$(printf 'padding%.0s' {1..30})"

	mkdir -p "$long_name/$long_name/$long_name/$long_name"
	touch "$long_name/$long_name/$long_name/$long_name/"{001..100}
	track "$long_name"
}

@test "fails when given no language" {
	run --separate-stderr "$FILELIKE"

	[ "$status" -eq 1 ]
	[[ "$stderr" == "Usage: "* ]]
}

@test "fails on an option it does not know" {
	run --separate-stderr "$FILELIKE" bash --nonsense

	[ "$status" -eq 1 ]
	[[ "$stderr" == "Usage: "* ]]
}

@test "prints its usage for --help" {
	run --separate-stderr "$FILELIKE" --help

	[ "$status" -eq 0 ]
	[[ "$output" == "Usage: "* ]]
}

@test "takes a language as its extension" {
	printf 'kept\n' >kept.txt
	printf 'skipped\n' >skipped.test
	track kept.txt skipped.test

	run "$FILELIKE" txt

	[ "$output" = 'kept.txt' ]
}

@test "bash also selects .sh files and bash shebangs" {
	printf 'echo hi\n' >a.bash
	printf 'echo hi\n' >b.sh
	printf '#!/usr/bin/env bash\n' >tool
	printf '#!/bin/bash\n' >other
	printf '#!/usr/bin/env python3\n' >skipped
	track a.bash b.sh tool other skipped

	run "$FILELIKE" bash

	[ "$output" = "$(printf 'a.bash\nb.sh\nother\ntool')" ]
}

@test "markdown also selects .markdown files" {
	printf '# hi\n' >a.md
	printf '# hi\n' >b.markdown
	printf '# hi\n' >skipped.mdx
	track a.md b.markdown skipped.mdx

	run "$FILELIKE" markdown

	[ "$output" = "$(printf 'a.md\nb.markdown')" ]
}

@test "selects the files of every language given" {
	printf 'echo hi\n' >a.bash
	printf '@test x { :; }\n' >b.bats
	printf '# hi\n' >skipped.md
	track a.bash b.bats skipped.md

	run "$FILELIKE" bash bats

	[ "$output" = "$(printf 'a.bash\nb.bats')" ]
}

@test "lists a file once when both its extension and shebang match" {
	printf '#!/usr/bin/env bash\n' >both.sh
	track both.sh

	run "$FILELIKE" bash

	[ "$output" = 'both.sh' ]
}

@test "outputs nothing in an empty repo" {
	run "$FILELIKE" bash

	[ "$status" -eq 0 ]
	[ "$output" = '' ]
}

@test "matches at any depth, and sorts its output" {
	mkdir -p a/b
	printf 'deep\n' >a/b/deep.txt
	printf 'top\n' >top.txt
	track a/b/deep.txt top.txt

	run "$FILELIKE" txt

	[ "$output" = "$(printf 'a/b/deep.txt\ntop.txt')" ]
}

@test "includes an untracked file, but omits a gitignored one" {
	printf 'kept\n' >kept.txt
	printf 'ignored\n' >ignored.txt
	printf 'ignored.txt\n' >.gitignore

	run "$FILELIKE" txt

	[ "$output" = 'kept.txt' ]
}

@test "omits a file deleted from the worktree" {
	printf 'gone\n' >gone.txt
	git add gone.txt
	git -c user.email=t@t -c user.name=t commit --quiet -m init
	rm gone.txt

	run "$FILELIKE" txt

	[ "$output" = '' ]
}

@test "omits vendored files at any depth, keeping lookalike paths" {
	mkdir -p vendor deep/vendor vendored
	printf 'a\n' >vendor/a.txt
	printf 'b\n' >deep/vendor/b.txt
	printf 'c\n' >vendored/c.txt
	track vendor/a.txt deep/vendor/b.txt vendored/c.txt

	run "$FILELIKE" txt

	[ "$output" = 'vendored/c.txt' ]
}

@test "selects by shebang, and by extension, in a repo too big for one pipe write" {
	printf '#!/usr/bin/env bash\n' >kept
	printf 'kept\n' >kept.txt
	track kept kept.txt
	track_more_than_a_pipe_holds

	run "$FILELIKE" bash

	[ "$status" -eq 0 ]
	[ "$output" = 'kept' ]

	run "$FILELIKE" txt

	[ "$status" -eq 0 ]
	[ "$output" = 'kept.txt' ]
}
