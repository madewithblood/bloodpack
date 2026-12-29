# Build BloodPack with a pinned Blood toolchain (v0.0.25) and Clang 19.
FROM debian:trixie-slim AS build

ARG BLOOD_VERSION=0.0.25
RUN apt-get update && apt-get install -y --no-install-recommends \
      clang lld git curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Download and verify the pinned Blood compiler for the build architecture.
RUN set -eu; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) barch="linux-x86_64"; sha="0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84" ;; \
      arm64) barch="linux-arm64"; sha="68a0dd09f4386ee8a39c4120857e015fc94afa1830ca98341bb7a0fb294b2249" ;; \
      *) echo "unsupported arch: $arch" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/anomalyco/blood/releases/download/v${BLOOD_VERSION}/blood-${BLOOD_VERSION}-${barch}.tar.gz" -o /tmp/blood.tar.gz; \
    echo "${sha}  /tmp/blood.tar.gz" | sha256sum -c -; \
    mkdir -p /opt/blood; \
    tar -xzf /tmp/blood.tar.gz -C /opt/blood; \
    rm -f /tmp/blood.tar.gz

ENV PATH="/opt/blood:$PATH" \
    BLOOD_TOOLCHAIN=local

WORKDIR /src
COPY package.blood package.lock ./
COPY main.blood ./
RUN blood pkg fetch; \
    blood check; \
    blood test; \
    blood build -o /out/bloodpack

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /out/bloodpack /usr/local/bin/bloodpack
WORKDIR /workspace
ENTRYPOINT ["bloodpack"]
CMD ["--help"]
