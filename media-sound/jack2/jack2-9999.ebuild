# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )
PYTHON_REQ_USE="threads(+)"
inherit flag-o-matic python-single-r1 waf-utils multilib-minimal git-r3
EGIT_REPO_URI="https://gitea.ladish.org/LADI/jack2"

DESCRIPTION="jack2 with LADI related goodies"
HOMEPAGE="https://jackdbus.ladish.org/"

LICENSE="GPL-2+ LGPL-2.1+"
SLOT="0"
IUSE="+alsa +none classic dbus doc ieee1394 libsamplerate metadata-db opus pam +tools net netone netlib dummy loopback proxy rawmidi"
REQUIRED_USE="
	${PYTHON_REQUIRED_USE}
	^^ ( none classic dbus )
"

DEPEND="
	alsa? ( media-libs/alsa-lib[${MULTILIB_USEDEP}] )
	dbus? (
		dev-libs/expat[${MULTILIB_USEDEP}]
		sys-apps/dbus[${MULTILIB_USEDEP}]
	)
	libsamplerate? ( media-libs/libsamplerate[${MULTILIB_USEDEP}] )
	ieee1394? ( media-libs/libffado[${MULTILIB_USEDEP}] )
	metadata-db? ( sys-libs/db:=[${MULTILIB_USEDEP}] )
	opus? ( media-libs/opus[custom-modes,${MULTILIB_USEDEP}] )
"
	#systemd? ( classic? ( sys-apps/systemd:= ) )
RDEPEND="
	${DEPEND}
	dbus? (
		${PYTHON_DEPS}
		$(python_gen_cond_dep '
			dev-python/dbus-python[${PYTHON_USEDEP}]
		')
	)
	pam? ( sys-auth/realtime-base )
	!media-sound/jack-audio-connection-kit
	!media-sound/jack
	!media-video/pipewire[jack-sdk(-)]
"
BDEPEND="
	${PYTHON_DEPS}
	virtual/pkgconfig
	doc? ( app-text/doxygen )
"
# tools were formerly provided here, pull to maintain expectations
PDEPEND="tools? ( media-sound/jack-example-tools )"

DOCS=( AUTHORS.rst README.rst README_NETJACK2 )

PATCHES=(
	#"${FILESDIR}"/use-net-support-1.patch
	"${FILESDIR}"/use-disable-stuff.patch
	"${FILESDIR}"/version-fixed.patch
)

src_prepare() {
	default

	python_fix_shebang waf
	multilib_copy_sources
}

multilib_src_configure() {
	# clients crash if built with lto
	# https://github.com/jackaudio/jack2/issues/485
	filter-lto

	local wafargs=(
		#--mandir="${EPREFIX}"/usr/share/man/man1 # override eclass' for man1

		--alsa=$(usex alsa)
		--alsarawmidi=$(usex rawmidi)
		--celt=no
		--autostart=$(use dbus && echo dbus || use classic && echo classic || echo none)
		--db=$(usex metadata-db)
		--doxygen=$(multilib_native_usex doc)
		--firewire=$(usex ieee1394)
		--iio=no
		--opus=$(usex opus)
		--portaudio=no
		--samplerate=$(usex libsamplerate)
		#--systemd=$(multilib_native_usex systemd $(usex classic))
		--winmme=no
		--netlib=$(usex netlib)
		--net=$(usex net)
		--netone=$(usex netone)
		--dummy=$(usex dummy)
		--loopback=$(usex loopback)
		--proxy=$(usex proxy)
	)

	waf-utils_src_configure "${wafargs[@]}"
}

multilib_src_compile() {
	waf-utils_src_compile
}

multilib_src_install() {
	waf-utils_src_install
}

multilib_src_install_all() {
	use dbus && python_fix_shebang "${ED}"/usr/bin/jack_control
}
