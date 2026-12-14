#
# SPDX-FileCopyrightText: 2026 Fariston
# SPDX-License-Identifier: BSD-2-Clause
#

SYSTEMBUILD_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
ROOT := $(abspath $(SYSTEMBUILD_DIR)/..)

BUILD := $(ROOT)/build-x64
KERNEL_BUILD := $(ROOT)/kernel/build-x64
SEL4_PREFIX := $(ROOT)/kernel/install-x64

TARGET := $(ROOT)/support/targets/x86_64-sel4.json

QEMU ?= qemu-system-x86_64
OBJCOPY ?= objcopy

KERNEL := $(SEL4_PREFIX)/bin/kernel.elf
KERNEL32 := $(BUILD)/kernel32.elf

APP_CRATE ?= schamir
APP := $(BUILD)/$(APP_CRATE).elf

CARGO_TARGET_DIR := $(BUILD)/target
APP_BIN := $(CARGO_TARGET_DIR)/x86_64-sel4/debug/$(APP_CRATE).elf

.PHONY: all-x64 kernel-x64 userspace-x64 run-x64 clean-x64

all-x64: kernel-x64 userspace-x64

kernel-x64:
	ninja -C $(KERNEL_BUILD)
	cmake --install $(KERNEL_BUILD) --prefix $(SEL4_PREFIX)

userspace-x64:
	mkdir -p $(BUILD)
	SEL4_PREFIX=$(SEL4_PREFIX) cargo -Zjson-target-spec build \
		--manifest-path $(ROOT)/Cargo.toml \
		--target $(TARGET) \
		--target-dir $(CARGO_TARGET_DIR) \
		-p $(APP_CRATE)
	cp $(APP_BIN) $(APP)

$(KERNEL32):
	mkdir -p $(BUILD)
	$(OBJCOPY) -O elf32-i386 $(KERNEL) $(KERNEL32)

run-x64: userspace-x64 $(KERNEL32)
	$(QEMU) \
		-accel kvm \
		-cpu Nehalem,min-level=0xd,-vme,+pdpe1gb,+xsave,-xsaveopt,-xsavec,+fsgsbase,+pcid,+invpcid,+syscall,+lm,enforce \
		-m size=512M -display none -serial mon:stdio -no-reboot \
		-kernel $(KERNEL32) \
		-initrd $(APP)

clean-x64:
	rm -rf $(BUILD)

