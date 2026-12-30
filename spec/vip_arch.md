# APB VIP architecture and API · v1

**Gate 2 review pending** · 2026-12-30 · VLSIT_OPEN_VIP_CORE · apb_vip_run_001  
[Approved specification v0.3](../01_spec/apb_vip_spec.md) · [Plan v1](../02_plan/vplan.md) · [Requirements](../02_plan/requirements.csv) · [Configuration](vip_config.json)

## 1. Summary

| Decision | Scope and authority |
|---|---|
| Protocol | ARM IHI 0024C (ID042910), APB v2.0, one selected peripheral per agent. PROF-01 and VAR-01 use 32-bit addresses and data, four byte lanes and three protection bits. |
| Roles | ROLE-01 drives requests, ROLE-02 reacts to them, ROLE-03 observes without a driver. All roles can check and measure traffic. |
| Inventory | 38 requirements, 21 pin properties and 3 transaction checks. See [check ownership](#4-check-inventory) and [qualification](#6-qualification-structure). |
| Tests | 67 configured tests per variant. The three approved seeds give 201 primary invocations. Mutation, independent standard vectors and external RTL runs require additional evidence. |
| Implementation | New VLSIT implementation on the shared base. Configuration targets VIP 0.1.0. This review covers planned behavior only. |

Nguyen Quan approved the scope and specification and confirmed independent review under VQUA-09. Codex prepared this design proposal. Keep implementation separate from the reviewer. The user selected Icarus on WSL2. Width, build strategy, omitted RAL and formal profiles, and recommendation thresholds follow the approved specification. The proposed partition follows the [flow rules](https://github.com/nguyenquanicd/VLSIT_ASIC_VIP_DESIGN_AI_FLOW/blob/d27f1da35e6d1f98e8bb7e8c56198c0ad0cf99b4/spec_template/VLSIT_VIP_Design_Rule.md) at d27f1da35e6d.

## 2. Structure

```text
            apb_cfg per instance · vif / role / enables / limits
                                  │
sequences → apb_sequencer → selected active driver → host_cb OR device_cb
                                  ↑                          │
                        private req_fifo                     ▼
                                  │                apb_if · APB pins
                                  │                    │          │
                                  └── apb_monitor ← mon_cb   apb_checker
                                          │                     │
                           ┌──────────────┴────────────┐        │
                      sample_ap                  ap → clients   │
                           │                           │        │
                       apb_txn_checker             apb_coverage │
                           └────────── per-instance summary ────┘
```

The monitor samples pins independently of both stimulus paths. Only the reactive driver consumes the request FIFO. Coverage and transaction checking subscribe to the observed streams they need. The agent publishes its monitor port even when passive, subject to the publication enable. The checker lives in the interface. There is one pin-check owner per physical interface. When two active agents share an interface in the quickstart, appoint one summary and control owner for that checker. A second agent must not install conflicting masks or double count the stream.

| Planned area | Responsibilities and invariants |
|---|---|
| `base/` | Use the generator's `vlsit_vip_base_pkg` 2.0.0 for agent, monitor, driver, transaction checker and coverage bases, plus self-test support. Confirm base identity at build. No edits to bundled files. |
| `hdl/` | `apb_defines.svh` binds widths and revision. `apb_chk_pkg.sv` supplies index, ID and mask lookups. `apb_checker.sv` is a checker interface with guarded reports. `apb_if.sv` supplies pins, modports, clocking and one embedded checker. Compile without UVM. |
| `uvm/apb_vip_pkg.sv` | Single package. Include cfg, item, sequencer typedef, monitor, transaction checker, coverage, drivers, agent and sequences in dependency order. Classes are not parameterized. Bind the virtual interface once as `apb_vif_t`. |
| `apb_cfg`, `apb_item` | One immutable runtime configuration per instance. One transaction type carries request, response, timing, status, malformed reason and separate injection controls. New objects for each publication. Clone before retention or modification. |
| `apb_driver_host` | Consume one item at a time. Insert configured gap, present SETUP, preserve the request through ACCESS and all waits. Return a completed item exactly once. Pre-stage a following item for a zero-gap pair without overlapping requests. |
| `apb_driver_device` | Preload response policy. At SETUP consume the private request without waiting for a completed item. Resolve response in time for the first ACCESS or deliberately insert waits. Never depend on a blocking analysis subscriber. |
| `apb_monitor` | Decode using mon_cb only. Emit one private setup snapshot, ordered sample records and fresh observed transfer objects. Mark aborted or malformed traffic, rearm on clean SETUP and never report protocol errors. |
| `apb_txn_checker`, `apb_coverage` | The checker owns stream and end-of-test rules. Coverage samples observed events, antecedents and detected injections. Keep malformed, aborted, ordinary and negative bins separate. |
| `apb_agent`, `uvm/seq/` | Always build the monitor. Build checker and coverage according to enables. Only active instances create sequencer and one driver. The base sequence and 14 capability sequences use cfg and factory overrides. B scenarios run in the external test coordinator. |
| `selftest/`, `examples/`, `sim/` | Separate independent counterpart, test base, tests and regression list from quickstart and passive examples. Simulation lists compile UVM, base, defines, check package, checker, interface, VIP package, test package and top in order. Keep results outside source directories. |

No design-specific hierarchy references, target register prediction, cross-bus translation or model of an external RTL implementation belongs here. Verification-only metadata stays outside S0–S4. No departure from the VFIL-01 layout is proposed.

## 3. Interface and timing

| Item | Decision |
|---|---|
| Request outputs | M owns psel, penable, pwrite, paddr[31:0], pwdata[31:0], pstrb[3:0] and pprot[2:0]. Lane i maps to bits 8i through 8i+7. Preserve the raw address and metadata. |
| Response outputs | S owns pready, prdata[31:0] and pslverr. Test a fixed-low response wire separately. The testbench owns pclk and active-low presetn. |
| Widths | PARA_ADDR_WIDTH and PARA_DATA_WIDTH bind APB_VIP_ADDR_WIDTH and APB_VIP_DATA_WIDTH respectively. Defaults and only accepted values are 32. Validate both and the derived strobe width before traffic. |
| Timing | Rising pclk. host_cb and device_cb drive only owned outputs. mon_cb has inputs only. Use input #1step and output #1 with 1 ns / 1 ps timescale. Reserve direct assignments for documented initialization and asynchronous reset. |
| Reset | Assertion wins over simultaneous acceptance. Set in_reset, cancel scheduled responses, drive reset values, close the outstanding handshake once as ABORTED_BY_RESET and flush the FIFO. Publish a single abort if a request was open. Clear history and invalidate pre-reset snapshots. Reset of an idle port produces no transfer. |
| Restart | The testbench spans at least one sampled reset edge. Release the local driver after one clean idle edge. Observe external SETUP immediately after release. Check the previous sampled reset level for an orphan ACCESS. |
| Idle | M drives select and enable low, retains direction and clears strobes. S defaults ready high and error low. Default inactive payloads to X. ZERO, RANDOM and HOLD are selectable. Preserve known control values defined in §4.3 of the specification. |

**Observation order.** Publish a sample snapshot before resolving the event for that edge. The sample stream owns progress counting. The completed-item stream owns payload comparison and ordinary coverage. Use the same edge timestamp to correlate both, never increment depth or waits on both paths. A private FIFO of depth one has a nonblocking producer. Overflow is an auxiliary failure. A stale response cannot cross a reset epoch.

| Sample | Request side | Response side and observable result |
|---|---|---|
| SETUP | Selected, enable low. Capture all fields once. | Ignore early ready and status. Send one private request to the device path. Depth becomes one. |
| First ACCESS | Enable high, selection held. | A high ready completes immediately. Otherwise increment wait count once. |
| Additional ACCESS | Preserve selected controls and write bus. | Each low ready adds one wait. Sample status only when ready goes high. On a successful read consume data at that same edge. |
| After completion | Deassert enable. Start a new SETUP immediately or become idle. | Publish one item with raw status and timestamps. item_done denotes completion or abort. Depth returns to zero. No wire transaction ID. |

A response error is a valid completion. Keep raw read data for debug but exclude it from successful comparisons on error. No inference about write rollback is made. Compare active write lanes only for semantic data equivalence while enforcing the full write-bus stability rule. A selected read always carries a zero mask. Arbitrary low address bits and zero-mask writes receive no extra protocol restriction.

## 4. Check inventory

The index is the configuration bit. The interface owns 0–20. The independent transaction checker owns 21–23. ERR maps to UVM_ERROR and REC to UVM_WARNING. The checker uses the approved expressions unmodified and reports each ID once per violating sample or defined event.

| Index | Check ID | Requirement | Strength | Role | Type | Injection |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | APB_ERRM_PSEL_X | VREQ-APB-0001 | MUST | M | SVA | INJ-001 |
| 1 | APB_ERRM_PENABLE_X | VREQ-APB-0002 | MUST | M | SVA | INJ-002 |
| 2 | APB_ERRM_PWRITE_X | VREQ-APB-0003 | MUST | M | SVA | INJ-003 |
| 3 | APB_ERRM_PADDR_X | VREQ-APB-0004 | MUST | M | SVA | INJ-004 |
| 4 | APB_ERRM_PPROT_X | VREQ-APB-0005 | MUST | M | SVA | INJ-005 |
| 5 | APB_ERRM_PSTRB_X | VREQ-APB-0006 | MUST | M | SVA | INJ-006 |
| 6 | APB_ERRS_PREADY_X | VREQ-APB-0007 | MUST | S | SVA | INJ-007 |
| 7 | APB_ERRS_PSLVERR_X | VREQ-APB-0008 | MUST | S | SVA | INJ-008 |
| 8 | APB_ERRM_PWDATA_X | VREQ-APB-0009 | MUST | M | SVA | INJ-009 |
| 9 | APB_ERRS_PRDATA_VALID | VREQ-APB-0010 | MUST | S | SVA | INJ-010 |
| 10 | APB_ERRM_PSTRB_READ_ZERO | VREQ-APB-0011 | MUST | M | SVA | INJ-011 |
| 11 | APB_ERRM_PADDR_STABLE | VREQ-APB-0012 | MUST | M | SVA | INJ-012 |
| 12 | APB_ERRM_PWRITE_STABLE | VREQ-APB-0013 | MUST | M | SVA | INJ-013 |
| 13 | APB_ERRM_PPROT_STABLE | VREQ-APB-0014 | MUST | M | SVA | INJ-014 |
| 14 | APB_ERRM_PSTRB_STABLE | VREQ-APB-0015 | MUST | M | SVA | INJ-015 |
| 15 | APB_ERRM_PWDATA_STABLE | VREQ-APB-0016 | MUST | M | SVA | INJ-016 |
| 16 | APB_RECS_PSLVERR_QUIET | VREQ-APB-0017 | SHOULD | S | SVA | INJ-017 |
| 17 | APB_ERRM_PENABLE_ENTRY | VREQ-APB-0018 | MUST | M | SVA | INJ-018 |
| 18 | APB_ERRM_PENABLE_SETUP | VREQ-APB-0019 | MUST | M | SVA | INJ-019 |
| 19 | APB_ERRM_PSEL_WAIT | VREQ-APB-0020 | MUST | M | SVA | INJ-020 |
| 20 | APB_ERRM_PENABLE_EXIT | VREQ-APB-0021 | MUST | M | SVA | INJ-021 |
| 21 | APB_ERRB_PENDING_AT_EOT | VREQ-APB-0022 | MUST | B | CLASS | INJ-022 |
| 22 | APB_RECM_PADDR_IDLE_HOLD | VREQ-APB-0023 | SHOULD | M | CLASS | INJ-023 |
| 23 | APB_RECS_PREADY_LATENCY | VREQ-APB-0024 | SHOULD | S | CLASS | INJ-024 |

**Control and reporting.** Associate the same ID with the property, expected report, paired antecedent cover and summary. Report antecedent count, firing count, any waiver and NOT_EXERCISED per instance. SIG and SEQ stay in HDL. A pending request at check_phase, idle hold and excessive latency remain CLASS checks. The latency recommendation fires once at wait 17 by default. The transfer stays open. A separate fatal run watchdog handles stalled tests.

| Use | M properties | S properties | B checks |
|---|---|---|---|
| Normal simulation, including passive | Assert and cover | Assert and cover | Observe and report in the transaction checker |
| Optional future formal requester view | Assert and cover | Assume | Outside HDL proof |
| Optional future formal completer view | Assume | Assert and cover | Outside HDL proof |

Formal proof is excluded. The conditional rows document direction only. An enabled future formal profile would need a new scope review. Auxiliary width, capacity and configuration failures remain separate from the 24 protocol and stream IDs.

## 5. Usability contract

| ID | Implementation commitment | Review or acceptance point |
|---|---|---|
| UC-01 | Import `apb_vip_pkg` only for the VIP API. Its package owns the virtual-interface and sequencer typedefs. | Compile a client without importing internal checker files. |
| UC-02 | Create apb_cfg with vif and role. Set the typed cfg at the exact agent path with key cfg, then create the agent. Optionally start a sequence on an active instance. | The HDL top publishes the interface before run_test. Reject missing cfg or vif, invalid roles, unsupported options and inconsistent values as APB_VIP_CFG during build. |
| UC-03 | The requester waits for an item. Default traffic uses independent random gaps and waits in 0–3, no response errors and no injected fault. | Check bounds and a directed zero-delay run. Do not shorten a wait imposed by the peer. |
| UC-04 | Set VIP_HOST or VIP_DEVICE separately from is_active. In passive mode omit the driver, response machinery and sequencer. | Probe output ownership externally. Verify independent labels, cfg handles and counters on two instances. |
| UC-05 | Bind width macros at compile time. Configure delay, error and protection at runtime before the run. | Reject a wrong width under APB_AUX_WIDTH. Reject req_depth other than one and reset_flush disabled. No change of knobs in flight. |
| UC-06 | Agent distributes reasoned per-ID controls, rec_en, xchk_en and eot_chk_en. APB_VIP_CHK_OFF disables HDL checking for debug. | Log disabled groups at startup and report them at end. No disabled check earns missing evidence. No mandatory waiver. |
| UC-07 | The checker report ID equals the check ID. Include requirement, clause, expected and observed values and sample time. | UVM_LOW summaries and UVM_HIGH optional traces. Emit independent logs per instance. |
| UC-08 | The apb_quickstart_test example connects a host and a device on one port for a clean write and read. | Example only. Supply a separate passive example. Require a first-time reader trial before release. |
| UC-09 | Top owns reset. Drivers complete every pending sequencer handshake exactly once on abort. Monitor clears in_reset after release. | Exercise every phase and the completion boundary. Follow each abort with a fresh transfer and check for stale output. |
| UC-10 | idle_value governs inactive payloads. Qualify response data and enabled byte lanes independently. | Check X and Z separately. An inactive payload may be X. A successful read with unknown data must be detected. |
| UC-11 | A sequence sets inj and exp_chk_id. The owner driver alone perturbs the pins. The pending-at-end case is a checker harness event. | No callbacks. For independent negative evidence inject from the separate counterpart. Verify recovery with a clean transfer. |
| UC-12 | README follows VDOC-01. Include clock assumptions, widths, knobs and legal values, port ownership, checks, diagnostics, limitations, tools and examples. | Expose factory overrides, pre_drive, post_drive, post_observe and subscriber hooks. Record via do_record and convert2string. |
| UC-13 | Pin VIP 0.1.0 and spec_rev ARM IHI 0024C (ID042910) in package and CHANGELOG. | Record base and build hashes in the manifest independently of specification revision 0.3 and Gate 2 package v1. |

**Runtime defaults.** gap_max and wait_max are 3. Directed delays can exceed the random bounds. error_pct is 0 with legal range 0–100. Explicit response and protection fields take priority over distributions and default_prot 0. max_wait_cycles defaults to 16. A zero setting disables only the performance recommendation with a warning. req_depth is 1 and reset_flush is 1. The test owns the cfg. en_monitor_ap controls client publication without disrupting the private response path. Internal stream consumers retain access while enabled. en_txn_chk and en_cov control their own subscribers. trace_en adds records without changing timing.

## 6. Qualification structure

The [generated verification plan](../02_plan/vplan.md) and [traced copy of the specification](../02_plan/apb_vip_spec_traced.md) supply the ID mapping. The following execution rules complete that mapping. [Section A](#appendix-a-verification-scenarios) ties each configured test to a stimulus and an observable acceptance criterion.

| Method | Independent source | Required evidence for VAR-01 |
|---|---|---|
| Standard suite | Before execution an independent reviewer derives expected traces, legal choices, IDs and severity from the pinned Arm clauses. Distinguish project policies explicitly. | For each in-scope rule, compare observed phases, fields, response, messages and coverage against the reviewed vector. Record the clause, boundary, expected outcome, actual outcome and unique log. Separate register-specific behavior from protocol meaning. |
| VIP self-test | A separately authored protocol counterpart supplies controlled legal and malformed behavior for self-test only. No driver, decoder or checker code is shared. | Run every configured test, per-ID mutation and boundary subcase. Compare reconstructed transactions with independent stimuli. Exercise positive and negative assertion triggers. Preserve logs, counters, coverage database and failures. |
| Independent RTL | Only at S5, after the VIP is frozen, use externally approved pre-existing RTL and connection-only glue. No generated stand-in, behavioral replacement or loopback. | Check origin, license, pinned revision, clean build inputs, hierarchy and native regression. Require its original pass criteria before each integration. Exercise M against a real completer, S against a real requester and B observing two real endpoints. Record independent pin evidence and no-drive proof for B. |

Use the standard to resolve discrepancies. A missing native baseline blocks the corresponding integration. Never change the expected behavior to match the peer. No cross-method log reuse. Record tool version, command, source and build hashes, top, variant, seed, exit code, accepted counts and log paths. VQUA-13/14 and VDUT-01 through VDUT-08 remain mandatory.

### Regression accounting

| Test family | Per seed | Across three seeds | Acceptance |
| --- | --- | --- | --- |
| Positive | 24 | 72 | One legal trace per check, no unexpected report and antecedent observed. |
| Negative | 24 | 72 | Exact expected error or recommendation once within its window. |
| Capabilities | 14 | 42 | One test per capability with independent observation or a bounded unit harness. |
| Topics | 5 | 15 | Passive operation, two instances, inactive X, mid-transfer reset and two simultaneous faults. |

**Reading the generated totals.** The vplan summary counts 11 distinct capability tests used as the primary positive test of a requirement. Section 4 of that plan also lists CAP-012, CAP-013, CAP-014. These exercise faults and accounting for requirements whose primary tests are already check pairs. Count each of the 14 capabilities once, then include the five topic tests from the configuration. The 24 check pairs contribute 48 individual traces per seed.

The run setting seeds is the count 3. At S5 pass `--seed-list 1,17,101` explicitly and check the observed seed identities in addition to the count. The default numeric range would select the wrong seeds.

For each of the seeds 1, 17 and 101, schedule all 67 entries for VAR-01, then rerun each of the 24 negative tests with only the targeted check disabled. This gives **201 primary invocations plus 72 mutation reruns** before boundary subcases, standard-based runs and external regressions. Counts describe scheduling slots. An isolated unit trace still needs its own result. No simulation was run at Gate 2.

Declare each negative expectation through vlsit_vip_expect_catcher before stimulus. Use the exact ID, severity, min=max=1, instance and bounded sample window. SAME fires on the injected sample, NEXT at the obligated next sample, transaction checks on the defined event or check_phase. Missing, extra, unrelated, late or wrong-severity reports fail. For double fault declare two independent windows. A mutation is killed only when the rerun fails specifically because the expected report is missing. A compile failure, crash or timeout never kills a mutation.

### Completion and coverage

The test owns the scenario objection. The monitor holds its own objection through an active transfer and drain_time_ns. End only after expected observed completions and zero outstanding work. A safety timeout fails separately. Reject empty runs unless the test explicitly expects none. The pending-at-end test uses a bounded isolated checker harness to avoid deadlock. At report_phase collect seed, build identity, counts, active controls, outstanding depth, exclusions and missing antecedents.

Track all 36 derived coverage items and all eight additional goals in specification §9. A coverage record in the configuration contains at most one bound pointer. Use the full bound_refs lists from requirements.csv, all ten boundary rows and the extra crosses, including multi-bound requirements. Zero-error runs alone do not establish exercise. Apply VCOV-06 with a documented category and reason to any exclusion. Never remove a supported feature to accommodate a tool.

| Boundary | Quantity | Required trials |
| --- | --- | --- |
| BND-001 | SETUP duration | Observe SETUP once. Exercise no SETUP and a repeated SETUP separately. |
| BND-002 | Read byte mask | Exercise mask 0 on reads. Pulse 1 and each other one-hot bit separately. |
| BND-003 | Write byte mask | Exhaust all 16 masks. No wider value is representable. Check byte mapping independently. |
| BND-004 | Local outstanding requests | Observe empty and one open request. Inject depth two only in an isolated overflow test. Test pending-at-end separately. |
| BND-005 | Wait budget at default setting | Measure 0, 1 and 16 waits. At 17 expect a recommendation once. Continue past 17 without repeating it. |
| BND-006 | Address encoding | Exercise address 0 and 0xffffffff, walking bits and low-bit patterns. Check raw preservation. |
| BND-007 | Data encoding | Use data 0, 0xffffffff and byte-unique patterns on reads and writes. Compare enabled lanes only. |
| BND-008 | Protection encoding | All codes 0–7 crossed with direction and lane class. No wider pin value exists. |
| BND-009 | Address width | Compile or elaborate address widths 31 and 33 separately around the legal 32. |
| BND-010 | Data width | Exercise data width 32 and reject 31, 33 and a whole-byte unsupported width separately. |

## 7. Risks and open questions

| Risk | Consequence and action |
|---|---|
| Native simulator support, DEC-010 | The requested Icarus Verilog 12.0 and vvp on Ubuntu WSL2 passed the four-state probe. Both concurrent assertion probes, clocking block, covergroup and class constraint probes failed compilation. See [probe log](../../../../logs/apb_icarus_probe12.log). These are language probes only. Full native VIP execution is blocked on that build. Preserve the API, timing, properties and coverage. No silent fallback, assertion suppression or credit for unexecuted tests. |
| Toolchain readiness | IEEE 1800.2-2020 is the target. Accellera UVM 2020.3.1 is proposed and unconfirmed. Confirm the library and slang before type checking. Verilator 5.020 is lint-only with and without VLSIT_VIP_FORMAL. Use sv_portability_lint.py too. Record exact versions. Missing compile or smoke evidence blocks VIP-1. |
| Isolation and event ordering | At S4 check same-edge sampling, private FIFO order, reset cancellation, observer ownership and actual assertion activation before relying on test counts. The scenario review below is static. |
| Automation completeness | Preserve the 38 requirement IDs. Run the width rejection and hint-default checks even where no check ID exists. Record auxiliary subcases separately. Verify the real seed list, coverage crosses and mutation evidence instead of inferring them from a count. |
| Review and independence, DEC-009 | Nguyen Quan confirmed independent review for Gate 1. Retain separation from implementation and require independent review of the standard vectors and physical evidence at S5. No waiver requested. |
| Source revision, DEC-012 | The generated plan lists this assumption under open decisions because the resolution contains “reopen”. The specification has no Open decision row. Issue C remains the reviewed baseline. Reassess only if a relevant correction is identified. |

## 8. Approval

Do you approve Gate 2 package v1 covering [requirements.csv](../02_plan/requirements.csv), [vplan.md](../02_plan/vplan.md), [vip_config.json](vip_config.json) for VIP 0.1.0 and this architecture including Appendix A, with PROF-01, VAR-01, 24 checks and 67 configured tests? Reply **APPROVE**, **REVISE** or **STOP**.

Approval permits S4. It neither clears the simulator dependency nor accepts any implementation, qualification or release evidence.

## Appendix A. Verification scenarios

### A.1 Check pairs and isolation

Each row defines the legal control, isolated disturbance and recovery conditions for the pair in the plan. Observe at least one real antecedent. Drive valid unrelated fields, keep error low except where selected, keep waits below the budget unless testing latency, and follow with a clean transfer after recovery. Where a row contains multiple alternatives, run them separately. Keep stimulus independent of the property expression.

| Check and injection | Legal control and isolation | Isolated disturbance |
| --- | --- | --- |
| APB_ERRM_PSEL_X / INJ-001 | Between known idle edges drive select low, then exercise a legal selected transfer. Keep enable low during the fault. | Drive one X or Z bit in psel for idle between transfers. |
| APB_ERRM_PENABLE_X / INJ-002 | Known enable on idle and selected phases. Separate the fault from the previous completion by a clean idle edge. | Drive one X or Z bit in penable for idle with select low. |
| APB_ERRM_PWRITE_X / INJ-003 | Read and write with known direction. Keep mask zero, data known and status low across the fault. | Drive one X or Z bit in pwrite for SETUP with all strobes low. |
| APB_ERRM_PADDR_X / INJ-004 | Use zero, all ones and walking addresses. Restore before ACCESS, preserve all other controls. | Drive one X or Z bit in paddr for SETUP with a clean ACCESS. |
| APB_ERRM_PPROT_X / INJ-005 | Exercise all eight known encodings. Use a read with zero mask for the fault. | Drive one X or Z bit in pprot for SETUP before a read. |
| APB_ERRM_PSTRB_X / INJ-006 | Exercise each write lane with known data. Keep direction high. Do not inject on a read. | Drive one X or Z bit in pstrb for a write SETUP. |
| APB_ERRS_PREADY_X / INJ-007 | Always-ready and one-wait completions. Keep error low, then use reset to terminate the unknown-ready case. | Drive X or Z on ready for a selected ACCESS. Use low error and stable request fields. Request reset from the reset owner before the next sample. |
| APB_ERRS_PSLVERR_X / INJ-008 | Exercise clean and failed writes. Inject only on the completing sample. Keep status low elsewhere. | Drive X or Z on the error pin for one completing write. |
| APB_ERRM_PWDATA_X / INJ-009 | Vary enabled bytes. Hold an inactive X lane stable as a legal control. Use exactly one enabled unknown byte for failure. | Drive X on one enabled lane at completion with a clean SETUP. |
| APB_ERRS_PRDATA_VALID / INJ-010 | Return known data only at successful completion. Also allow arbitrary data on a failed read. Keep error low for the negative. | Drive X on one read bit at a successful completion. |
| APB_ERRM_PSTRB_READ_ZERO / INJ-011 | Zero mask on every selected read edge. Inject each one-hot mask separately on SETUP, then clear. | Pulse lane zero only during read SETUP. Clear before ACCESS. |
| APB_ERRM_PADDR_STABLE / INJ-012 | Hold address through zero and multiple waits. End the perturbation on completion. Use a clean next SETUP. | Toggle one known paddr bit on entry to ACCESS or after one wait in separate runs. |
| APB_ERRM_PWRITE_STABLE / INJ-013 | Hold direction on reads and writes. Change from read to write only with mask zero and a known payload. | Change direction from read to write at the first ACCESS in one run and after one wait in another. Keep zero strobes and known data. |
| APB_ERRM_PPROT_STABLE / INJ-014 | Hold every protection code across a wait. Toggle one bit only at the targeted transition. | Toggle one known pprot bit on entry to ACCESS or after one wait in separate runs. |
| APB_ERRM_PSTRB_STABLE / INJ-015 | Try sparse and full masks. Hold known data stable and write direction high for every target. | Toggle a strobe on entry to write ACCESS or after one wait in separate runs. Keep all data bits known and stable. |
| APB_ERRM_PWDATA_STABLE / INJ-016 | Hold the entire bus stable, including unused bytes. Use a known bit change with a fixed mask. | Toggle an enabled data bit on entry to ACCESS or after one wait in separate runs. Also exercise an inactive lane independently. |
| APB_RECS_PSLVERR_QUIET / INJ-017 | Keep status low during SETUP and stalls. Test a true terminal error separately. The negative is a single REC warning. | Raise pslverr only in a waiting ACCESS, then complete normally. |
| APB_ERRM_PENABLE_ENTRY / INJ-018 | Test normal SETUP after reset and after idle. Use known selected fields on the orphan ACCESS. Return to idle. | From known idle enter a completing ACCESS directly. |
| APB_ERRM_PENABLE_SETUP / INJ-019 | One SETUP then ACCESS. Keep fields stable for the repeated-SETUP alternative. Recover after select drop via idle. | Repeat SETUP once with the same fields before ACCESS. Separately try dropping select. |
| APB_ERRM_PSEL_WAIT / INJ-020 | Wait once then finish. After a broken wait insert known idle before the next request. No orphan ACCESS. | Drop select and enable after one wait. Preserve other fields and provide idle controls. |
| APB_ERRM_PENABLE_EXIT / INJ-021 | Try idle and adjacent SETUP after completion. The extra ACCESS uses the same fields and a ready peer, then idle. | Hold selected ACCESS one extra cycle with a ready peer. Keep fields identical. |
| APB_ERRB_PENDING_AT_EOT / INJ-022 | Check empty and completed streams. Use the isolated transaction checker only for the end-of-test negative. No later clock or monitor objection. | End a checker unit test with one tracked SETUP and no later clock. Use a bounded harness. |
| APB_RECM_PADDR_IDLE_HOLD / INJ-023 | Retain address and direction over several HOLD cycles. Change address for one idle sample only. No change on a selected edge. | In HOLD mode change only a known address bit for one idle sample between transfers. |
| APB_RECS_PREADY_LATENCY / INJ-024 | Complete after 16 waits with no warning. At 17 waits expect a single warning. At 18 or more require no repeated warning. | Delay readiness one cycle beyond the configured budget and then complete. |

**Potential co-firings.** Static review found the following interactions. Confirm them by simulation before claiming isolation.

- A direction change from write to read with nonzero strobes can activate both the direction and read-mask checks. Isolate direction using read to write with all strobes low. Test the mask with direction fixed.
- An enabled unknown byte and a strobe change can cause separate data and strobe reports. The stability guards exclude invalid enabled data. Hold all data known for strobe-only tests and keep the mask fixed for unknown-data tests.
- A dropped select followed immediately by ACCESS can combine a lost phase with orphan entry. Return to a known idle edge and then start SETUP. Keep enable low after completion except for the dedicated exit test.
- A high early error pin and a long wait can combine the quiet recommendation with the latency warning. Pulse early error for one wait only. In the latency case keep the response low and finish immediately after the directed wait count.
- The intentional two-control unknown case must yield both IDs on one idle edge. Use an intervening known idle edge and low error, with no pending request, to exclude previous NEXT obligations. Other single-fault cases require exactly one owner.

### A.2 Capability and topic tests

| Capability | Test | Sequence | Exercise and compare |
| --- | --- | --- | --- |
| CAP-001 | st_cap_001_cap | apb_read_seq | Exercise raw min/max and all low address-bit combinations. Compare one fresh item, address, observed direction, terminal data and time. |
| CAP-002 | st_cap_002_cap | apb_write_seq | Cross all 16 write masks with all protection encodings. Use distinct lane bytes and check mapping. Preserve a zero-mask write without predicting side effects. |
| CAP-003 | st_cap_003_cap | apb_wait_seq | Read and write with 0, 1, 2, 15, 16, 17 and 18+ waits. Vary ready in SETUP, including X. Check exact wait counts, no early completion and the declared warning above budget. |
| CAP-004 | st_cap_004_cap | apb_pair_seq | Exercise adjacent RR, RW, WR and WW. Observe two distinct SETUPs, one low-enable edge between ACCESS phases and two ordered completions. |
| CAP-005 | st_cap_005_cap | apb_response_error_seq | Complete both directions with a legitimate error after zero and multiple waits. Keep raw read data, invalidate its semantic use and require no protocol error. |
| CAP-006 | st_cap_006_cap | apb_no_error_seq | Use a fixed-low response input in a separate scenario. Observe only success across both directions. Do not exclude errors from the rest of the suite. |
| CAP-007 | st_cap_007_cap | apb_prot_seq | Observe default data hint and each explicit code on both directions. Verify bit 1 polarity and preservation of all raw bits without enforcing access policy. |
| CAP-008 | st_cap_008_cap | apb_passive_seq | Drive both endpoints externally. Compare observations edge by edge and confirm no VIP drive path in elaboration or at runtime. |
| CAP-009 | st_cap_009_cap | apb_reset_seq | Ask the reset owner for idle, SETUP, first ACCESS, wait and terminal-edge resets. Confirm no spurious result, one abort per open transfer and clean restart. |
| CAP-010 | st_cap_010_cap | apb_return_data_seq | Vary early read data and provide the expected value only at completion. Compare completed item to independent expected value. |
| CAP-011 | st_cap_011_cap | apb_idle_seq | Cross RR, RW, WR, WW with gaps 0, 1, 2, 3 and 4+. Verify idle payload policy and independent HOLD controls. |
| CAP-012 | st_cap_012_cap | apb_error_seq | Request each M fault by ID on its own trial. Observe the intended pin disturbance only and a legal next transfer. This tests the driver separately from independent checker injection. |
| CAP-013 | st_cap_013_cap | apb_device_error_seq | Repeat for S faults. Verify an ordinary error response never selects an injection and a delayed response fires a recommendation only when configured. |
| CAP-014 | st_cap_014_cap | apb_pending_seq | Feed the transaction checker a closed and an intentionally open stream in separate unit tests. Observe zero or one pending error respectively. |

| Topic test | Expected check IDs | Acceptance |
| --- | --- | --- |
| st_passive | None | External traffic only. Verify the absence of VIP output drives and match sampled items and coverage to the external trace. |
| st_two_instances | APB_ERRM_PSEL_X | Use separate interfaces and distinct configurations. Inject on A only. The expected ID must be absent on B. Check per-instance counters, reset and coverage. |
| st_x_idle | None | Make inactive payload unknown. Confirm the external early sampler detects it and valid-window monitors remain clean. |
| st_reset_mid_transfer | None | Assert reset at every in-flight phase. Verify driver handshakes, zero stale replies and a successful next request. |
| st_double_fault | APB_ERRM_PSEL_X, APB_ERRM_PENABLE_X | Simultaneously make select and enable unknown in a clean idle slot. Require both expected IDs exactly once and no other message. |

### A.3 Additional coverage and structural cases

| Goal | Target | Bins and crosses | Sampling note |
| --- | --- | --- | --- |
| CVR-001 | Direction and response | read/write × success/error × waits 0,1,2–15,16,17,18+ | Exclude error in dedicated fixed-low subtest only |
| CVR-002 | Metadata and lanes | write masks 0–15 × protection 0–7 and reads with every protection code | Byte-unique values, alternating and walking data |
| CVR-003 | Consecutive activity | RR, RW, WR, WW × gaps 0,1,2,3,4+ | Observe both adjacent and idle-separated pairs |
| CVR-004 | Interruptions | Reset in idle, SETUP, first ACCESS, wait and completion boundary × recovery | Abort, malformed and normal bins disjoint |
| CVR-005 | Accounting | Depth 0,1 and isolated overflow, ready in SETUP 0/1/X, observer with zero drives | Separate negative bins |
| CVR-006 | Pin checks | Every antecedent and observed fault ID including X and Z separately | Cover legal outcomes and injected failures separately |
| CVR-007 | Transaction diagnostics | All three event triggers and per-ID mutation results | Record missing expected reports independently |
| CVR-008 | Build and field limits | Width extremes, address and data extrema, each address low-bit pair | Invalid builds recorded outside live pin coverage |

For the instruction-hint default, inspect the API default and first selected request, then override the hint explicitly. The pins cannot disclose private instruction intent. For the fixed width requirement, elaborate supported and deliberately invalid configurations separately. Check APB_AUX_WIDTH at initialization, distinguish unrelated compiler failures and record the result outside the normal pin matrix. Neither item requires a new protocol ID. Passive ownership and reset recovery require evidence of drive enables, queue state and sequencer handshakes beyond pin observation.
