FROM debian:trixie-slim

ARG TARGETARCH
ARG AENEAS_RELEASE=nightly-2026.12.08-0a8562f
ARG AENEAS_SHA256_arm64=f1c50447abf9749fec04aaa05ae0e24db3c0df6f4c166a85049a27d6ec01c538
ARG AENEAS_SHA256_amd64=4919afe70ce37a8ca386b5426a2f4913b03db985ddf08a2a58f99a1573ea156f
ARG RUST_NIGHTLY=nightly-2026-11-25
ARG ELAN_VERSION=v4.5.0
ARG LEAN_TOOLCHAIN=leanprover/lean4:v4.36.0

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git gcc libc6-dev zstd \
 && rm -rf /var/lib/apt/lists/*

ENV RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo ELAN_HOME=/opt/elan
ENV PATH=/opt/aeneas:/opt/cargo/bin:/opt/elan/bin:$PATH
ENV RUSTUP_TOOLCHAIN=$RUST_NIGHTLY

# The image runs as the host user, so the toolchain homes must be writable by anyone.
RUN curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none --no-modify-path \
 && rustup toolchain install "$RUST_NIGHTLY" --profile minimal -c rustc-dev,llvm-tools,rust-src,miri \
 && chmod -R a+rwX /opt/rustup /opt/cargo

RUN case "$TARGETARCH" in arm64) a=aarch64 ;; amd64) a=x86_64 ;; *) exit 1 ;; esac \
 && curl -sSfL "https://github.com/leanprover/elan/releases/download/$ELAN_VERSION/elan-$a-unknown-linux-gnu.tar.gz" | tar xz -C /tmp \
 && /tmp/elan-init -y --no-modify-path --default-toolchain none \
 && rm /tmp/elan-init \
 && elan toolchain install "$LEAN_TOOLCHAIN" \
 && elan default "$LEAN_TOOLCHAIN" \
 && chmod -R a+rwX /opt/elan

RUN case "$TARGETARCH" in arm64) a=aarch64 s=$AENEAS_SHA256_arm64 ;; amd64) a=x86_64 s=$AENEAS_SHA256_amd64 ;; *) exit 1 ;; esac \
 && curl -sSfL -o /tmp/aeneas.tar.gz "https://github.com/AeneasVerif/aeneas/releases/download/$AENEAS_RELEASE/aeneas-linux-$a.tar.gz" \
 && echo "$s  /tmp/aeneas.tar.gz" | sha256sum -c - \
 && mkdir -p /opt/aeneas && tar xzf /tmp/aeneas.tar.gz -C /opt/aeneas && rm /tmp/aeneas.tar.gz \
 && grep -q "channel = \"$RUST_NIGHTLY\"" /opt/aeneas/rust-toolchain \
 && grep -qx "$LEAN_TOOLCHAIN" /opt/aeneas/backends/lean/lean-toolchain \
 && rm -rf /opt/aeneas/backends

WORKDIR /work
