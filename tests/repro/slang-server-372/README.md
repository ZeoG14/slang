# Symlinked sources resolve against their targets (slang-server #372)

Issue: https://github.com/hudson-trading/slang-server/issues/372

Version-management systems such as DesignSync fill a workspace with symlinks into a read-only
vault, where files have meaningless names. slang resolves every source through the symlink, so
includes, file lists, and diagnostics refer to the vault instead of the workspace.

## Steps

```
vault/abcd12345_7731          `include "foo_defs.svh"  module foo; endmodule
vault/efgh67890_1234          `define FOO_WIDTH 8
vault/ijkl24680_5512          designs/foo.sv
ws/designs/foo.sv         ->  ../../vault/abcd12345_7731
ws/designs/foo_defs.svh   ->  ../../vault/efgh67890_1234
ws/files.f                ->  ../vault/ijkl24680_5512
```

## Observed (`slang 12.1.0+c7c0619fd`, clang-23 release build)

| Command | Output |
|---|---|
| `slang ws/designs/foo.sv` | `vault/abcd12345_7731:1:10: error: 'foo_defs.svh': No such file or directory` |
| `slang -F ws/files.f` | `error: 'designs/foo.sv': No such file or directory` |
| `slang ws/designs/foo.sv` with a syntax error on line 2 | `vault/abcd12345_7731:2:13: error: expected expression` |

## Root cause

- `SourceManager::openCached` and `isCached` key and name every buffer by
  `fs::weakly_canonical(path)`, which resolves symlinks.
- `SourceManager::cacheBuffer` stores the canonical parent as the buffer's directory, and
  `readHeader` resolves local includes against it.
- `svGlob` canonicalizes its results, and `Driver::processCommandFiles` changes directory into
  the canonical parent of a `-F` file.

## Expected behaviour (opt-in)

Behind an opt-in mode (`SourceManager::setPreserveSymlinks`, exposed as the driver flag
`--preserve-symlinks`), the canonical path stays the cache key, so deduplication is
unchanged, while each file keeps the path it was reached by for its name, its directory, and
diagnostics.

Guarded by these `slang-lit` tests, all `XFAIL` until the change lands:

- `tests/regression/driver/symlink-local-include.sv`
- `tests/regression/driver/symlink-command-file.sv`
- `tests/regression/driver/symlink-diagnostic-path.sv`

Today they also fail because `--preserve-symlinks` does not exist yet
(`error: unknown command line argument`); the table above shows the underlying failure without
the flag.

## Baseline

- `unittests`: 2801 test cases pass.
- `slang-lit tests/regression/driver`: 44 passed, 3 expected failures (these), 14 skipped
  (tests that need LLVM support).
