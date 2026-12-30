# APB4 · APB5 setup through completion

## Usage

The APB5 profile publishes setup fields including wakeup, protection and request USER along with completion data, response USER and wait_cycles. A replaced setup or an interrupted access publishes its original request. The APB4 baseline keeps its original monitor.

The APB5 profile exports source_agent.monitor.observed as transfer_item. Use outstanding_ap for count changes and in_reset for reset state. A request opens on setup, then closes on an accepted access, dropped selection, a new setup, expiration or reset. Fields are sampled through monitor_cb. Status 0 means success, 1 peripheral error, 2 reset, 3 framing and 4 timeout.

Each published object is a new observation. Call clone() before retaining or modifying a received transaction.

## Integration

Set drain_time_ns and decode_limit via uvm_config_db of int unsigned on the profile monitor. Limit is in wait cycles. Zero disables the timeout.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [hdl/apb_advanced.sv](../hdl/apb_advanced.sv)
- [uvm/apb_profile_pkg.sv](../uvm/apb_profile_pkg.sv)

See [target behavior](peer_modes.md), [combined transfers](combinations.md), [advanced modes](modes.md), [profile API](profiles.md), [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.


## APB5 access stability

The monitor compares address, direction, protection, request USER and strobes to setup throughout access and waits. Write data and write USER are compared only on writes. Unknown control, nonzero read strobes and unknown completion error are reported as malformed. Status 3 marks malformed completion. Reset and timeout retain their own status.

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](train.md).
