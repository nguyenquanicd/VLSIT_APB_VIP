# APB4 · Parameterized APB5 UVM host

## Usage

Create apb_profile_pkg::source_agent #(AW,DW,UW). Set vif in uvm_config_db with the matching virtual apb5_link_if specialization. Configure watchdog in clocks. The item carries address, strobes, protection and user fields. Read data and status return in the same object.

## Integration

APB data is 8/16/32 bits. Use apb5_link_if for USER widths above 32. The legacy responder and APB4 agent retain their original packet formats.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [uvm/apb_profile_pkg.sv](../uvm/apb_profile_pkg.sv)

See [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.


## APB5 queued target and extended USER parity

See the [advanced mode API and configuration](modes.md). Runtime qualification is deferred.
