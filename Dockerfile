# ARM64 mainline U-Boot build toolchain - for any ARM64 SoC.
#
# Built and published by .github/workflows/build.yml to
# ghcr.io/zompinc/uboot-arm64-toolchain:latest. Consumed by Zomp projects that
# build ARM64 bootloaders (primarily Rockchip, e.g. the Zomp.Box Android TV
# box) - mount the project and run its U-Boot build script inside this image.
#
# SoC-generic, nothing vendor-specific: the image carries the aarch64 cross
# toolchain + U-Boot host build deps + git/curl. Everything board-specific (the
# defconfig, device tree, and any prebuilt blobs such as Rockchip's `rkbin`
# BL31/DDR) belongs to the consumer's build script at run time, so the same
# image builds U-Boot for Rockchip (RK3528 / RK3576 / RK3588(S) / RK3688),
# Allwinner, NXP i.MX, or any other mainline ARM64 target.
#
# Public image - no Zomp/client IP inside, just an open-source build toolchain.
# Pulls without auth. Build-only: U-Boot and any blobs are fetched by the
# consumer at run time, so nothing board-specific is committed or embedded here.
#
# Quick use:
#   podman pull ghcr.io/zompinc/uboot-arm64-toolchain
#   podman run --rm -v "$(pwd):/work" -w /work \
#     ghcr.io/zompinc/uboot-arm64-toolchain ./build-uboot.sh
#
# Layer order is deliberate: the slow-changing apt layer is first so its cache
# survives most edits.

FROM mcr.microsoft.com/devcontainers/base:trixie

# --- apt: aarch64 cross toolchain + U-Boot host build deps -------------------
#
# Grouped roles:
#   gcc-aarch64-linux-gnu: the cross compiler. Its prefix is
#     `aarch64-linux-gnu-`, the conventional default for U-Boot CROSS_COMPILE.
#   build-essential + bison + flex + bc: U-Boot's own build + Kconfig.
#   libssl-dev + libgnutls28-dev: mkimage FIT image signing / verified boot.
#   python3 + pyelftools + setuptools + python3-dev: Rockchip image steps and
#     U-Boot binman/host tools.
#   swig: U-Boot host tool bindings.
#   device-tree-compiler: dtc, for the board device tree.
#   uuid-dev: U-Boot host tools (mkeficapsule / GPT).
#   git + curl + ca-certificates: the consumer's script clones u-boot and rkbin.
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    gcc-aarch64-linux-gnu \
    build-essential \
    bison \
    flex \
    bc \
    libssl-dev \
    libgnutls28-dev \
    python3 \
    python3-pyelftools \
    python3-setuptools \
    python3-dev \
    swig \
    device-tree-compiler \
    uuid-dev \
    git \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# --- sanity check: fail at build time if anything is missing ----------------
RUN set -e; \
    command -v aarch64-linux-gnu-gcc; \
    aarch64-linux-gnu-gcc --version | head -1; \
    command -v make; \
    command -v bison; \
    command -v flex; \
    command -v dtc; \
    command -v swig; \
    command -v git; \
    python3 -c 'import elftools; print("pyelftools", elftools.__version__)'; \
    echo 'sanity check passed'
