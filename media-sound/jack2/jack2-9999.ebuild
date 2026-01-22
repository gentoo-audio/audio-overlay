# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )
PYTHON_REQ_USE="threads(+)"
inherit flag-o-matic python-single-r1 waf-utils multilib-minimal git-r3
EGIT_REPO_URI="https://gitea.ladish.org/LADI/jack2"

DESCRIPTION="jack2 (libs) with LADI related goodies"
HOMEPAGE="https://jackdbus.ladish.org/"

LICENSE="GPL-2+ LGPL-2.1+"
SLOT="0"
KEYWORDS="amd64"
IUSE="+alsa +none classic dbus doc ieee1394 libsamplerate metadata-db opus pam tools net netone netlib dummy loopback proxy rawmidi"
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
# cadence doesn't fully work with this fork. decadence is in the wild
PDEPEND="
	tools? ( media-sound/jack-example-tools )
	dbus? ( media-sound/jackdbus )
"
	# yet as comment so I can still keep it around for a little while
	#!media-sound/cadence

DOCS=( AUTHORS.rst README.rst README_NETJACK2 )

PATCHES=(
	"${FILESDIR}"/use-disable-stuff-1.patch
	"${FILESDIR}"/version-fixed.patch
	"${FILESDIR}"/fix-dbus-autolaunch_patch-use-disable-stuff.patch
	"${FILESDIR}"/move_up.patch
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

	if use dbus
	then
		autostart=dbus
	elif use classic
	then
		autostart=classic
		die "ebuilf unfinished: jackd is not installed yet. pick none|dbus"
		# it does build, clients try to call that and fail at runtime
	else
		autostart=none
	fi

	local wafargs=(
		#--mandir="${EPREFIX}"/usr/share/man/man1 # override eclass' for man1

		--alsa=$(usex alsa)
		--alsarawmidi=$(usex rawmidi)
		--celt=no
		--autostart="$autostart"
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
