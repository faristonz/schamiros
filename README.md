<!--
    SPDX-FileCopyrightText: 2026 Fariston

    SPDX-License-Identifier: CC-BY-SA-4.0
-->

# SchamirOS
SchamirOS is a general-purpose operating system based on the seL4 microkernel. For now, it is intended for personal learning, but the goal is for it to evolve into a modern, secure, and efficient usable operating system.

The kernel is the formally verified seL4 for the x86-64 (X64) architecture, using the [X64_verified](https://github.com/seL4/seL4/blob/master/configs/X64_verified.cmake) configuration.

## Dependencies
As suggested at https://docs.sel4.systems/projects/buildsystem/host-dependencies.html, ensure that you have the necessary dependencies installed, such as Ninja, Python lxml, etc. You will also need:
- qemu-system-x86_64 on a host with KVM support
- objcopy (from the binutils package)
- The Rust "nightly" toolchain, as specified in the `rust-toolchain.toml` file (automatically installed via `rustup`)


## Building and Running
To compile the specific kernel configuration for X64, run:
```sh
cmake \
-DCROSS_COMPILER_PREFIX= \
-DCMAKE_TOOLCHAIN_FILE="$PWD/kernel/sel4/gcc.cmake" \
-G Ninja \
-C kernel/sel4/configs/X64_verified.cmake \
-S kernel/sel4 \
-B kernel/build
```

> as indicated in the project's own documentation; https://docs.sel4.systems/projects/buildsystem/standalone.html

To compile the exact kernel configuration without formal verification—for the purpose of debugging—run:
```sh
cmake \
-DCROSS_COMPILER_PREFIX= \
-DCMAKE_TOOLCHAIN_FILE="$PWD/kernel/sel4/gcc.cmake" \
-G Ninja \
-DKernelPlatform=pc99 -DKernelSel4Arch=x86_64 \
-DKernelVerificationBuild=OFF -DKernelDebugBuild=ON -DKernelPrinting=ON \
-DKernelX86MicroArch=nehalem -DKernelFSGSBase=inst -DKernelSupportPCID=ON \
-DKernelMaxNumNodes=1 -DKernelFastpath=ON -DKernelRetypeFanOutLimit=256 \
-DKernelNumDomains=16 -DKernelRootCNodeSizeBits=19 \
-DKernelMaxNumBootinfoUntypedCaps=50 \
-S kernel/sel4 -B kernel/build-debug
```

You can now install the artifacts using `make kernel` for the x64 configuration, or `make kernel-debug` for the debug configuration.

This is also a good time to test the Rust build:
```sh
SEL4_PREFIX="$PWD/kernel/install" cargo build
```

Next, compile the userspace using `make userspace` for the x64 configuration, or `make userspace-debug` for the debug configuration. You can use `make all` to automate both steps :D, and then run `make run` to emulate it in QEMU.

> Well, if you do not wish to build the kernel as described above, you can initialize the repository:
```sh
git clone https://github.com/faristonz/schamiros.git
cd schamiros
git submodule update --init --recursive
```

From there, you can proceed by running the `make` commands as needed—for example: `make all`.

I decided to use KVM because TCG does not implement PCID. None of this changes the kernel configuration.

## License
See the [LICENSE.md](LICENSE.md).
