ARG RELEASE_TAG
ARG RUST_VERSION=1.88.0
ARG RUST_PROFILE=release
ARG RUSTFLAGS=""
ARG CARGO_BUILD_JOBS=1
ARG PROFILE_TUNING_ENABLED=true
ARG CARGO_PROFILE_LTO=off
ARG CARGO_PROFILE_CODEGEN_UNITS=4
ARG CARGO_PROFILE_STRIP=symbols
ARG PYSPARK_VERSION=4.0.0

FROM python:3.11-slim AS builder

ARG RELEASE_TAG
ARG RUST_VERSION
ARG RUST_PROFILE
ARG RUSTFLAGS
ARG CARGO_BUILD_JOBS
ARG PROFILE_TUNING_ENABLED
ARG CARGO_PROFILE_LTO
ARG CARGO_PROFILE_CODEGEN_UNITS
ARG CARGO_PROFILE_STRIP

ENV RUSTFLAGS="${RUSTFLAGS}"
ENV CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS}"
ENV PROFILE_TUNING_ENABLED="${PROFILE_TUNING_ENABLED}"
ENV CARGO_PROFILE_LTO="${CARGO_PROFILE_LTO}"
ENV CARGO_PROFILE_CODEGEN_UNITS="${CARGO_PROFILE_CODEGEN_UNITS}"
ENV CARGO_PROFILE_STRIP="${CARGO_PROFILE_STRIP}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        gcc \
        libc6-dev \
        protobuf-compiler \
        libprotobuf-dev \
        curl \
        git \
        pkg-config \
        libssl-dev

RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs > /tmp/rustup-init && \
    chmod a+x /tmp/rustup-init && \
    /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain ${RUST_VERSION}

ENV PATH="/root/.cargo/bin:${PATH}"

WORKDIR /app

RUN git clone --depth 1 --branch "${RELEASE_TAG}" https://github.com/lakehq/sail.git .

RUN if [ "${PROFILE_TUNING_ENABLED}" = "true" ]; then \
    mkdir -p .cargo && \
    printf '[profile.%s]\nlto = "%s"\ncodegen-units = %s\nstrip = "%s"\n' \
        "${RUST_PROFILE}" \
        "${CARGO_PROFILE_LTO}" \
        "${CARGO_PROFILE_CODEGEN_UNITS}" \
        "${CARGO_PROFILE_STRIP}" \
        > .cargo/config.toml; \
    fi

RUN --mount=type=cache,target=/root/.cargo/registry/ \
    --mount=type=cache,target=/root/.cargo/git/ \
    --mount=type=cache,target=/app/target/ \
    RUST_TARGET_SUBDIR=$(case "${RUST_PROFILE}" in \
        dev|test) echo "debug" ;; \
        release|bench) echo "release" ;; \
        *) echo "${RUST_PROFILE}" ;; \
    esac) && \
    cargo build -p sail-cli --profile ${RUST_PROFILE} --bin sail && \
    cp /app/target/${RUST_TARGET_SUBDIR}/sail /usr/local/bin

FROM python:3.11-slim

ARG PYSPARK_VERSION

RUN python3 -m pip install --no-cache-dir "pyspark[connect]==${PYSPARK_VERSION}"

COPY --from=builder /usr/local/bin/sail /usr/local/bin

ENTRYPOINT ["/usr/local/bin/sail"]