# Copyright 1999-2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )
PYTHON_REQ_USE="threads(+)"
inherit flag-o-matic python-single-r1 waf-utils multilib-minimal git-r3
EGIT_REPO_URI="https://gitea.ladish.org/LADI/jackdbus"
#EGIT_REPO_URI="https://repo.or.cz/jackdbus.git"
#EGIT_OVERRIDE_REPO_WAF_AUTOOPTIONS="https://gitlab.com/karllinden/waf-autooptions.git"
#EGIT_OVERRIDE_REPO_WAF_AUTOOPTIONS="https://repo.or.cz/waf-autooptions.git"

DESCRIPTION="D-Bus endpoint for JACK server"
HOMEPAGE="https://jackaudio.org/"

LICENSE="GPL-2+ LGPL-2.1+"
SLOT="0"
IUSE="doc dummy"
REQUIRED_USE="
	${PYTHON_REQUIRED_USE}
"

DEPEND="
	dev-libs/expat[${MULTILIB_USEDEP}]
	sys-apps/dbus[${MULTILIB_USEDEP}]
	media-sound/jack2
	dummy? ( media-sound/jack2[dummy] )
"
RDEPEND="
	${DEPEND}
"
BDEPEND="
	${PYTHON_DEPS}
	virtual/pkgconfig
	doc? ( app-text/doxygen )
"
# tools were formerly provided here, pull to maintain expectations
PDEPEND=""

DOCS=( AUTHORS NEWS.rst README.adoc )

KEYWORDS="amd64"

PATCHES=(
	"${FILESDIR}"/version-fixed.patch
	#"${FILESDIR}"/enable-debug-xmlparsing.patch
)

src_prepare() {
	default

	if ! use dummy; then
		eapply "${FILESDIR}"/no_dummy.patch
	fi

	python_fix_shebang waf
	multilib_copy_sources
}

multilib_src_configure() {

	local wafargs=(
		--mandir="${EPREFIX}"/usr/share/man/man1 # override eclass' for man1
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
	python_fix_shebang "${ED}"/usr/bin/jack_control
}
