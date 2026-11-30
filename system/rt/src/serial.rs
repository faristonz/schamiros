//
// SPDX-FileCopyrightText: 2026 Fariston
//
// SPDX-License-Identifier: BSD-2-Clause
//

//! Driver mínimo de COM1 (16550) via capabilities de I/O port do seL4 (x86_64).

use core::sync::atomic::{AtomicUsize, Ordering};
use sel4::init_thread::{Slot, slot};

const COM1: usize = 0x3F8;
const COM1_LAST: usize = 0x3FF;

/// cptr da cap IOPort cobrindo 0x3F8..=0x3FF. 0 = ainda não inicializado.
static IOPORT: AtomicUsize = AtomicUsize::new(0);

fn out8(port: usize, data: u8) {
    let cap = IOPORT.load(Ordering::Relaxed);
    if cap == 0 {
        return;
    }
    sel4::with_ipc_buffer_mut(|ipc| {
        let _ = ipc
            .inner_mut()
            .seL4_X86_IOPort_Out8(cap as _, port as _, data as _);
    });
}

fn in8(port: usize) -> u8 {
    let cap = IOPORT.load(Ordering::Relaxed);
    if cap == 0 {
        return 0;
    }
    sel4::with_ipc_buffer_mut(|ipc| {
        ipc.inner_mut()
            .seL4_X86_IOPort_In8(cap as _, port as u16)
            .result
    })
}

/// `slot` deve ser um slot vazio do CNode do root task.
pub fn init(slot: Slot) -> sel4::Result<()> {
    let cnode = slot::CNODE.cap();
    slot::IO_PORT_CONTROL.cap().ioport_control_issue(
        COM1 as _,
        COM1_LAST as _,
        &cnode.absolute_cptr(slot.cptr()),
    )?;
    IOPORT.store(slot.cptr_bits() as usize, Ordering::Relaxed);

    out8(COM1 + 1, 0x00); // sem interrupções
    out8(COM1 + 3, 0x80); // DLAB on
    out8(COM1, 0x01); //     divisor = 1 (115200 baud)
    out8(COM1 + 1, 0x00);
    out8(COM1 + 3, 0x03); // 8N1, DLAB off
    out8(COM1 + 2, 0xC7); // FIFO
    out8(COM1 + 4, 0x0B); // DTR/RTS/OUT2
    Ok(())
}

pub fn put_char(c: u8) {
    if IOPORT.load(Ordering::Relaxed) == 0 {
        return;
    }
    // espera o THR esvaziar (LSR bit 5), com limite para não travar se algo der errado
    for _ in 0..100_000 {
        if in8(COM1 + 5) & 0x20 != 0 {
            break;
        }
    }
    out8(COM1, c);
}

pub fn write_str(s: &str) {
    for b in s.bytes() {
        if b == b'\n' {
            put_char(b'\r');
        }
        put_char(b);
    }
}
