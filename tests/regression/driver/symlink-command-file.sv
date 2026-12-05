// SPDX-FileCopyrightText: Michael Popoloski
// SPDX-License-Identifier: MIT

// Relative entries in a symlinked -F command file resolve against the symlink's
// directory, not the target's. Reproduces hudson-trading/slang-server#372.
// REQUIRES: posix
// XFAIL: *

// RUN: rm -rf %t.d && mkdir -p %t.d/vault %t.d/ws/designs
// RUN: printf 'module foo;\nendmodule\n' > %t.d/vault/abcd12345_7731
// RUN: printf 'designs/foo.sv\n' > %t.d/vault/ijkl24680_5512
// RUN: ln -s ../../vault/abcd12345_7731 %t.d/ws/designs/foo.sv
// RUN: ln -s ../vault/ijkl24680_5512 %t.d/ws/files.f
// RUN: %slang --preserve-symlinks -F %t.d/ws/files.f 2>&1 || true
// CHECK-NOT: No such file or directory
// CHECK: Build succeeded
