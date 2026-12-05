FROM ubuntu:24.04
ARG LLVM_VERSION=23
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates wget gnupg software-properties-common build-essential \
      cmake ninja-build git python3 gdb \
    && wget -qO- https://apt.llvm.org/llvm-snapshot.gpg.key \
      | gpg --dearmor -o /etc/apt/trusted.gpg.d/apt.llvm.org.gpg \
    && add-apt-repository -y "deb http://apt.llvm.org/noble/ llvm-toolchain-noble-${LLVM_VERSION} main" \
    && apt-get update && apt-get install -y --no-install-recommends \
      clang-${LLVM_VERSION} clang-tidy-${LLVM_VERSION} llvm-${LLVM_VERSION} \
      libclang-rt-${LLVM_VERSION}-dev \
    && rm -rf /var/lib/apt/lists/*
ENV ASAN_SYMBOLIZER_PATH=/usr/bin/llvm-symbolizer-${LLVM_VERSION}
WORKDIR /src
