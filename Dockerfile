FROM rust:1.99-slim-bookworm AS rust
FROM nvidia/cuda:12.8.1-base-ubuntu24.04 AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    cuda-nvrtc-12-8 libcublas-12-8 && rm -rf /var/lib/apt/lists/*

FROM runtime AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates build-essential cuda-driver-dev-12-8 cuda-cudart-dev-12-8 \
    cuda-nvrtc-dev-12-8 libcublas-dev-12-8 && rm -rf /var/lib/apt/lists/*
COPY --from=rust /usr/local/rustup /usr/local/rustup
COPY --from=rust /usr/local/cargo/bin /usr/local/cargo/bin
ENV PATH="/usr/local/cargo/bin:${PATH}" RUSTUP_HOME=/usr/local/rustup \
    CUDA_PATH=/usr/local/cuda LIBRARY_PATH=/usr/local/cuda/lib64/stubs
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src/ src/
RUN cargo build --locked --release --features cuda --bin gen2-256
RUN cargo install --locked --root /tools --git https://github.com/jw1912/bullet \
    --rev 5d70177680437b7c0ddf958bd4722d95afa78b0c bullet-utils

FROM runtime
COPY --from=build /src/target/release/gen2-256 /usr/local/bin/
WORKDIR /training
COPY --from=build /tools/bin/bullet-utils /usr/local/bin/
COPY filter.toml ./
COPY --chmod=755 prepare-gen2.sh /usr/local/bin/
COPY --chmod=755 train-container.sh /usr/local/bin/
ENTRYPOINT ["/usr/local/bin/train-container.sh"]
CMD ["gen2-256", "--benchmark"]
