# APB4 · APB5 active and passive UVM observation

## Usage

Connect source_agent.monitor.observed to an analysis subscriber. The monitor publishes a new transfer_item at each completed access with its complete request and response USER, protection, read data and status. It runs for active and passive agents and never drives the bus. Set the typed vif on both components, or at the existing driver path.

## Integration

Publish only completed accesses. Supply an apb5_link_if of the matching type.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [uvm/apb_profile_pkg.sv](../uvm/apb_profile_pkg.sv)

See [combined transfers](combinations.md), [advanced modes](modes.md), [profile API](profiles.md), [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](train.md).

## Multi-peripheral access

See [APB routing and register access](routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

## Optional sparse storage

Enable the [sparse target](sparse_target.md) for byte storage, protection checks and per-region wait cycles. The default reply API remains available.
