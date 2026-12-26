restish_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$restish_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <restish_version> <build_version> [architecture]"
    echo "Example: $0 2.3.0 1 arm64"
    echo "Example: $0 2.3.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, all"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v2.3.0). Each Linux build is a flat
# tarball restish-<ver>-linux-<amd64|arm64>.tar.gz holding restish, LICENSE.md
# and README.md, listed in the release's checksums.txt (sha256). The plugin
# tarballs (restish-bulk-*, restish-csv-*, restish-mcp-*, restish-pkcs11-*)
# are separate products and are not packaged here.
UPSTREAM_URL="https://github.com/rest-sh/restish/releases/download/v${restish_VERSION}"

# Map a Debian architecture to upstream's asset spelling.
get_restish_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "restish-${restish_VERSION}-linux-amd64" ;;
        "arm64") echo "restish-${restish_VERSION}-linux-arm64" ;;
        *)       echo "" ;;
    esac
}

# Download the tarball into a directory named after the asset, check it
# against upstream's checksums.txt and extract it there.
download_release() {
    local release=$1

    rm -rf "$release" "$release.tar.gz" || true
    mkdir -p "$release"

    if ! wget -q -O "$release.tar.gz" "${UPSTREAM_URL}/${release}.tar.gz"; then
        echo "❌ Failed to download ${release}.tar.gz"
        return 1
    fi

    if ! wget -q -O checksums.txt "${UPSTREAM_URL}/checksums.txt" \
        || ! grep -E "  ${release//./\\.}\.tar\.gz$" checksums.txt | sha256sum -c --quiet -; then
        echo "❌ Checksum verification failed for ${release}.tar.gz"
        rm -f checksums.txt
        return 1
    fi
    rm -f checksums.txt

    tar -xzf "$release.tar.gz" -C "$release"
    rm -f "$release.tar.gz"

    if [ ! -f "$release/restish" ]; then
        echo "❌ restish binary not found in ${release}.tar.gz (layout changed?)"
        return 1
    fi
    chmod +x "$release/restish"
}

# Shell completions come from running restish, and they are the same for every
# architecture, so they are generated once with the binary that runs on this
# machine (the other architecture's binary can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        *) echo "❌ No restish binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_restish_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download restish to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/restish" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local restish_release

    restish_release=$(get_restish_release "$build_arch")
    if [ -z "$restish_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64"
        return 1
    fi

    echo "Building for architecture: $build_arch using $restish_release"

    if ! download_release "$restish_release"; then
        echo "❌ Failed to prepare restish binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one static binary per
    # architecture, so only the old ~<suite> version suffix ever differed. The
    # fixed ~gaofn keeps it below a distro's own build of the same version.
    FULL_VERSION="$restish_VERSION-${BUILD_VERSION}~gaofn_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "restish-$build_arch" \
        --build-arg restish_VERSION="$restish_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg restish_RELEASE="$restish_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "restish-$build_arch")"
    if ! docker cp "$id:/restish_$FULL_VERSION.deb" - > "./restish_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./restish_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up the downloaded binary
    rm -rf "$restish_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building restish $restish_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes a build for
    ARCHITECTURES=("amd64" "arm64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la restish_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
