#!/bin/bash

# Check Root User

# If you want to run as another user, please modify $EUID to be owned by this user
if [[ "$EUID" -ne '0' ]]; then
    echo "$(tput setaf 1)Error: You must run this script as root!$(tput sgr0)"
    exit 1
fi

# Set the desired GitHub repository
repo="go-gost/gost"
base_url="https://api.github.com/repos/$repo/releases"

# Function to download and install gost
install_gost() {
    version=$1
    # Detect the operating system
    if [[ "$(uname)" == "Linux" ]]; then
        os="linux"
    elif [[ "$(uname)" == "Darwin" ]]; then
        os="darwin"
    elif [[ "$(uname)" == "MINGW"* ]]; then
        os="windows"
    else
        echo "Unsupported operating system."
        exit 1
    fi

    # Detect the CPU architecture
    arch=$(uname -m)
    case $arch in
    x86_64)
        cpu_arch="amd64"
        ;;
    armv5*)
        cpu_arch="armv5"
        ;;
    armv6*)
        cpu_arch="armv6"
        ;;
    armv7*)
        cpu_arch="armv7"
        ;;
    aarch64)
        cpu_arch="arm64"
        ;;
    i686)
        cpu_arch="386"
        ;;
    mips64*)
        cpu_arch="mips64"
        ;;
    mips*)
        cpu_arch="mips"
        ;;
    mipsel*)
        cpu_arch="mipsle"
        ;;
    *)
        echo "Unsupported CPU architecture." >&2
        exit 1
        ;;
    esac
    # Releases also ship .deb/.rpm and amd64v3 variants: use the plain tar.gz for this os/arch.
    # Built directly (no GitHub API call): unauthenticated API requests from shared CI runners get rate limited.
    download_url="https://github.com/$repo/releases/download/$version/gost_${version#v}_${os}_${cpu_arch}.tar.gz"

    # Download the binary
    echo "Downloading gost version $version... (by $download_url)"
    curl -fsSL -o gost.tar.gz "$download_url" || ( echo "gost download by $download_url failed" >&2 ; exit 1 ; )

    # Extract and install the binary
    echo "Installing gost..."
    tar -xzf gost.tar.gz || ( echo "gost unarchive failed by $download_url" >&2 ; exit 1 ; )
    chmod +x gost
    mv gost /usr/local/bin/gost || ( echo "gost not found after install" >&2 ; exit 1 ; )

    echo "gost installation completed!"
}

# Check if --install option provided
if [[ "$1" == "--install" ]]; then
    # Install the latest stable version automatically. The releases list also holds nightly prereleases,
    # so resolve /releases/latest through its redirect (https://github.com/<repo>/releases/tag/<tag>)
    # instead of the rate-limited GitHub API.
    latest_version=$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest" | sed 's|.*/tag/||')
    if [[ "$latest_version" == "" || "$latest_version" == http* ]]; then
      echo "Can't get latest stable gost version from https://github.com/$repo/releases/latest" >&2
      exit 1
    fi
    install_gost $latest_version
else
    # Retrieve available versions from GitHub API
    versions=$(curl -s "$base_url" 2>/dev/null | grep -oP 'tag_name": "\K[^"]+')

    if [[ "$versions" == "" ]]; then
      echo "Can't get versions by url: $base_url" >&2
      exit 1
    fi

    # Display available versions to the user
    echo "Available gost versions:"
    select version in $versions; do
        if [[ -n $version ]]; then
            install_gost $version
            break
        else
            echo "Invalid choice! Please select a valid option."
        fi
    done
fi
