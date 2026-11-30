#
# SPDX-FileCopyrightText: 2026 Fariston
#
# SPDX-License-Identifier: BSD-2-Clause
#

.PHONY: all kernel userspace run clean

all:
	$(MAKE) -C systembuild all

kernel:
	$(MAKE) -C systembuild kernel

userspace:
	$(MAKE) -C systembuild userspace

run:
	$(MAKE) -C systembuild run

clean:
	$(MAKE) -C systembuild clean


# For debug
.PHONY: all-debug kernel-debug userspace-debug run-debug clean-debug

all-debug:
	$(MAKE) -C systembuild all-debug -f Makefile.debug

kernel-debug:
	$(MAKE) -C systembuild kernel-debug -f Makefile.debug

userspace-debug:
	$(MAKE) -C systembuild userspace-debug -f Makefile.debug

run-debug:
	$(MAKE) -C systembuild run-debug -f Makefile.debug

clean-debug:
	$(MAKE) -C systembuild clean-debug -f Makefile.debug
