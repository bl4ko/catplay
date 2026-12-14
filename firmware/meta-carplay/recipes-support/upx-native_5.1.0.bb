SUMMARY = "Ultimate Packer for eXecutables (binary-only)"
DESCRIPTION = "UPX is a free, portable, extendable, high-performance executable packer"
HOMEPAGE = "https://upx.github.io/"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://LICENSE;md5=353753597aa110e0ded3508408c6374a"

UPX_ARCH = "${@{'x86_64': 'amd64', 'aarch64': 'arm64'}.get(d.getVar('BUILD_ARCH'), '')}"
SRC_URI = "https://github.com/upx/upx/releases/download/v${PV}/upx-${PV}-${UPX_ARCH}_linux.tar.xz;name=${UPX_ARCH}"
SRC_URI[amd64.sha256sum] = "946b7269d0f7fcc1c5da0f771ea7fe9c0fed3534cf41d285980830019b4bc95e"
SRC_URI[arm64.sha256sum] = "222dde34dfa3244a31b06c97820ee651515270e524736f532ac8456783afe76e"

S = "${UNPACKDIR}/upx-${PV}-${UPX_ARCH}_linux"

inherit native

do_install() {
    install -Dm 0755 ${S}/upx ${D}${bindir}/upx
}

COMPATIBLE_HOST = "(x86_64|aarch64).*-linux"
