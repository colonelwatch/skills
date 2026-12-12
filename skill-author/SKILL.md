---
name: skill-author
description: User's guidelines for authoring skills. Use when authoring skills, in conjunction with another skill-authoring skill if it is available.
---

# Guidelines for authoring skills

These guidelines are a reflection of the user's own process for authoring skills, applied on top of existing guidelines. If these guidelines conflict with the existing ones, confirm the next steps with the user.

## Letting the script decide its interpreter

A common habit of agents is to execute scripts by calling the _assumed interpreter_ with the path to the script as an argument (e.g. `python /path/to/script.py`). However, executable scripts define exactly how they are to be executed via the shebang (e.g. `#!/usr/bin/python3` to force system Python), and an assumed interpreter bypasses that.

Place this section, verbatim, at a prominent place in the `SKILL.md`.

> Run scripts relative to this skill's directory. All scripts in `scripts` are expected to be executable; execute them directly, without an interpreter (e.g. no `bash`).

## The `compatibility` field and `env_tests.bats`

The `compatibility` field in the script's YAML frontmatter is to be populated with dependencies beyond what an ordinary machine is expected to have--if any such dependencies exist. This includes specific interpreters that an ordinary machine might not have (e.g. every machine has a POSIX-compatible shell, but not every machine has GNU `awk` a.k.a. `gawk`).

To _test_ the conditions posed in the `compatibility` field (if there is one), ensure that there is an `env_tests.bats` file in the same directory as `SKILL.md` (not in the `scripts` folder).

### Writing `env_tests.bats`

Start all `env_tests.bats` scripts with the below header, where `<SKILL_NAME>` is the name of the skill, and make the file executable.

```bash
#!/usr/bin/env bats
# bats file_tags=skills:<SKILL_NAME>

bats_load_library bats-support
bats_load_library bats-assert
bats_load_library bats-file
```

When writing new tests, use the primitives offered by `bats-support`, `bats-assert`, and `bats-file`, and _only_ the test cannot be expressed cleanly with them, fall back to the core `bats-core`-only style.

## Writing Python scripts

There are two valid paths for writing Python scripts in support of a skill.

### Python 3.12+, Standard Library Only

If the script is simple to write with Python 3.12+ and the standard library alone, do so with the shebang `#!/usr/bin/env python`.

Additionally, make the `compatibility` field of the skill state that Python 3.12+ is required (to set the feature floor), and ensure the `env_tests.bats` file has this test.

```bash
@test "python exists and is 3.12+" {
	python -c "import sys; sys.exit(1 ^ (sys.version_info >= (3, 12)))"
}
```

### pipx

If the script is better written with a more recent version than Python 3.12 or with dependencies beyond the standard library, do so with pipx: the shebang `#!/usr/bin/env -S pipx run` and a `script` metadata block (see <https://packaging.python.org/en/latest/specifications/inline-script-metadata/#script-type>) with _at least_ the `requires-python` field.

If taking this path, the CLI interface MUST be defined with the `BaseSettings` class (with an environment variable prefix), the `CliApp` runner, and the `cli_cmd` method from `pydantic-settings`. `pydantic` SHOULD be used to validate input and API responses.

Additionally, make the `compatibility` field of the skill state that pipx 1.4+ (pipx 1.4 introduced support for inline script metadata, see <https://pipx.pypa.io/stable/how-to/run-scripts.html#run-a-script-with-dependencies-pep-723>) is required, and ensure the `env_tests.bats` file has this test.

```bash
@test "pipx is installed" {
	command -v pipx
}

@test "pipx is 1.4+" {
	run pipx --version

	assert_success
	assert_output --regexp '^[0-9]+\.[0-9]+\.[0-9]+$'
	IFS='.' read -r major minor _ <<< "$output"
	assert [ "$major" -gt 1 -o \( "$major" -eq 1 -a "$minor" -ge 4 \) ]
}
```

#### Introducing dependencies

Beyond `pydantic` and `pydantic-settings`, balance adding new dependencies against just using the standard library.

pipx _guarantees_ that the most recent version, up to a small lag, is installed at the time of script execution. It caches the temporary virtual environment (venv) with the requirements list as part of the key and a TTL of 14 days. To promote venv sharing, version constraints _SHOULD NOT_ be set.
