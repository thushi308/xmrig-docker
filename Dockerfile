# =========================
# Builder
# =========================
FROM ubuntu:22.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    git \
    build-essential \
    cmake \
    automake \
    libtool \
    autoconf \
    pkg-config \
    wget \
    curl \
    tar \
    unzip \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN git clone https://github.com/xmrig/xmrig.git

# Build dependencies (your method)
RUN mkdir xmrig/build && \
    cd xmrig/scripts && \
    ./build_deps.sh && \
    cd ../build && \
    cmake .. \
      -DXMRIG_DEPS=scripts/deps \
      -DBUILD_STATIC=ON \
      -DWITH_HWLOC=ON \
      -DWITH_OPENCL=OFF \
      -DWITH_CUDA=OFF \
      -DCMAKE_BUILD_TYPE=Release && \
    make -j$(nproc) && \
    strip xmrig

# =========================
# Runtime (NO LIBRARIES)
# =========================
FROM gcr.io/distroless/base-debian12

WORKDIR /xmrig

COPY --from=builder /build/xmrig/build/xmrig .
COPY config.json ./config.json

ENTRYPOINT ["./xmrig"]
