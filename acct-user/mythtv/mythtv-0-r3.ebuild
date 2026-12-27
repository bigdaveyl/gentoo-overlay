# Copyright 2019-2024 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="Mythtv mythbackend server/daemon user"
ACCT_USER_ID=1002
ACCT_USER_GROUPS=( mythtv video audio cdrom dialout cdrw plugdev i2c netdev scanner tty )
ACCT_USER_SHELL=/bin/bash
ACCT_USER_HOME=/home/mythtv

acct-user_add_deps
