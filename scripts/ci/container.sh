#!/usr/bin/env bash
#
# Builds, tests and reproduces issues inside the Linux container defined by
# scripts/ci/Dockerfile, which matches the clang rows of the CI build matrix.
#
# Usage: scripts/ci/container.sh <command> [args...]
#   image                       Build the container image.
#   build <preset> [targets]    Configure and build a CMake preset.
#   unit <preset> [catch args]  Run the Catch2 unittests from that preset.
#   lit <preset> [lit args]     Run the slang-lit driver regression tests.
#   ctest <preset> [args]       Run every registered test, as CI does.
#   run <command...>            Run any command in the container.
#   shell                       Open an interactive shell.
#
# Build trees live in a Docker volume mounted at /src/build so builds stay fast
# on hosts where the source is a slow bind mount (Windows, macOS). Set
# SLANG_CLANG_TIDY= (empty) to skip clang-tidy on presets that enable it.

set -euo pipefail

readonly IMAGE="slang-ci:clang23"
readonly BUILD_VOLUME="slang-build"
readonly REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly CI_FLAGS="-DSLANG_CI_BUILD=ON"

#######################################
# Prints the repo path in the form the Docker CLI accepts on this host.
# Outputs:
#   The host path of the repository.
#######################################
host_repo_path() {
  cygpath -w "${REPO_ROOT}" 2>/dev/null || echo "${REPO_ROOT}"
}

#######################################
# Runs a command inside the container with the repo and build volume mounted.
# Arguments:
#   Command and its arguments.
#######################################
in_container() {
  local tty=()
  [[ -t 0 && -t 1 ]] && tty=(-it)
  MSYS_NO_PATHCONV=1 docker run --rm "${tty[@]}" \
    --cap-add SYS_PTRACE --security-opt seccomp=unconfined \
    -v "$(host_repo_path):/src" \
    -v "${BUILD_VOLUME}:/src/build" \
    -e ASAN_OPTIONS -e UBSAN_OPTIONS -e LSAN_OPTIONS \
    "${IMAGE}" "$@"
}

#######################################
# Configures and builds a preset with the CI build flags.
# Arguments:
#   Preset name, then optional build targets.
#######################################
build_preset() {
  local preset="$1"
  shift
  local configure=(cmake --preset "${preset}" ${CI_FLAGS} -G Ninja)
  [[ -v SLANG_CLANG_TIDY ]] && configure+=("-DSLANG_CLANG_TIDY=${SLANG_CLANG_TIDY}")
  local targets=()
  [[ $# -gt 0 ]] && targets=(--target "$@")
  in_container "${configure[@]}"
  in_container bash -c 'cmake --build "build/$1" -j"$(nproc)" "${@:2}"' _ "${preset}" "${targets[@]}"
}

main() {
  local command="${1:-}"
  shift || true
  case "${command}" in
    image) MSYS_NO_PATHCONV=1 docker build -t "${IMAGE}" "$(host_repo_path)/scripts/ci" ;;
    build) build_preset "$@" ;;
    unit) in_container "build/$1/bin/unittests" "${@:2}" ;;
    lit) in_container python3 scripts/slang-lit.py tests/regression/driver \
      --slang "build/$1/bin/slang" "${@:2}" ;;
    ctest) in_container ctest --test-dir "build/$1" --output-on-failure "${@:2}" ;;
    run) in_container "$@" ;;
    shell) in_container bash ;;
    *) sed -n '2,17p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 2 ;;
  esac
}

main "$@"
