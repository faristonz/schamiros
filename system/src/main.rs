//
// SPDX-FileCopyrightText: 2023, Colias Group, LLC
// SPDX-FileCopyrightText: 2026 Fariston
//
// SPDX-License-Identifier: BSD-2-Clause
//

#![no_std]
#![no_main]

use sel4_root_task::root_task;

#[root_task]
fn main(bootinfo: &sel4::BootInfoPtr) -> ! {
    sel4::debug_println!("Hello, SchamirOS!");

    sel4::debug_println!("TEST_PASS");

    sel4::init_thread::suspend_self()
}
