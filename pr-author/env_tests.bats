#!/usr/bin/env bats
# bats file_tags=skills:pr-author

load "/usr/lib/bats/bats-support/load"
load "/usr/lib/bats/bats-assert/load"
load "/usr/lib/bats/bats-file/load"

@test "git exists" {
	command -v git
}

@test "gh exists" {
	command -v gh
}

@test "gh stack extension is installed" {
	gh stack --help
}
