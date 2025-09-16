#!/bin/sh

echo "=== Installing WCC on NetBSD (POSIX sh compatible) ==="

# Function to test repository URL
test_repo() {
    url="$1"
    echo "Testing repository: $url"
    if curl -sf "$url" > /dev/null 2>&1; then
        return 0
    elif ftp -V -o /dev/null "$url" > /dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

# Get system info
ARCH=$(uname -p)
VERSION=$(uname -r | cut -d_ -f1)
echo "Detected: NetBSD $VERSION on $ARCH"

# Handle architecture naming
case "$ARCH" in
    x86_64) ARCH="amd64" ;;
esac

# Try multiple repository versions (stable releases first)
PKG_PATH=""
for ver in "10.0" "9.3" "9.2" "$VERSION"; do
    test_url="http://ftp.netbsd.org/pub/pkgsrc/packages/NetBSD/${ARCH}/${ver}/All/"
    echo "Trying version $ver..."
    if test_repo "$test_url"; then
        PKG_PATH="$test_url"
        echo "Found working repository: $PKG_PATH"
        break
    fi
done

if [ -z "$PKG_PATH" ]; then
    echo "No working package repository found."
    echo "Manual installation required. Trying basic setup..."
    
    # Create basic directory structure
    mkdir -p /usr/pkg/bin /usr/pkg/sbin /usr/pkg/etc
    export PATH="/usr/pkg/bin:/usr/pkg/sbin:$PATH"
    
    echo "You may need to bootstrap pkgsrc manually:"
    echo "1. cd /usr"
    echo "2. ftp https://ftp.netbsd.org/pub/pkgsrc/pkgsrc-stable/pkgsrc.tar.gz"
    echo "3. tar -xzf pkgsrc.tar.gz"
    echo "4. cd /usr/pkgsrc/bootstrap && ./bootstrap --prefix=/usr/pkg"
    exit 1
else
    # Use binary packages
    export PKG_PATH
    export PATH="/usr/pkg/bin:/usr/pkg/sbin:$PATH"
    echo "Using PKG_PATH: $PKG_PATH"
    
    # Install pkgin if needed
    if ! command -v pkgin >/dev/null 2>&1; then
        echo "Installing pkgin..."
        pkg_add pkgin
        if [ $? -ne 0 ]; then
            echo "pkgin installation failed"
            exit 1
        fi
    fi
    
    # Configure pkgin
    if [ -x "/usr/pkg/bin/pkgin" ]; then
        mkdir -p /usr/pkg/etc/pkgin
        echo "$PKG_PATH" > /usr/pkg/etc/pkgin/repositories.conf
        pkgin -y update
    fi
fi

# Function to install package
install_pkg() {
    pkg="$1"
    echo "Installing $pkg..."
    
    if command -v pkgin >/dev/null 2>&1; then
        pkgin -y install "$pkg"
    else
        pkg_add "$pkg"
    fi
}

# Install essential packages first
echo "Installing essential packages..."
install_pkg gmake || echo "gmake install failed"
install_pkg git || echo "git install failed" 
install_pkg curl || echo "curl install failed"

# Check if essential tools are now available
export PATH="/usr/pkg/bin:/usr/pkg/sbin:$PATH"

if ! command -v git >/dev/null 2>&1; then
    echo "ERROR: git is required but not available"
    echo "Cannot proceed without git"
    exit 1
fi

if ! command -v gmake >/dev/null 2>&1; then
    if command -v make >/dev/null 2>&1; then
        echo "Using system make instead of gmake"
        export MAKE=make
    else
        echo "ERROR: No make utility available"
        exit 1
    fi
else
    export MAKE=gmake
fi

# Install remaining dependencies
echo "Installing build dependencies..."
install_pkg pkgconf || echo "pkgconf install failed"
install_pkg binutils || echo "binutils install failed"
install_pkg gcc13 || install_pkg gcc12 || install_pkg gcc || echo "gcc install failed"

# Install WCC dependencies
echo "Installing WCC dependencies..."
install_pkg capstone || echo "capstone install failed"
install_pkg zlib || echo "zlib install failed"
install_pkg readline || echo "readline install failed"
install_pkg gsl || echo "gsl install failed"
install_pkg libelf || echo "libelf install failed"
install_pkg uthash || echo "uthash install failed"

# Try to install rust
echo "Installing Rust..."
install_pkg rust || install_pkg rust-bin || echo "Rust installation failed, continuing..."

# Set up environment variables
if [ -x "/usr/pkg/gcc13/bin/gcc" ]; then
    export CC=/usr/pkg/gcc13/bin/gcc
    export CXX=/usr/pkg/gcc13/bin/g++
elif [ -x "/usr/pkg/bin/gcc" ]; then
    export CC=/usr/pkg/bin/gcc
    export CXX=/usr/pkg/bin/g++
else
    export CC=gcc
    export CXX=g++
fi

export CFLAGS="-I/usr/pkg/include"
export LDFLAGS="-L/usr/pkg/lib -Wl,-rpath,/usr/pkg/lib"
export PKG_CONFIG_PATH="/usr/pkg/lib/pkgconfig"

# Verify tools
echo "Verifying tools..."
echo "git: $(command -v git || echo 'NOT FOUND')"
echo "make: $(command -v $MAKE || echo 'NOT FOUND')"
echo "gcc: $(command -v $CC || echo 'NOT FOUND')"

# Configure git
if command -v git >/dev/null 2>&1; then
    echo "Configuring git..."
    git config --global http.sslVerify false
fi

# Download and build WCC
echo "Downloading WCC..."
cd /root

if git clone --depth 1 https://github.com/endrazine/wcc.git; then
    cd wcc

    git checkout 3dfd28cb53b4766032e1113cf508bf2f5dce87d5

    # Initialize submodules
    echo "Initializing submodules..."
    git submodule init
    git submodule update || echo "Some submodules failed, continuing..."

    git apply /root/netbsd.patch

    # Build WCC
    echo "Building WCC..."
    gmake -i
    gmake install -i
    
    echo "WCC installation completed!"
    echo "WCC should now be available in /usr/pkg/bin/"
    
else
    echo "Failed to clone WCC repository"
    exit 1
fi


#install test binaries
pkgin install apache nginx chromium
