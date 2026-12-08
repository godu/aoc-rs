FROM rust:1-bookworm

ARG ANNEAL_VERSION=0.2.0-alpha.16

RUN apt-get update \
    && apt-get install -y --no-install-recommends bubblewrap ca-certificates curl git \
    && rm -rf /var/lib/apt/lists/*

RUN cargo install --locked "cargo-anneal@${ANNEAL_VERSION}" \
    && cargo anneal setup

WORKDIR /work
