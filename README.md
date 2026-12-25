# FPGA linked list

[![test](https://github.com/AmbarGogia05/FPGA-Linked-List/actions/workflows/test.yml/badge.svg)](https://github.com/AmbarGogia05/FPGA-Linked-List/actions/workflows/test.yml)

A singly linked list of up to 32 bytes, held in registers. It supports insert at head, insert at tail, delete by value, and traversal on the seven-segment display. Written in Verilog and run on a Digilent Basys 3 board (Artix-7 FPGA), where it takes 722 LUTs and 524 flip-flops.

| `SW15..13` | Operation |
|---|---|
| `0xx` | Idle, and clear the overflow and underflow lights |
| `100` | Insert at head |
| `101` | Insert at tail |
| `110` | Delete the first match |
| `111` | Show the list, one value per second |

`SW7..0` hold the value and BTNC resets. Set `SW14` and `SW13` first and then raise `SW15`, because each new code acts as soon as it appears.

## Design choices

**A stack of free nodes makes insertion one clock.** Finding an empty slot by searching would take longer as the list fills up. Instead, the addresses of all free nodes sit in a stack. An insert takes the address on top and a delete puts one back. Both ends of the list have a pointer, so head and tail inserts cost the same.

**A delete locks the list until it finishes.** The search checks one node per clock, so it can take many clocks. Until it ends, the list accepts no other insert or delete, which means the pointers never change underneath the search. A request that arrives during that time is dropped, not queued. With switches as the input, this is never noticeable.

**The null pointer is an address that does not exist.** With 32 nodes, addresses run from 0 to 31 and 32 means "none". This costs one more bit per pointer and needs no separate valid flags.

## Tests

```
make test
```

This needs `iverilog` and `make`. It runs a directed test on a four-node list, 4000 random operations compared with a plain array, a test of the complete board design through its switches and display, and the debouncer test.

Deleting a value that is not in the list does nothing and raises no flag. Underflow means only that the list was already empty.

## About

Ambar Gogia and Ayush Singhal built this as a pair for COL215 (Digital Logic and System Design) at IIT Delhi in 2025. The tests are new in this repository. The LUT and flip-flop counts are the Vivado synthesis figures from our lab report.

There are no Vivado project files here. To build it, create a project for part `xc7a35tcpg236-1` and add `rtl/` and `constraints/`.
