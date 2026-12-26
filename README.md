![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/restish-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/restish-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/restish-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/restish-debian)

<h1>
   <p align="center">
     <a href="https://rest.sh/"><img src="https://github.com/gaofengnan/restish-debian/blob/main/restish-logo.svg" alt="Restish Logo" width="104" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/restish-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>Restish for Debian
   </p>
</h1>
<p align="center">
 Restish is a CLI for REST-ish HTTP APIs: curl-like requests with good defaults, and commands generated from OpenAPI descriptions.
</p>

# Restish for Debian

> Fork of [dariogriffo/restish-debian](https://github.com/dariogriffo/restish-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [Restish](https://github.com/rest-sh/restish/), hosted at
[deb.gaofn.xyz](https://deb.gaofn.xyz)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions

Upstream publishes no i386, armel, armhf, ppc64el, s390x, riscv64 or loong64
Linux builds, so those architectures are not available.

The package `restish` installs upstream's static release binary at
`/usr/bin/restish` (checked against the release's `checksums.txt`), plus bash,
zsh and fish completions generated from the binary. Debian and Ubuntu don't
package Restish.

Dependencies: none, the binary is static. `ca-certificates` is recommended
(HTTPS requests fail with "certificate signed by unknown authority" without the
system CA bundle) and `xdg-utils` is suggested: the OAuth authorization-code
login opens a browser with `xdg-open`.

**Plugins are not included.** Upstream publishes four optional plugins as
separate downloads: `restish-bulk`, `restish-csv`, `restish-mcp` and
`restish-pkcs11`. Restish never looks for plugins on `PATH`; it only loads
binaries copied into its per-user plugin directory
(`~/.config/restish/plugins`) by `restish plugin install`. Install the ones you
want straight from upstream's releases:

```sh
restish plugin install rest-sh/restish csv
```

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Restish source code, see
[Restish](https://github.com/rest-sh/restish/).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y restish
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/gaofengnan/restish-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <restish_version> <build_version> <architecture>
# Example: ./build.sh 2.3.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <restish_version> <build_version> all
# Example: ./build.sh 2.3.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to restish. This repo is only for _unofficial_ Debian packaging.
