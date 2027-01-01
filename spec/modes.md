# APB4 · APB5 queued target and extended USER parity

## Usage

Run target() on apb5_link_if with an external manager. Get a request_t from captured and put a response_t into pending. Its waits field counts extra access cycles. Reset clears queued traffic. The same interface generates check signals for all complete and partial USER octets.

## Integration

AW 1–32, data 8/16/32, independent nonnegative USER widths. APB4 sequences keep their original ABI.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [hdl/apb_advanced.sv](../hdl/apb_advanced.sv)

See [profile API](profiles.md), [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.


## APB5 wide USER with queued and legacy peers

See the [combined mode API](combinations.md). Runtime qualification is deferred.


## APB5 active and passive UVM observation

See the [peer and monitor API](peer_modes.md). Runtime qualification is deferred.

## Multi-peripheral access

See [APB routing and register access](routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.

## Mixed sparse and external APB5 regions

See [Mixed sparse and external APB5 regions](mixed_regions.md). Runtime qualification remains NOT_RUN.
