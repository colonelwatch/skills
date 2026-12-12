#!/usr/bin/env bats
# bats file_tags=skills:pr-author

bats_load_library bats-support
bats_load_library bats-assert
bats_load_library bats-file

@test "git exists" {
	command -v git
}

@test "gh exists" {
	command -v gh
}

@test "gh stack extension is installed" {
	gh stack --help
}
