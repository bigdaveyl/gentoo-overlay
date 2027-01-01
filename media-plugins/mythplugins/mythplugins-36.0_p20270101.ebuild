# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISABLE_AUTOFORMATTING="yes"
PYTHON_COMPAT=( python3_{11..14} )

inherit python-single-r1 readme.gentoo-r1

DESCRIPTION="Official MythTV plugins"
HOMEPAGE="https://www.mythtv.org https://github.com/MythTV/mythtv"
if [[ ${PV} == *_p* ]] ; then
	MY_COMMIT="bf3cdd16edccc4ec390a35241f3d738e66cea98b"
	SRC_URI="https://github.com/MythTV/mythtv/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
	# mythtv and mythplugins are separate builds in the github MythTV project
	S="${WORKDIR}/mythtv-${MY_COMMIT}/mythplugins"
else
	SRC_URI="https://github.com/MythTV/mythtv/archive/v${PV}.tar.gz -> ${P}.tar.gz"
	# mythtv and mythplugins are separate builds in the github mythtv project
	S="${WORKDIR}/mythtv-${PV}/mythplugins"
fi

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~x86"

MYTHPLUGINS="mytharchive mythbrowser mythgame mythmusic mythnetvision mythnews mythweather mythzmserver mythzoneminder"
IUSE="${MYTHPLUGINS} cdio musicbrainz"

# Mythnetvision temporarily disabled by upstream - should be fixed soon.
REQUIRED_USE="
	mytharchive? ( ${PYTHON_REQUIRED_USE} )
	mythnetvision? ( ${PYTHON_REQUIRED_USE} )
	cdio? ( mythmusic )
	musicbrainz? ( cdio )
	mythzmserver? ( mythzoneminder )
	|| ( ${MYTHPLUGINS} )
"
RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[dbus,gui,mysql,network,sql,xml,widgets]
	dev-libs/openssl:=
	media-libs/freetype:2
	media-libs/libpng:=
	virtual/libudev:=
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXinerama
	x11-libs/libXrandr
	x11-libs/libXv
	x11-libs/libXxf86vm
	=media-tv/mythtv-${PV}*
	mytharchive? (
		${PYTHON_DEPS}
		$(python_gen_cond_dep '
			dev-python/pillow[${PYTHON_USEDEP}]
			dev-python/mysqlclient[${PYTHON_USEDEP}]
		')
		app-cdr/dvd+rw-tools
		=media-tv/mythtv-${PV}*[python]
		media-video/dvdauthor
		media-video/mjpegtools[png]
		app-cdr/cdrtools
	)
	mythbrowser? (
		dev-qt/qtwebengine:6
		=media-tv/mythtv-${PV}*[webengine]
	)
	mythgame? (
		sys-libs/zlib[minizip]
		dev-perl/XML-Twig
	)
	mythmusic? (
	media-libs/flac
		media-libs/libogg
		media-libs/libvorbis
		media-sound/lame

		cdio? (
			dev-libs/libcdio
			dev-libs/libcdio-paranoia
		)

		musicbrainz? (
			media-libs/libdiscid
			media-libs/musicbrainz
		)
	)
	mythnetvision? (
		${PYTHON_DEPS}
		$(python_gen_cond_dep '
			dev-python/lxml[${PYTHON_USEDEP}]
			dev-python/pycurl[${PYTHON_USEDEP}]
		')
		=media-tv/mythtv-${PV}*[python]
	)
	mythweather? (
		dev-perl/Date-Manip
		dev-perl/XML-Simple
		dev-perl/XML-XPath
		dev-perl/DateTime
		dev-perl/Image-Size
		dev-perl/DateTime-Format-ISO8601
		dev-perl/SOAP-Lite
		dev-perl/JSON
		=media-tv/mythtv-${PV}*[perl]
	)
	mythzmserver? ( dev-db/mysql-connector-c:= )
"
DEPEND=${RDEPEND}

DOC_CONTENTS="
At least one MythTV plugin must be selected using USE flags.

Available plugins:
${MYTHPLUGINS}

Optional features:
cdio        - Audio CD playback for MythMusic
musicbrainz - CD metadata retrieval for MythMusic

MythZMServer requires MythZoneMinder.
"

pkg_setup() {
	if use mytharchive || use mythnetvision; then
		python-single-r1_pkg_setup
	fi
}

src_configure() {
	local plugin
	local myconf=(
		--prefix="${EPREFIX}/usr"
		--libdir-name="$(get_libdir)"
		--extra-ldflags="${LDFLAGS}"
		--disable-all

		$(use_enable cdio)
		$(use_enable musicbrainz)
	)

	if use mytharchive || use mythnetvision; then
		myconf+=( --python="${EPYTHON}" )
	fi

	for plugin in ${MYTHPLUGINS}; do
		myconf+=( "$(use_enable "${plugin}")" )
	done

	./configure "${myconf[@]}" || die
}

src_install() {
	emake STRIP="true" INSTALL_ROOT="${D}" install
	readme.gentoo_create_doc
}

pkg_postinst() {
	readme.gentoo_print_elog
}
