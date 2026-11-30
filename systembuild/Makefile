#
# SPDX-FileCopyrightText: 2026 Fariston
#
# SPDX-License-Identifier: BSD-2-Clause
#

ROOT := $(abspath ..)

BUILD := $(ROOT)/build
KERNEL_BUILD := $(ROOT)/kernel/build
SEL4_PREFIX := $(ROOT)/kernel/install

TARGET := $(ROOT)/support/targets/x86_64-sel4.json

APP_CRATE ?= schamir
APP := $(BUILD)/$(APP_CRATE).elf

KERNEL := $(SEL4_PREFIX)/bin/kernel.elf
KERNEL32 := $(BUILD)/kernel32.elf

CARGO_TARGET_DIR := $(BUILD)/target
CARGO_PROFILE := debug
APP_BIN := $(CARGO_TARGET_DIR)/x86_64-sel4/$(CARGO_PROFILE)/$(APP_CRATE).elf

QEMU ?= qemu-system-x86_64
OBJCOPY ?= objcopy

.PHONY: all kernel userspace run clean

all: kernel userspace

kernel:
	ninja -C $(KERNEL_BUILD)
	cmake --install $(KERNEL_BUILD) --prefix $(SEL4_PREFIX)

userspace: kernel
	mkdir -p $(BUILD)
	SEL4_PREFIX=$(SEL4_PREFIX) cargo -Zjson-target-spec build \
		--manifest-path $(ROOT)/Cargo.toml \
		--target $(TARGET) \
		--target-dir $(CARGO_TARGET_DIR) \
		-p $(APP_CRATE)
	cp $(APP_BIN) $(APP)

$(KERNEL32): kernel
	mkdir -p $(BUILD)
	$(OBJCOPY) -O elf32-i386 $(KERNEL) $(KERNEL32)

run: userspace $(KERNEL32)
	$(QEMU) \
		-accel kvm \
		-cpu Nehalem,min-level=0xd,-vme,+pdpe1gb,+xsave,-xsaveopt,-xsavec,+fsgsbase,+pcid,+invpcid,+syscall,+lm,enforce \
		-m size=512M -display none -serial mon:stdio -no-reboot \
		-kernel $(KERNEL32) \
		-initrd $(APP)

clean:
	rm -rf $(BUILD)

