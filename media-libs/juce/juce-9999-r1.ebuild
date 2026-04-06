# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
CMAKE_MAKEFILE_GENERATOR=emake
inherit cmake

DESCRIPTION="Open-source cross-platform C++ framework for desktop and mobile applications"
HOMEPAGE="https://juce.com/"
PNC=JUCE
if [[ ${PV} == *9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/${PN}-framework/${PNC}.git"
	EGIT_SUBMODULES=()
else
	SRC_URI="https://github.com/${PN}-framework/${PNC}/releases/download/${PV}/${P}-linux.zip"
	KEYWORDS="~amd64"
	S="${WORKDIR}/JUCE"
fi
LICENSE="AGPLv3"
SLOT="0"

IUSE="X alsa jack ladspa fontconfig freetype xinerama curl web"
REQUIRED_USE=""

# net-libs/libcurl-debian from steam-overlay
RDEPEND="curl? ( >=net-libs/libcurl-debian-4 )
	fontconfig? ( >=media-libs/fontconfig-2.17.1 )
	freetype? ( >=media-libs/freetype-2.14.3 )
	alsa? ( >=media-libs/alsa-lib-1.2.15.3 )
	jack? ( >=media-sound/jack2-1.9.22 )
	ladspa? ( >=media-libs/ladspa-sdk-1.17-r2 )
	xinerama? ( >=x11-libs/libXinerama-1.1.6 )
	X? (
	    >=x11-libs/libX11-1.8.13
	    >=x11-libs/libXcursor-1.2.3
	    >=x11-libs/libXrandr-1.5.5
		>=x11-libs/libXrender-0.9.12
		>=x11-libs/libXext-1.3.7
		>=media-libs/mesa-26.0.3
	)
	web? ( net-libs/webkit-gtk )"
DEPEND=${RDEPEND}

src_prepare() {
	sed -i 's|bin/JUCE-${JUCE_VERSION}|bin|g' CMakeLists.txt
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		JUCE_JACK=$(usex jack true false)
		JUCE_PLUGINHOST_LADSPA=$(usex ladspa true false)
		JUCE_USE_CURL=$(usex curl true false)
		JUCE_USE_FONTCONFIG=$(usex fontconfig true false)
		JUCE_USE_FREETYPE=$(usex freetype true false)
		JUCE_USE_XCURSOR=$(usex X true false)
		JUCE_USE_XRANDR=$(usex X true false)
		JUCE_USE_XRENDR=$(usex X true false)
		JUCE_USE_XINERAMA=$(usex xinerama true false)
		JUCE_WEB_BROWSER=$(usex web true false)
		-DJUCE_TOOL_INSTALL_DIR=/usr/bin
	)

	cmake_src_configure
}
