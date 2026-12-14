#
# SPDX-FileCopyrightText: 2026 Fariston
#
# SPDX-License-Identifier: BSD-2-Clause
#

.PHONY: all kernel userspace run clean

all:
	$(MAKE) -C buildsystem all -f Makefile

kernel:
	$(MAKE) -C buildsystem kernel -f Makefile

userspace:
	$(MAKE) -C buildsystem userspace -f Makefile

run:
	$(MAKE) -C buildsystem run -f Makefile

clean:
	$(MAKE) -C buildsystem clean -f Makefile


# For X64
.PHONY: all-x64 kernel-x64 userspace-x64 run-x64 clean-x64

all-x64:
	$(MAKE) -C buildsystem all-x64 -f Makefile.verif

kernel-x64:
	$(MAKE) -C buildsystem kernel-x64 -f Makefile.verif

userspace-x64:
	$(MAKE) -C buildsystem userspace-x64 -f Makefile.verif

run-x64:
	$(MAKE) -C buildsystem run-x64 -f Makefile.verif

clean-x64:
	$(MAKE) -C buildsystem clean-x64 -f Makefile.verif
