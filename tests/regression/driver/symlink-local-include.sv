// SPDX-FileCopyrightText: Michael Popoloski
// SPDX-License-Identifier: MIT

// A local include inside a symlinked source resolves next to the symlink, not next
// to its target. Reproduces hudson-trading/slang-server#372 (DesignSync vaults).
// REQUIRES: posix
// XFAIL: *

// RUN: rm -rf %t.d && mkdir -p %t.d/vault %t.d/ws/designs
// RUN: printf '`include "foo_defs.svh"\nmodule foo;\nendmodule\n' > %t.d/vault/abcd12345_7731
// RUN: printf '`define FOO_WIDTH 8\n' > %t.d/vault/efgh67890_1234
// RUN: ln -s ../../vault/abcd12345_7731 %t.d/ws/designs/foo.sv
// RUN: ln -s ../../vault/efgh67890_1234 %t.d/ws/designs/foo_defs.svh
// RUN: %slang --preserve-symlinks %t.d/ws/designs/foo.sv 2>&1 || true
// CHECK-NOT: No such file or directory
// CHECK: Build succeeded
