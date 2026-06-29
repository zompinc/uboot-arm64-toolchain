# rockchip-firmware-toolchain

Public container image for building mainline U-Boot (+ Rockchip BL31/DDR blobs)
across the Rockchip RK35xx / RK36xx family - published to GitHub Container
Registry on every Dockerfile change and rebuilt weekly for distro security
updates:

- `ghcr.io/zompinc/rockchip-firmware-toolchain`
- `docker.io/zompinc/rockchip-firmware-toolchain` (mirror, when configured)

Maintained by [Zomp](https://zomp.com) for use across our Rockchip projects
(e.g. the Zomp.Box Android TV box), but published publicly so anyone can pull it
without GitHub authentication.

## Vendor-generic by design

The image carries only the aarch64 cross toolchain + U-Boot host build deps +
git/curl. The chip-specific choices - which **defconfig** and which **BL31/DDR
blob** - belong to the consumer's build script at run time, not the image. So
the same image builds U-Boot for RK3528 / RK3576 / RK3588(S) and, when it
ships, RK3688 - just point the build at a different defconfig. Hence the
vendor-level name rather than `rk3588-*`.

## What's inside

Built on `mcr.microsoft.com/devcontainers/base:trixie`, the image adds (all
from Debian trixie apt, so versions track the distro):

| Tool | Purpose |
| --- | --- |
| `gcc-aarch64-linux-gnu` | aarch64 cross compiler (prefix `aarch64-linux-gnu-`) |
| `build-essential`, `bison`, `flex`, `bc` | U-Boot build + Kconfig |
| `libssl-dev`, `libgnutls28-dev` | mkimage FIT signing / verified boot |
| `python3` + `pyelftools` + `setuptools` + `python3-dev` | Rockchip image steps, binman |
| `swig` | U-Boot host tool bindings |
| `device-tree-compiler` (`dtc`) | board device tree |
| `uuid-dev` | U-Boot host tools (GPT / capsules) |
| `git`, `curl`, `ca-certificates` | fetch u-boot + rkbin at run time |

A build-time sanity check fails the image if any of these is missing.

## Use

Build-only: mount your project, run its U-Boot build script (which fetches
u-boot and `rkbin` itself). Nothing is baked into the image, so no vendor blobs
are committed or embedded.

```sh
podman pull ghcr.io/zompinc/rockchip-firmware-toolchain
podman run --rm -v "$(pwd):/work" -w /work \
  ghcr.io/zompinc/rockchip-firmware-toolchain ./build-uboot.sh
```

Docker works identically (`docker run ...`). Flashing the resulting image is
done from the host (RKDevTool / rkdeveloptool), not in the container.

## Tags

- `latest` - moves on every successful build.
- `sha-<short>` - pin a specific commit's image.

## License

Apache-2.0. The image bundles open-source build tools only; Rockchip's `rkbin`
blobs are fetched by the consumer at run time and are not redistributed here.
