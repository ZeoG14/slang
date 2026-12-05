// SPDX-FileCopyrightText: Michael Popoloski
// SPDX-License-Identifier: MIT

// Diagnostics in a symlinked source name the symlink path, not the target.
// Reproduces hudson-trading/slang-server#372.
// REQUIRES: posix
// XFAIL: *

// RUN: rm -rf %t.d && mkdir -p %t.d/vault %t.d/ws/designs
// RUN: printf 'module foo;\n  logic x = ;\nendmodule\n' > %t.d/vault/abcd12345_7731
// RUN: ln -s ../../vault/abcd12345_7731 %t.d/ws/designs/foo.sv
// RUN: %slang --preserve-symlinks %t.d/ws/designs/foo.sv 2>&1 || true
// CHECK-NOT: abcd12345_7731
// CHECK: designs/foo.sv:2:{{[0-9]+}}: error
