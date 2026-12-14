//
// SPDX-FileCopyrightText: 2023, Colias Group, LLC
// SPDX-FileCopyrightText: 2026 Fariston
//
// SPDX-License-Identifier: BSD-2-Clause
//

#![no_std]
#![no_main]

use serial::serial;

use sel4_logging::{LevelFilter, Logger, LoggerBuilder, log};
use sel4_root_task::{Never, root_task};

// Sobrescreve o debug_put_char weak do root-task: panics/abort também saem na serial.
sel4_panicking_env::register_debug_put_char!(serial::put_char);

static LOGGER: Logger = LoggerBuilder::const_default()
    .level_filter(LevelFilter::Trace)
    .write(serial::write_str)
    .build();

#[root_task(stack_size = 256 * 1024, heap_size = 64 * 1024)]
fn main(bootinfo: &sel4::BootInfoPtr) -> sel4::Result<Never> {
    // O mesmo iterador serve ao resto do programa, para não reutilizar o slot da serial.
    ///*
    let mut empty_slots = bootinfo
        .empty()
        .range()
        .map(sel4::init_thread::Slot::from_index);
    //*/
    serial::init(empty_slots.next().unwrap())?;
    serial::write_str("Testeeee\n");

    //sel4::debug_println!("TEST_PASS");

    sel4::init_thread::suspend_self()
}
