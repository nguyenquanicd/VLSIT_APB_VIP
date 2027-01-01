# apb_vip

## 1. Purpose and spec_rev

Verification IP for `ARM IHI 0024C (ID042910), APB v2.0`, profile `PROF-01`, VIP version `0.1.0`. It drives, observes, and checks the APB interface. Implementation candidate for S4. Simulation qualification and release remain pending.

## 2. Quickstart (three steps)

```systemverilog
import apb_vip_pkg::*;

apb_cfg cfg = apb_cfg::type_id::create("cfg");          // 1. cfg, interface, role
cfg.vif  = vif;
cfg.role = VIP_HOST;                                   //    or VIP_DEVICE; is_active = 0 for passive
uvm_config_db #(apb_cfg)::set(this, "agent", "cfg", cfg);  // 2. set it and create the agent
agent = apb_agent::type_id::create("agent", this);
seq = apb_base_seq::type_id::create("seq");              // 3. optional: start a sequence
seq.start(agent.sequencer);
```

Runnable examples: `examples/quickstart/` (host connected to device, no DUT) and `examples/passive/`.

## 3. Configuration

| Knob | Type | Default | Legal values | Runtime-changeable |
|---|---|---|---|---|
| `is_active` | bit | 1 | 0, 1 | no |
| `role` | vlsit_vip_role_e | VIP_HOST | VIP_HOST, VIP_DEVICE | no |
| `en_monitor_ap` | bit | 1 | 0, 1 | no |
| `en_cov` | bit | 1 | 0, 1 | no |
| `en_txn_chk` | bit | 1 | 0, 1 | no |
| `zero_delays` | bit | 0 | 0, 1 | next item |
| `idle_value` | vlsit_vip_idle_e | VIP_IDLE_X | X, ZERO, RANDOM, HOLD | next item |
| `drain_time_ns` | int unsigned | 100 | > 0 | no |
| `trace_en` | bit | 0 | 0, 1 | no |
| `rec_en`, `xchk_en`, `eot_chk_en` | bit | 1 | 0, 1 | no |
| `expect_traffic` | bit | 1 | 0, 1 | no |
| `gap_max` | int unsigned | 3 | Uniform idle gap 0 through gap_max. A directed gap may exceed the random limit. | No |
| `wait_max` | int unsigned | 3 | Uniform wait selection from zero through this bound. Directed values may exceed it. | No |
| `error_pct` | int unsigned | 0 | Legal response error probability from 0 to 100. Explicit response overrides distribution. | No |
| `default_prot` | logic [2:0] | 0 | Unspecified metadata. An explicit item takes precedence. | No |
| `max_wait_cycles` | int unsigned | 16 | Performance threshold. Zero disables the recommendation and is logged. | No |
| `req_depth` | int unsigned | 1 | Only one outstanding request supported. | No |
| `reset_flush` | bit | 1 | Required for this profile. Reject disabling it. | No |

The test owns the cfg; components only read it (VCFG-06). `in_reset` and `outstanding` are maintained by the monitor.

## 4. Interface and widths

Interface `apb_if`; clock `pclk`, reset `presetn` (active-low). Clocking blocks `host_cb`, `device_cb`, `mon_cb`.

| Macro | Parameter | Default | Legal values | Unit |
|---|---|---|---|---|
| `APB_VIP_ADDR_WIDTH` | `PARA_ADDR_WIDTH` | 32 | 32 | bit |
| `APB_VIP_DATA_WIDTH` | `PARA_DATA_WIDTH` | 32 | 32 | bit |

This build validates both widths as 32 at initialization. One compile supports one set of widths (VIFC-08).

## 5. Ports and transaction types

- `agent.ap`: `uvm_analysis_port #(apb_item)`, one new item per observed transfer. A subscriber that keeps or modifies an item clones it first (VMON-02).
- `uvm_config_db` key: `cfg` of type `apb_cfg` at the agent path (VCFG-05).
- `item_done()` meaning: completion or reset abort. The host retains one in-flight item through all waits. The reactive driver accepts a response override at SETUP.

## 6. Check list

Disable one check: `cfg.waive("<CHECK_ID>", "<reason>")`. Groups: `cfg.rec_en`, `cfg.xchk_en`, `cfg.eot_chk_en`. Whole checker: `+define+APB_VIP_CHK_OFF`. The end-of-test summary lists every check with `ACTIVE`, `WAIVED`, or `NOT_EXERCISED`.

| Check ID | Requirement | Strength | Role | Owner |
|---|---|---|---|---|
| `APB_ERRM_PSEL_X` | VREQ-APB-0001 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PENABLE_X` | VREQ-APB-0002 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PWRITE_X` | VREQ-APB-0003 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PADDR_X` | VREQ-APB-0004 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PPROT_X` | VREQ-APB-0005 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PSTRB_X` | VREQ-APB-0006 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRS_PREADY_X` | VREQ-APB-0007 | MUST | S | hdl/apb_checker.sv |
| `APB_ERRS_PSLVERR_X` | VREQ-APB-0008 | MUST | S | hdl/apb_checker.sv |
| `APB_ERRM_PWDATA_X` | VREQ-APB-0009 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRS_PRDATA_VALID` | VREQ-APB-0010 | MUST | S | hdl/apb_checker.sv |
| `APB_ERRM_PSTRB_READ_ZERO` | VREQ-APB-0011 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PADDR_STABLE` | VREQ-APB-0012 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PWRITE_STABLE` | VREQ-APB-0013 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PPROT_STABLE` | VREQ-APB-0014 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PSTRB_STABLE` | VREQ-APB-0015 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PWDATA_STABLE` | VREQ-APB-0016 | MUST | M | hdl/apb_checker.sv |
| `APB_RECS_PSLVERR_QUIET` | VREQ-APB-0017 | SHOULD | S | hdl/apb_checker.sv |
| `APB_ERRM_PENABLE_ENTRY` | VREQ-APB-0018 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PENABLE_SETUP` | VREQ-APB-0019 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PSEL_WAIT` | VREQ-APB-0020 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRM_PENABLE_EXIT` | VREQ-APB-0021 | MUST | M | hdl/apb_checker.sv |
| `APB_ERRB_PENDING_AT_EOT` | VREQ-APB-0022 | MUST | B | uvm/apb_txn_checker.svh |
| `APB_RECM_PADDR_IDLE_HOLD` | VREQ-APB-0023 | SHOULD | M | uvm/apb_txn_checker.svh |
| `APB_RECS_PREADY_LATENCY` | VREQ-APB-0024 | SHOULD | S | uvm/apb_txn_checker.svh |

## 7. Coverage summary

Covergroups in `uvm/apb_coverage.svh`; every name carries its coverage ID. No coverage closure claimed. Use observed transfers, sample events and checker counters. A real simulator database is required.

## 8. Extension points

- Subclass `apb_item`, `apb_cfg`, or a sequence, and register a factory override.
- Hook methods: `pre_drive(item)`, `post_drive(item)` in the drivers; `post_observe(item)` in the monitor (VDRV-06).
- Subscribe to `agent.ap`. No `uvm_callback` (VP-03).

## 9. Error injection

Set `inj` on an item or start `apb_error_seq` with `inj_kind`; the item's `exp_chk_id` names the check that must fire.

The host and device fault sequences accept either an explicit injection selector or the expected check ID. Configure a matching peer and prerequisites, e.g. a waiting peer for select-drop or a zero-wait peer for a single-cycle invalid data pulse. The pending case is a stream-level unit test. B-role sequences run on null and require a coordinator with blocking request and result ports. Only the testbench owns reset.

## 10. Debug

`cfg.trace_en = 1` records transactions and writes `<agent path>.trace.log`. Every message ID is a check ID or `APB_VIP_<TOPIC>`.

## 11. Limitations

Only PROF-01 A32/D32 is supported by this candidate. Alternate revisions, multi-select arbitration, RAL, formal proof and target side effects are excluded. The self-test counterpart tasks are reserved for S5. Icarus 12.0 cannot compile all required language constructs. No qualification is claimed.

## 12. Compile and run

File lists in `sim/`: `apb_vip.f` (VIP only), `apb_vip_lint.f` (hdl only), `quickstart.f`, `passive.f`, `selftest.f`. `sim/run.py` builds and runs one of them with your simulator command templates. Use the external run reports for tool versions and actual outcomes. Do not run a build from the source directory.

## Extended transfers

[Block API, protocol options and limitations](spec/block_api.md) · Development source, verification deferred.


## Responder extension

Parameterized APB target with APB5 wakeup, user fields, byte lanes and programmable wait/error responses. [Integration and limitations](spec/responder.md). Verification deferred.


Use a separate responder instance in place of the existing device driver. AW selects 1–32 address bits, DW selects 8, 16 or 32 data bits. UW controls user width.

**Current limits** — AW 1–32, data 8/16/32, independent nonnegative USER widths. APB4 sequences keep their original ABI.


## Extended profile

[APB5 variable-width host, parity generation and byte packing](spec/extensions.md). The extended profile documents optional modes beyond the baseline above. Verification is deferred.


## Parameterized APB5 UVM host

See the [profile API and configuration](spec/profiles.md). Runtime qualification is deferred.


## APB5 queued target and extended USER parity

See the [advanced mode API and configuration](spec/modes.md). Runtime qualification is deferred.


## APB5 wide USER with queued and legacy peers

See the [combined mode API](spec/combinations.md). Runtime qualification is deferred.


## APB5 active and passive UVM observation

See the [peer and monitor API](spec/peer_modes.md). Runtime qualification is deferred.


## APB5 setup through completion

See the [decoded transfer API](spec/monitor.md). Clone any published transaction before retaining or modifying it. Runtime qualification is deferred.


## Constrained stimulus and functional coverage

See [sequence classes and monitor coverage](spec/stimulus.md). Runtime qualification remains deferred.


## Sequenced operations

See [multi-step UVM operations](spec/services.md) for command fields and an example.


## Parameterized UVM integration

AW, DW and UW match the responder interface. USER fields above 32 bits are packed in successive low-to-high pairs of side words. Address and write USER form request pairs. Read and response USER form reply pairs. The typed APB5 source remains in apb_profile_pkg.

See [interface types and example](spec/typed_uvm.md).

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](spec/train.md).

## Multi-peripheral access

See [APB routing and register access](spec/routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](spec/user_widths.md) for zero-width channels, packet packing and truncation policies.

## APB3 byte writes

See [legacy byte access](spec/legacy_bytes.md) for explicit storage windows, strobe merging and wait-state handling.

## Parameterized pin checks

Added 6 optional [pin assertions and trigger covers](spec/wide_checks.md) for apb5_link_if. Runtime verification is deferred.

## Optional sparse storage

Enable the [sparse target](spec/sparse_target.md) for byte storage, protection checks and per-region wait cycles. The default reply API remains available.

## Byte span trains

See [Combine masked byte spans in one typed APB transfer train](spec/span_train.md). Runtime qualification remains NOT_RUN.

## Strided spans

See [Plan signed row strides for masked APB access trains](spec/strided_rows.md). Runtime qualification remains NOT_RUN.

## Register side effects

See [Model APB register field side effects at successful access completion](spec/register_effects.md). Runtime qualification remains NOT_RUN.

## Received parity

See [Observe peer parity across APB5 setup wait and completion cycles](spec/received_parity.md). Runtime qualification remains NOT_RUN.

## Parity across peripheral routing

See [Route APB5 check pins with peripheral selection](spec/parity_routing.md). Runtime qualification remains NOT_RUN.

## APB3 boundary parity

See [Generate APB5 check pins at legacy APB3 bridge boundaries](spec/legacy_parity.md). Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](spec/resize_parity.md). Runtime qualification remains NOT_RUN.

## Mixed sparse and external APB5 regions

See [Mixed sparse and external APB5 regions](spec/mixed_regions.md). Runtime qualification remains NOT_RUN.
