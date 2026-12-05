# Reproductions

Each directory documents one reported failure: steps, observed output, root cause, and the
tests that guard it. The workflow is always the same:

1. Reproduce with the real `slang` binary and record the output here.
2. Encode the expected behaviour as a `slang-lit` test in `tests/regression/driver/`, marked
   `// XFAIL: *` until the fix lands. slang-lit reports an unexpected pass as a failure, so
   the marker must be removed with the fix.
3. Add Catch2 unit tests in `tests/unittests/` with the fix (spot tests).
4. Run the full suite (end to end) before and after.

## Running in the CI-matching container

`scripts/ci/container.sh` uses an Ubuntu 24.04 image with clang-23, matching the clang rows of
`.github/workflows/build.yml`. Build trees live in the `slang-build` Docker volume.

```bash
scripts/ci/container.sh image                                    # once
SLANG_CLANG_TIDY= scripts/ci/container.sh build clang-release    # skip clang-tidy locally
scripts/ci/container.sh unit clang-release                       # Catch2 unit tests
scripts/ci/container.sh unit clang-release "[FileSystem]"        # spot tests by tag or name
scripts/ci/container.sh lit clang-release                        # driver regression tests
scripts/ci/container.sh lit clang-release --filter symlink -v    # one group, verbose
scripts/ci/container.sh ctest clang-release                      # everything CI runs
scripts/ci/container.sh shell                                    # gdb available
```

Tests that need POSIX behaviour, such as symlinks, use `// REQUIRES: posix`.
