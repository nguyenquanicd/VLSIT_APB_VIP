# APB4 · Parameterized APB5 UVM host

## Usage

Create apb_profile_pkg::source_agent #(AW,DW,UW). Set vif in uvm_config_db with the matching virtual apb5_link_if specialization. Configure watchdog in clocks. The item carries address, strobes, protection and user fields. Read data and status return in the same object.

## Integration

AW 1–32, data 8/16/32, independent nonnegative USER widths. APB4 sequences keep their original ABI.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [uvm/apb_profile_pkg.sv](../uvm/apb_profile_pkg.sv)

See [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.


## APB5 queued target and extended USER parity

See the [advanced mode API and configuration](modes.md). Runtime qualification is deferred.


## APB5 wide USER with queued and legacy peers

See the [combined mode API](combinations.md). Runtime qualification is deferred.


## APB5 active and passive UVM observation

See the [peer and monitor API](peer_modes.md). Runtime qualification is deferred.

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](train.md).

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.
