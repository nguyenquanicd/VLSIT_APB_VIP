# APB stimulus and coverage

Use apb_profile_pkg and specialize the sequence with the same AW, DW and UW as source_agent. Constrain access_item, start on source_agent.sequencer and inspect last_item.status. Addresses are naturally aligned. APB4 keeps its existing injection API. Set the agent bit en_cov through uvm_config_db. Span counts access cycles including waits.

## Sequence classes

- access_seq
- read_seq
- write_seq
- full_write_seq
- one_lane_seq
- boundary_seq
- privileged_seq

## Example inside a UVM task

```systemverilog
apb_profile_pkg::one_lane_seq #(32,32,8) s = new();
if (!s.randomize() with { access_item.address == 'h100; }) $fatal;
s.start(agent.sequencer);
```

## Coverage

With en_cov enabled the monitor supplies the subscriber independently of external listeners. COV-APB-OUTCOME samples malformed and reset-aborted records. COV-APB-MODES excludes those records and crosses write with span and each remaining field individually.

Observed fields include write, protection, wakeup, status, wait_cycles. These are coverage definitions. No coverage percentage or compliance result is available.

## Source files

- [uvm/apb_profile_pkg.sv](../uvm/apb_profile_pkg.sv)


## Sequenced operations

See [multi-step UVM operations](services.md) for command fields and an example.
