#!/usr/bin/env bats
# bats file_tags=skills:commit-author

bats_load_library bats-support
bats_load_library bats-assert
bats_load_library bats-file

@test "gawk exists" {
	command -v gawk
}

@test "rumdl exists" {
	command -v rumdl
}
