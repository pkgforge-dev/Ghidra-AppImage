#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
# ghidra depends on java-environment, but a JRE is enough to run it
pacman -Syu --noconfirm --assume-installed java-environment=25 ghidra wayland libxkbcommon

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

rm -rf /opt/ghidra/Extensions/Ghidra/Skeleton/src /opt/ghidra/GPL/DMG/src /opt/ghidra/docs /opt/ghidra/GPL/DemanglerGnu/src /opt/ghidra/licenses /opt/ghidra/GPL/licenses

# ghidra's launchers ask for a JDK, but a JRE can run it just fine
sed -i 's/JAVA_TYPE_ARG="-jdk_home"/JAVA_TYPE_ARG="-java_home"/' /opt/ghidra/support/launch.sh
grep -q 'JAVA_TYPE_ARG="-java_home"' /opt/ghidra/support/launch.sh

# quick-sharun would dereference this symlink and copy all of /usr/share/man
rm -rf /usr/lib/jvm/java-*/man

case "$ARCH" in
	x86_64)  JBR_ARCH=x64 ;;
	aarch64) JBR_ARCH=aarch64 ;;
	*) echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

JBR_VERSION=25.0.5.1
JBR_BUILD=b635.117
JBR_TARBALL="jbr-${JBR_VERSION}-linux-${JBR_ARCH}-${JBR_BUILD}.tar.gz"
mkdir -p /usr/lib/jvm
curl -fL -o "/usr/lib/jvm/$JBR_TARBALL" "https://cache-redirector.jetbrains.com/intellij-jbr/$JBR_TARBALL"
curl -fL -o "/usr/lib/jvm/$JBR_TARBALL.checksum" "https://cache-redirector.jetbrains.com/intellij-jbr/$JBR_TARBALL.checksum"
(cd /usr/lib/jvm && sha512sum -c "$JBR_TARBALL.checksum" && tar -xzf "$JBR_TARBALL" && rm -f "$JBR_TARBALL" "$JBR_TARBALL.checksum")

mkdir -p ./AppDir/bin
cp -rv /opt/ghidra/* ./AppDir/bin
