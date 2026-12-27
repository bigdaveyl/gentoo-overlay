# Copyright 2020-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Digital Speech Decoder (DSD) rewritten as a C++ library"
HOMEPAGE="https://github.com/f4exb/dsdcc"

LICENSE="GPL-3"
if [ "${PV}" = "9999" ]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/f4exb/dsdcc.git"
else
	KEYWORDS="~amd64 ~x86"
	SRC_URI="https://github.com/f4exb/dsdcc/archive/v${PV}.tar.gz -> ${P}.tar.gz"
fi

SLOT="0"
IUSE="+mbelib serialdv"

RDEPEND="
	mbelib? ( media-libs/mbelib )
	serialdv? ( dev-libs/serialDV )
"
DEPEND="${RDEPEND}"

src_prepare() {
	# upstream still declares a pre-3.10 minimum, which CMake 4 warns about
	sed -i 's/cmake_minimum_required(VERSION 3.5)/cmake_minimum_required(VERSION 3.10)/' \
		CMakeLists.txt || die

	sed -i -e 's#PATCH_VERSION 5#PATCH_VERSION 6#' CMakeLists.txt
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DUSE_MBELIB=$(usex mbelib ON OFF)
	)

	cmake_src_configure
}
