# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit edo flag-o-matic python-single-r1 java-pkg-opt-2
inherit qmake-utils systemd toolchain-funcs user-info

DESCRIPTION="Open Source DVR and media center hub"
HOMEPAGE="https://www.mythtv.org https://github.com/MythTV/mythtv"
if [[ ${PV} == *_p* ]]; then
    MY_COMMIT="bf3cdd16edccc4ec390a35241f3d738e66cea98b"
    MY_REF="${MY_COMMIT}"
    MY_SOURCE="${MY_COMMIT}"
else
    MY_REF="v${PV}"
    MY_SOURCE="${PV}"
fi

SRC_URI="https://github.com/MythTV/mythtv/archive/${MY_REF}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/mythtv-${MY_SOURCE}/mythtv"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~x86"

IUSE_AUDIO="alsa jack oss pulseaudio"
IUSE_INPUT="cec input_devices_joystick lirc"
IUSE_CAPTURE="asi ceton dvb hdhomerun ieee1394 v4l vbox"
IUSE_VIDEO="drm egl glslang nvdec +opengl vaapi vdpau vulkan wayland +X"
IUSE_CODECS="aom dav1d +lame vpx x264 x265 +xvid"
IUSE_BINDINGS="java perl python"
IUSE_CPU="
	cpu_flags_ppc_altivec
	cpu_flags_x86_3dnow
	cpu_flags_x86_3dnowext
	cpu_flags_x86_aes
	cpu_flags_x86_avx
	cpu_flags_x86_avx2
	cpu_flags_x86_fma3
	cpu_flags_x86_fma4
	cpu_flags_x86_mmx
	cpu_flags_x86_mmxext
	cpu_flags_x86_sse
	cpu_flags_x86_sse2
	cpu_flags_x86_sse3
	cpu_flags_x86_sse4_2
	cpu_flags_x86_ssse3
	cpu_flags_x86_xop
"

IUSE="
	${IUSE_AUDIO}
	${IUSE_INPUT}
	${IUSE_CAPTURE}
	${IUSE_VIDEO}
	${IUSE_CODECS}
	${IUSE_BINDINGS}
	${IUSE_CPU}

	autostart debug dvd fontconfig lcd libass
	sqlite systemd taglib udf webengine
	wrapper +xml xmltv zeroconf
"
REQUIRED_USE="
	|| ( opengl vulkan )
	glslang? ( vulkan )
	autostart? ( X )
	python? ( ${PYTHON_REQUIRED_USE} )
"

RDEPEND="
	acct-user/mythtv
	dev-libs/glib:2
	net-libs/gnutls
	dev-libs/lzo:2
	dev-libs/libzip:=
	dev-qt/qtbase:6[dbus,gui,mysql,network,sql,xml,widgets]
	media-fonts/corefonts
	media-fonts/dejavu
	media-fonts/liberation-fonts
	media-fonts/tex-gyre
	media-gfx/exiv2:=
	media-libs/freetype:2
	media-libs/libbluray:=[java?]
	media-libs/libsamplerate
	media-libs/libsoundtouch:=
	taglib? ( media-libs/taglib:= )
	virtual/zlib:=
	alsa? ( media-libs/alsa-lib )
	autostart? (
		net-dialup/mingetty
		x11-apps/xset
		x11-wm/evilwm
	)
	cec? ( dev-libs/libcec )
	dvd? ( media-libs/libdvdcss )
	hdhomerun? ( media-libs/libhdhomerun )
	ieee1394? (
		media-libs/libiec61883
		sys-libs/libavc1394
		sys-libs/libraw1394
	)
	jack? ( virtual/jack )
	lame? ( media-sound/lame )
	lcd? ( app-misc/lcdproc )
	libass? ( media-libs/libass:= )
	lirc? ( app-misc/lirc )
	nvdec? ( x11-drivers/nvidia-drivers )
	opengl? ( 
		dev-qt/qtbase:6[opengl]
		virtual/opengl
	)
	pulseaudio? ( media-libs/libpulse )
	systemd? ( sys-apps/systemd:= )
	vaapi? ( media-libs/libva:=[X] )
	vdpau? ( x11-libs/libvdpau )
	vpx? ( media-libs/libvpx:= )
	x264? (	media-libs/x264:= )
	X? (
		x11-apps/xinit
		x11-libs/libX11
		x11-libs/libXext
		x11-libs/libXrandr
		x11-libs/libXv
		x11-libs/libXxf86vm:=
		x11-misc/wmctrl:=
	)
	x265? (	media-libs/x265 )
	xml? ( dev-libs/libxml2:2 )
	xmltv? (
		dev-perl/XML-LibXML
		media-tv/xmltv
	)
	xvid? ( media-libs/xvid )
	zeroconf? (
		dev-libs/openssl:=
		net-dns/avahi[mdnsresponder-compat]
	)
	dev-libs/libcdio:=
	sys-fs/udisks:2
	aom? ( media-libs/libaom )
	dav1d? ( media-libs/dav1d )
	fontconfig? ( media-libs/fontconfig )
	drm? ( x11-libs/libdrm )
	udf? ( dev-libs/libudfread )
	vulkan? (
		dev-qt/qtbase:6[vulkan]
		media-libs/vulkan-loader
	)
	glslang? ( dev-util/glslang )
	egl? ( media-libs/mesa[egl(+)] )
	webengine? ( dev-qt/qtwebengine:6 )
	sqlite? ( dev-db/sqlite )
	perl? (
		dev-perl/DBD-mysql
		dev-perl/DBI
		dev-perl/HTTP-Message
		dev-perl/IO-Socket-INET6
		dev-perl/LWP-Protocol-https
		dev-perl/Net-UPnP
		dev-perl/XML-Simple
	)
	wayland? (
		dev-libs/wayland
		dev-libs/wayland-protocols
		dev-qt/qtwayland:6
	)
	python? (
		${PYTHON_DEPS}
		$(python_gen_cond_dep '
			dev-python/python-dateutil[${PYTHON_USEDEP}]
			dev-python/lxml[${PYTHON_USEDEP}]
			dev-python/mysqlclient[${PYTHON_USEDEP}]
			dev-python/requests[${PYTHON_USEDEP}]
			dev-python/requests-cache[${PYTHON_USEDEP}]
		')
	)
"
DEPEND="
	${RDEPEND}
	sys-kernel/linux-headers
	x11-base/xorg-proto
	vulkan? ( dev-util/vulkan-headers )
"
BDEPEND="
	dev-lang/yasm
	virtual/pkgconfig
	python? (
		${PYTHON_DEPS}
		$(python_gen_cond_dep '
			dev-python/pip[${PYTHON_USEDEP}]
			dev-python/wheel[${PYTHON_USEDEP}]
			dev-python/setuptools[${PYTHON_USEDEP}]
		')
	)
"

PATCHES=(
    "${FILESDIR}"/mythtv-36.0-ffmpeg-vulkan.patch
    "${FILESDIR}"/mythtv-36.0-vulkan-headers.patch
)

pkg_pretend() {
	if use autostart; then
		local HOME_MYTHTV=$(egethome mythtv)
		if [[ ! -z "${HOME_MYTHTV}" && ! -d "${HOME_MYTHTV}" ]] ; then
			eerror "Home path '${HOME_MYTHTV}' for user 'mythtv' exists" \
				"but is not a directory"
			die
		fi
	fi
}

pkg_setup() {
	if use java; then
		java-pkg-opt-2_pkg_setup
	fi

	if use python; then
		python-single-r1_pkg_setup
	fi
}


src_prepare() {
	default

	# Perl bits need to go into vendor_perl and not site_perl
	sed -e "s:pure_install:pure_install INSTALLDIRS=vendor:" \
		-i "${S}"/bindings/perl/Makefile || die "Cannot convert site_perl to vendor_perl!"
}

src_configure() {
	use elibc_musl && append-flags -D_LARGEFILE64_SOURCE  # 924347

	local -a myconf=()

	# Setup paths
	myconf+=( --prefix="${EPREFIX}"/usr )
	myconf+=( --libdir="${EPREFIX}"/usr/$(get_libdir) )
	myconf+=( --libdir-name=$(get_libdir) )
	myconf+=( --mandir="${EPREFIX}"/usr/share/man )

	if use debug; then
		myconf+=( --compile-type=debug )
	else
		myconf+=( --compile-type=release )
	fi

	# Build boosters
	has ccache ${FEATURES} || myconf+=( --disable-ccache )
	has distcc ${FEATURES} || myconf+=( --disable-distcc )

	# CPU settings
	# Mythtv's configure is borrowed from ffmpeg,
	# Bug #172723
	# Try to get cpu type based on CFLAGS.
	# We need to do this so that features of that CPU will be better used
	# If they contain an unknown CPU it will not hurt since ffmpeg's configure
	# will just ignore it.
	local i
	for i in $(get-flag march) $(get-flag mcpu) $(get-flag mtune) ; do
		[[ "${i}" == "native" ]] && i="host" # bug #273421
		myconf+=( --cpu="${i}" )
		break
	done
	myconf+=(
		$(use_enable cpu_flags_ppc_altivec altivec)
		$(use_enable cpu_flags_x86_3dnow amd3dnow)
		$(use_enable cpu_flags_x86_3dnowext amd3dnowext)
		$(use_enable cpu_flags_x86_aes aesni)
		$(use_enable cpu_flags_x86_avx avx)
		$(use_enable cpu_flags_x86_avx2 avx2)
		$(use_enable cpu_flags_x86_fma3 fma3)
		$(use_enable cpu_flags_x86_fma4 fma4)
		$(use_enable cpu_flags_x86_mmx mmx)
		$(use_enable cpu_flags_x86_mmxext mmxext)
		$(use_enable cpu_flags_x86_sse sse)
		$(use_enable cpu_flags_x86_sse2 sse2)
		$(use_enable cpu_flags_x86_sse3 sse3)
		$(use_enable cpu_flags_x86_sse4_2 sse42)
		$(use_enable cpu_flags_x86_ssse3 ssse3)
		$(use_enable cpu_flags_x86_xop xop)
	)

	# Sound Output Support
	myconf+=(
		$(use_enable oss audio-oss)
		$(use_enable alsa audio-alsa)
		$(use_enable jack audio-jack)
		$(use_enable pulseaudio audio-pulse)
		$(use_enable pulseaudio audio-pulseoutput)
	)

	# Input Support
	myconf+=(
		$(use_enable lirc)
		$(use_enable input_devices_joystick joystick-menu)
		$(use_enable cec libcec)
		$(use_enable ieee1394 firewire)
		$(use_enable ieee1394 firewire_linux)
		$(use_enable hdhomerun)
		$(use_enable vbox)
		$(use_enable ceton)
		$(use_enable v4l v4l2)
		$(use_enable dvb)
		$(use_enable dvb mheg)
		$(use_enable asi)
	)

	myconf+=( --enable-iptv )
	myconf+=( --enable-satip )
	myconf+=( --enable-qtdbus )
	myconf+=( --enable-gnutls )

	myconf+=(
		$(use_enable sqlite sqlite3)
	)

	myconf+=(
		$(use_enable webengine qtwebengine)
	)

	myconf+=(
		$(use_enable taglib taglib)
	)

	# Video Output Support
	myconf+=(
		$(use_enable X x11)
		$(use_enable wayland waylandextras)
	)

	# Hardware accelerators
	myconf+=(
		$(use_enable nvdec)
		$(use_enable vaapi)
		$(use_enable vdpau)
		$(use_enable opengl)
		$(use_enable vulkan)
		$(use_enable egl)
		$(use_enable drm)
		$(use_enable drm drm_video)
	)

	# System tools
	myconf+=(
		$(use_enable systemd systemd_notify)
		$(use_enable systemd systemd_journal)
		$(use_enable xml libxml2)
		$(use_enable zeroconf libdns-sd)
		$(use_enable fontconfig)
	)

	# Language bindings
	myconf+=( --without-bindings=perl,python,php )

	if use perl; then
		myconf+=( --with-bindings=perl )
	fi

	if use python; then
		myconf+=(
			--with-bindings=python
			--python="${EPYTHON}"
		)
	fi

	myconf+=( "$(use_enable java bdjava)" )

	# External codec library options (used for mythffmpeg and streaming transcode)
	# lame is required for some broadcasts for silence detection of commercials
	# default enable in IUSE with +lame
	myconf+=(
		$(use_enable glslang libglslang)
		$(use_enable lame libmp3lame)
		$(use_enable xvid libxvid)
		$(use_enable x264 libx264)
		$(use_enable x265 libx265)
		$(use_enable vpx libvpx)
		$(use_enable udf system_libudfread)
		$(use_enable aom libaom)
		$(use_enable dav1d libdav1d)
		$(use_enable alsa)
		$(use_enable libass)
		$(use_enable fontconfig libfontconfig)
		--enable-libfreetype
		--enable-zlib
		$(use_enable pulseaudio libpulse)
	)

	if use vaapi && use drm ; then
		myconf+=( --enable-vaapi_drm )
	else
		myconf+=( --disable-vaapi_drm )
	fi

	if use vaapi && use X ; then
		myconf+=( --enable-vaapi_x11 )
	else
		myconf+=( --disable-vaapi_x11 )
	fi

	if use vaapi && use opengl ; then
		myconf+=( --enable-vaapi_glx )
	else
		myconf+=( --disable-vaapi_glx )
	fi

	myconf+=( --enable-asm )
	myconf+=( --enable-x86asm )
	myconf+=(  --disable-dxva2 )


	# Clean up DSO load times and other compiler bits
	myconf+=( --enable-symbol-visibility )
	myconf+=( --enable-pic )

	# libavformat/format.c:37:22: error: type of 'ff_mythtv_mpegtsraw_demuxer' does not match original declaration [-Werror=lto-type-mismatch]
	# libavformat/mpegts-mythtv.c:3731:21: note: type 'const struct FFInputFormat' should match type 'struct AVInputFormat'
	filter-lto

	if tc-is-cross-compiler ; then
		myconf+=( --enable-cross-compile --arch=$(tc-arch-kernel) )
		myconf+=( --cross-prefix="${CHOST}"- )
	fi

	# econf sets these options that are not handled by configure:
	# --build --host --infodir --localstatedir --sysconfdir

	edo ./configure \
		--cc="$(tc-getCC)" \
		--cxx="$(tc-getCXX)" \
		--ar="$(tc-getAR)" \
		--nm="$(tc-getNM)" \
		--optflags="${CFLAGS}" \
		--extra-cflags="${CFLAGS}" \
		--extra-cxxflags="${CXXFLAGS}" \
		--extra-ldflags="${LDFLAGS}" \
		--qmake="$(qt6_get_bindir)"/qmake \
		"${myconf[@]}"
}

src_compile() {
	emake V=1
}

src_install() {
	emake V=1 STRIP="true" INSTALL_ROOT="${D}" install
	use python && python_optimize  # does all packages by default
	dodoc AUTHORS README

	insinto /usr/share/mythtv/database
	doins database/*

	newinitd "${FILESDIR}"/mythbackend.init-r4 mythbackend
	newconfd "${FILESDIR}"/mythbackend.conf-r1 mythbackend
	if use systemd; then
		systemd_newunit "${FILESDIR}"/mythbackend.service-28 mythbackend.service
	fi

	# The acct-user/mythtv package creates/manages the user 'mythtv'
	keepdir /etc/mythtv
	fowners -R mythtv /etc/mythtv
	keepdir /var/log/mythtv
	fowners -R mythtv /var/log/mythtv

	insinto /etc/logrotate.d
	newins "${FILESDIR}"/mythtv.logrotate.d-r4 mythtv

	insinto /usr/share/mythtv/contrib
	# Ensure we don't install scripts needing the perl bindings (bug #516968) Finding none is OK.
	if ! use perl; then
		find contrib/ -name '*.pl' -exec rm {} \;
	fi
	# Ensure we don't install scripts needing the python bindings (bug #516968) Finding none is OK.
	if ! use python; then
		find contrib/ -name '*.py' -exec rm {} \;
	fi
	doins -r contrib/*

	# Install our mythfrontend wrapper which is similar to Mythbuntu's
	if use wrapper; then
		mv "${ED}/usr/bin/mythfrontend" "${ED}/usr/bin/mythfrontend.real" || die "Failed to install mythfrontend.real"
		newbin "${FILESDIR}"/mythfrontend.wrapper mythfrontend
		newconfd "${FILESDIR}"/mythfrontend.conf mythfrontend
	fi

	if use autostart; then
		local mythhome
		mythhome=$(egethome mythtv) || die "Cannot determine MythTV home"
		[[ -n ${mythhome} ]] || die "Empty MythTV home"

		newenvd - 95mythtv <<< "CONFIG_PROTECT=\"${mythhome}\""
		insinto "${mythhome}"
		newins "${FILESDIR}"/bash_profile .bash_profile
		newins "${FILESDIR}"/xinitrc-r1 .xinitrc
	fi

	# Make Python files executable but not files named "__init__.py"
	find "${ED}/usr/share/mythtv" \
		-type f \
		-name '*.py' \
		! -name '__init__.py' \
		-exec chmod a+x {} + || die

	# Ensure that Python scripts are executed by Python 2
	use python && python_fix_shebang "${ED}/usr/share/mythtv"

	# Make shell & perl scripts executable
	find "${ED}" -type f \
		\( -name '*.sh' -o -name '*.pl' \) \
		-exec chmod a+x {} + || die
}

pkg_config() {
	local mysql="${EROOT}/usr/bin/mysql"

	[[ -x ${mysql} ]] || die "MySQL client not installed"

	einfo "Initializing a local MythTV database."

	"${mysql}" -u root -p \
		< "${EROOT}/usr/share/mythtv/database/mc.sql" ||
		die "MythTV database initialization failed"
}
