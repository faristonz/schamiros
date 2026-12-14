#
# SPDX-FileCopyrightText: 2026 Fariston
#
# SPDX-License-Identifier: BSD-2-Clause
#

.PHONY: all kernel userspace run clean

all:
	$(MAKE) -C mk all -f schamir.mk

kernel:
	$(MAKE) -C mk kernel -f schamir.mk

userspace:
	$(MAKE) -C mk userspace -f schamir.mk

run:
	$(MAKE) -C mk run -f schamir.mk

clean:
	$(MAKE) -C mk clean -f schamir.mk


# For X64
.PHONY: all-x64 kernel-x64 userspace-x64 run-x64 clean-x64

all-x64:
	$(MAKE) -C mk all-x64 -f x64.mk

kernel-x64:
	$(MAKE) -C mk kernel-x64 -f x64.mk

userspace-x64:
	$(MAKE) -C mk userspace-x64 -f x64.mk

run-x64:
	$(MAKE) -C mk run-x64 -f x64.mk

clean-x64:
	$(MAKE) -C mk clean-x64 -f x64.mk
