# APB4 · APB5 queued target and extended USER parity

## Usage

Run target() on apb5_link_if with an external manager. Get a request_t from captured and put a response_t into pending. Its waits field counts extra access cycles. Reset clears queued traffic. The same interface generates check signals for all complete and partial USER octets.

## Integration

APB data is 8/16/32 bits. Use apb5_link_if for USER widths above 32. The legacy responder and APB4 agent retain their original packet formats.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [hdl/apb_advanced.sv](../hdl/apb_advanced.sv)

See [profile API](profiles.md), [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.
