---
document_type: asic_vip_specification
document_id: "APB-VIP-SPEC"
title: "APB4 Verification IP Specification"
vip_name: "apb_vip"
proto_tag: "apb"
version: "0.3"
status: "Review"
spec_revision_locked: "ARM IHI 0024C (ID042910), APB v2.0"
language: "SystemVerilog IEEE 1800-2017; UVM IEEE 1800.2-2020"
vip_rules: "VLSIT_VIP_Design_Rule.md"
rtl_rules: "VLSIT_RTL_Design_Rule.md"
---

# APB4 Verification IP Specification

## 1. Purpose, scope, and context

### 1.1 Purpose and scope

**Gate 1 · version 0.3 · for review**  
One agent verifies one APB4 peripheral port. It generates or answers transfers, reconstructs pin activity independently, reports protocol violations and measures observed coverage. Use the [extraction report](extraction_report.md) to review sources and [decisions](#14-assumptions-dependencies-and-decisions) to review project policy.

| Review focus | Contract |
|---|---|
| Interface | [Roles](#3-roles-profiles-and-options) and [edge timing](#44-timing-relationships) |
| Protocol | [Requirements](#5-protocol-requirements), [check expressions](#81-check-expressions) and [coverage](#9-coverage-requirements) |
| Verification | [Three required methods](#11-qualification-plan) and [release conditions](#12-deliverables-and-packaging) |

**Included** — Active requester, reactive completer and passive observation. Read, write, byte enables, protection, delay, error response, interruption, checking, injection and functional coverage.

**Excluded** — Alternate protocol revisions and widths require independent profiles. Cross-bus conversion, address decoding, register prediction and security policy belong to the integration environment. No RAL adapter in PROF-01.

### 1.2 Build-or-reuse decision

| Candidate | Source | Requirement coverage | Decision | Reason |
|---|---|---|---|---|
| Synopsys | [APB VIP](https://www.synopsys.com/verification/verification-ip/amba/amba-apb.html) | Endpoint and monitor features | Build | Commercial benchmark only. No per-check evidence. |
| SmartDV | [APB4](https://smart-dv.com/vip/apb4.html) | Response control and injection | Build | No auditable mutation results reviewed. |
| OVIP | [APB 0.5.0](https://github.com/idanzaguri/ovip-dev/blob/7a18faae19f53c3652f356d89d048cbfce9159ba/verif/ovip_apb/README.md) | UVM roles | Build | Issue E and different checker ownership. |
| KVIPS | [APB](https://github.com/kiranreddi/kvips/blob/fdae04b0f0e55b925ab25acc1ca7e80cae62084b/apb/README.md) | Trace plan and assertions | Build | Cross-profile claims require Issue C review. No implementation imported. |

### 1.3 Target environment

| Item | Specification |
|---|---|
| Simulator(s) for qualification | User-selected simulation target Icarus Verilog 12.0 with vvp on Ubuntu WSL2. [Standalone feature probes](../../../../logs/apb_icarus_probe12.log) document the limits of this build. See DEC-010 before relying on any result. |
| UVM version | IEEE 1800.2-2020. Proposed library Accellera UVM 2020.3.1 per flow default. Installation and compatibility unconfirmed. |
| Lint tool for interface and checker | Lint only — Verilator 5.020 under VPRT-02. slang is required for UVM type checking and was unavailable on the inspected PATH. |
| Formal tool for checkers (optional) | No formal proof profile requested. |
| Operating system and shell | Ubuntu 24.04.5 LTS on WSL2, Bash. Intake on Windows with PowerShell and Python 3.11.18. |
| Project name and human author | VLSIT_OPEN_VIP_CORE · Nguyen Quan (user). Codex assisted with extraction, drafting and technical review. |

## 2. Normative references and precedence

### 2.1 Normative references

| Ref ID | Document and revision | Applicable clauses | Authority / notes |
|---|---|---|---|
| REF-001 | [Arm AMBA APB Protocol Specification v2.0, IHI 0024C, ID042910](https://documentation-service.arm.com/static/64257f64314e245d086bc8b7) | §§1.1–1.2, 2.1, 3.1–3.5 except 3.4.3, 4.1 | Protocol authority. Issue C dated 13 April 2010. |
| REF-002 | [VLSIT VIP Design Rules v2.1](https://github.com/nguyenquanicd/VLSIT_ASIC_VIP_DESIGN_AI_FLOW/blob/d27f1da35e6d1f98e8bb7e8c56198c0ad0cf99b4/spec_template/VLSIT_VIP_Design_Rule.md) at d27f1da35e6d | All applicable rules | VIP requirements and evidence only |
| REF-003 | VLSIT RTL Design Rules v2 | VSCP-03 inheritance table only | Inherited conventions |
| REF-004 | VLSIT_OPEN_VIP_CORE APB review v1, G0-R0-v1 | R0 scope and this document §14 | Project choices subject to G1 |

### 2.2 Precedence and conflict handling

1. The selected protocol revision (REF-001) defines protocol behavior.
2. This specification defines the VIP contract.
3. `VLSIT_VIP_Design_Rule.md` governs VIP code without local exceptions.
4. Resolve a conflict by an explicit decision in Section 14.

### 2.3 Compliance declaration

| Standard | Revision / profile | Role implemented | Options | Deviations |
|---|---|---|---|---|
| AMBA APB4 | IHI 0024C PROF-01 | Requester, completer, passive | PSTRB, PPROT, PSLVERR | No deviations proposed. Qualification pending. |

## 3. Roles, profiles, and options

### 3.1 Roles

| Role ID | Role | Letter | Drives | Mode |
|---|---|---|---|---|
| ROLE-01 | Requester | M | psel, penable, paddr, pwrite, pwdata, pstrb, pprot | ACTIVE |
| ROLE-02 | Completer | S | pready, prdata, pslverr | ACTIVE |
| ROLE-03 | Observer | B | none | PASSIVE |

### 3.2 Profiles

| Profile ID | Profile | Standard revision | Included options | Notes |
|---|---|---|---|---|
| PROF-01 | APB4 single peripheral port | IHI 0024C | OPT-01, OPT-02, OPT-03 | Fixed 32-bit address and data in this build |

### 3.3 Optional features

| Option ID | Optional feature | Signals added | Default | Status |
|---|---|---|---|---|
| OPT-01 | Sparse writes | pstrb | on | In scope |
| OPT-02 | Protection metadata | pprot | on | In scope |
| OPT-03 | Response errors including fixed-low input on unsupported peripherals | pslverr | on | In scope |
| OPT-04 | Multiple select coordination | additional selects | off | Out of scope |
| OPT-05 | RAL adapter profile | none | off | Out of scope |
| OPT-06 | APB3 or APB5 profile | alternative signal sets | off | Out of scope |

### 3.4 Variants for qualification

| Variant ID | Profile | Options | Parameter values | Qualification target |
|---|---|---|---|---|
| VAR-01 | PROF-01 | OPT-01, OPT-02, OPT-03 | PARA_ADDR_WIDTH=32, PARA_DATA_WIDTH=32 | Qualify all three roles, including the tied-low error case in separate tests |

## 4. Interface definition

### 4.1 Clocks and resets

| Domain | Clock signal | Reset signal | Reset polarity | Notes |
|---|---|---|---|---|
| APB | pclk | presetn | Active-low | Rising edge. Testbench owns both pins. Reset assertion cancels pending work immediately. |

### 4.2 Parameters

| Parameter | Description | Default | Legal values | Unit |
|---|---|---|---|---|
| PARA_ADDR_WIDTH | APB_VIP_ADDR_WIDTH | 32 | 32 | bit |
| PARA_DATA_WIDTH | APB_VIP_DATA_WIDTH | 32 | 32 | bit |

### 4.3 Signals

| Signal | Width | Driver | Profile / option | Reset / idle | Description |
|---|---|---|---|---|---|
| pclk | 1 | CLK | PROF-01 | external | Timing reference |
| presetn | 1 | RST | PROF-01 | 0 / 1 | Reset dominates completion |
| psel | 1 | M | PROF-01 | 0 / 0 | Local PSELx |
| penable | 1 | M | PROF-01 | 0 / 0 | ACCESS phase |
| paddr | PARA_ADDR_WIDTH | M | PROF-01 | 0 / X | Preserve all address bits |
| pwrite | 1 | M | PROF-01 | 0 / HOLD | 1 write, 0 read |
| pwdata | PARA_DATA_WIDTH | M | PROF-01 | 0 / HOLD | Write payload |
| pstrb | PARA_DATA_WIDTH/8 | M | OPT-01 | 0 / 0 | Byte enables by lane |
| pprot | 3 | M | OPT-02 | 0 / X | Protection and hint |
| pready | 1 | S | PROF-01 | 0 / 1 | Completes selected ACCESS when high |
| prdata | PARA_DATA_WIDTH | S | PROF-01 | 0 / X | Sample successful read at completion |
| pslverr | 1 | S | OPT-03 | 0 / 0 | Error indication at completion |

### 4.4 Timing relationships

Read the table at rising edges of pclk. Timed access uses host_cb, device_cb and mon_cb with input #1step and output #1 at 1ns/1ps. Hold request fields from SETUP until completion. A reactive response for zero waits must be available for the first ACCESS sample. A test clock period must accommodate the output skew. The example includes one wait.

| Cycle / event | Condition | Observable result |
|---|---|---|
| Reset | presetn low at any time | Clear history and response queue. Complete every pending handshake with ABORTED_BY_RESET once. |
| E0 | First clean idle sample after reset | Local driver waits one idle edge. Checker accepts an external SETUP immediately upon release. |
| E1 | psel high, penable low | Sample SETUP and issue a private request to a reactive agent. Ignore pready. |
| E2 | Selected ACCESS, pready low | First wait. Preserve the request. Repeat for any additional waits. |
| E3 | Selected ACCESS, pready high | Finish exactly once. Without waits this occurs at E2. Ignore response before this edge. |
| E4 | Following a completion | Idle or a new SETUP, including with psel held. An unselected agent ignores shared bus activity. |

## 5. Protocol requirements

### 5.1 Conventions

M and S identify the obligated endpoint. B covers the observed stream. MUST and SHOULD checks use ERR and REC respectively. MAY describes a supported choice. Selected capabilities require demonstration. REF-001 defines APB behavior. REF-002 and DEC rows explicitly identify VIP policies. For SVA and CLASS, auto expands to APB_ followed by severity and role, first signal and rule key, for example APB_ERRM_PSTRB_READ_ZERO. Permanent IDs survive later revisions.

### 5.2 Signal-level requirements

| Req ID | Strength | Role | Kind | Requirement | Spec ref | Profile | Signals | Rule key | Check type | Check ID | Bound refs | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| VREQ-APB-0001 | MUST | M | SIG | The VIP shall check that psel is known outside reset. | REF-002 VCHK-13, DEC-003 | PROF-01 | psel, presetn | X | SVA | auto | - | Four-state project policy. See REF-001 Table 2-1 for pin meaning. |
| VREQ-APB-0002 | MUST | M | SIG | The VIP shall check that penable is known outside reset. | REF-002 VCHK-13, DEC-003 | PROF-01 | penable, presetn | X | SVA | auto | - | Four-state project policy. See REF-001 Table 2-1 for pin meaning. |
| VREQ-APB-0003 | MUST | M | SIG | The VIP shall check that pwrite is known when selected. | REF-002 VCHK-13, DEC-003 | PROF-01 | pwrite, psel | X | SVA | auto | - | Four-state project policy. See REF-001 Table 2-1 for pin meaning. |
| VREQ-APB-0004 | MUST | M | SIG | The VIP shall check that paddr is known when selected. | REF-001 Table 2-1 and DEC-003 | PROF-01 | paddr, psel | X | SVA | auto | - | Profile validity rule for selected addresses based on REF-001 Table 2-1. |
| VREQ-APB-0005 | MUST | M | SIG | The VIP shall check that pprot is known when selected. | REF-002 VCHK-13, DEC-003 | PROF-01 | pprot, psel | X | SVA | auto | - | Four-state project policy. See REF-001 Table 2-1 for pin meaning. |
| VREQ-APB-0006 | MUST | M | SIG | The VIP shall check that pstrb is known during selected writes. | REF-002 VCHK-13, DEC-003 | PROF-01 | pstrb, psel, pwrite | X | SVA | auto | - | Four-state project policy. See REF-001 Table 2-1 for pin meaning. |
| VREQ-APB-0007 | MUST | S | SIG | The VIP shall check that pready is known during selected ACCESS. | REF-002 VCHK-13, DEC-003 | PROF-01 | pready, psel, penable | X | SVA | auto | - | Four-state project policy. See REF-001 Table 2-1 for pin meaning. |
| VREQ-APB-0008 | MUST | S | SIG | The VIP shall check that pslverr is known at completion. | REF-002 VCHK-13, DEC-003 | PROF-01 | pslverr, psel, penable, pready | X | SVA | auto | - | Unknown response status at completion is a project error. It is never decoded as success. |
| VREQ-APB-0009 | MUST | M | SIG | Enabled bytes shall contain known data during a selected write. | REF-001 §3.2, Figure 3-3 and DEC-003 | PROF-01 | pwdata, pstrb, psel, pwrite | X | SVA | auto | BND-003 | Enabled byte validity is a project interpretation. Inactive lanes can hold a stable X. |
| VREQ-APB-0010 | MUST | S | SIG | A successful read shall have valid data at the completion sample. | REF-001 §3.3.1 and §3.4.2 | PROF-01 | prdata, psel, penable, pready, pwrite, pslverr | VALID | SVA | auto | - | Knownness is necessary. Data meaning is checked against independent test vectors. |
| VREQ-APB-0011 | MUST | M | SIG | A selected read shall use a zero byte mask throughout the transfer. | REF-001 §3.2 and Table 2-1 | PROF-01 | pstrb, psel, pwrite | READ_ZERO | SVA | auto | BND-002 | - |
| VREQ-APB-0012 | MUST | M | SIG | The requester shall preserve paddr from SETUP through every ACCESS including completion. | REF-001 §4.1, §§3.1.2 and 3.3.2 | PROF-01 | paddr, psel, penable, pready | STABLE | SVA | auto | - | Separate X and phase owners. |
| VREQ-APB-0013 | MUST | M | SIG | The requester shall preserve pwrite from SETUP through every ACCESS including completion. | REF-001 §4.1, §§3.1.2 and 3.3.2 | PROF-01 | pwrite, psel, penable, pready | STABLE | SVA | auto | - | Separate X and phase owners. |
| VREQ-APB-0014 | MUST | M | SIG | The requester shall preserve pprot from SETUP through every ACCESS including completion. | REF-001 §§3.1–3.3 and DEC-004 | PROF-01 | pprot, psel, penable, pready | STABLE | SVA | auto | - | Separate X and phase owners. |
| VREQ-APB-0015 | MUST | M | SIG | The requester shall preserve pstrb from write SETUP through every ACCESS including completion. | REF-001 §§3.1–3.2 and DEC-004 | PROF-01 | pstrb, psel, penable, pready, pwrite | STABLE | SVA | auto | - | Separate X and phase owners. |
| VREQ-APB-0016 | MUST | M | SIG | The requester shall preserve pwdata from write SETUP through every ACCESS including completion. | REF-001 §4.1 and §3.1.2 | PROF-01 | pwdata, psel, penable, pready, pwrite, pstrb | STABLE | SVA | auto | - | Check all four-state bits including disabled lanes. Enabled-lane validity has a separate owner. |
| VREQ-APB-0017 | SHOULD | S | SIG | The completer should keep its error output low outside a completion. | REF-001 §3.4 | PROF-01 | pslverr, psel, penable, pready | QUIET | SVA | auto | - | Use a dedicated peripheral response wire. When an integration multiplexes responses, observe the peripheral side for this recommendation. |

### 5.3 Sequence and handshake requirements

| Req ID | Strength | Role | Kind | Requirement | Spec ref | Profile | Signals | Rule key | Check type | Check ID | Bound refs | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| VREQ-APB-0018 | MUST | M | SEQ | A newly selected port shall begin with SETUP. | REF-001 §4.1, Figure 4-1 | PROF-01 | penable, psel, presetn | ENTRY | SVA | auto | BND-001 | Require a sampled reset before the first transfer. Review the reset history guard in §8. |
| VREQ-APB-0019 | MUST | M | SEQ | SETUP shall lead to selected ACCESS on the next edge. | REF-001 §4.1 | PROF-01 | penable, psel | SETUP | SVA | auto | BND-001 | Phase errors have one owner. |
| VREQ-APB-0020 | MUST | M | SEQ | The requester shall continue selected ACCESS after each sampled wait. | REF-001 §§3.1.2, 3.3.2 and 4.1 | PROF-01 | psel, penable, pready | WAIT | SVA | auto | - | Phase errors have one owner. |
| VREQ-APB-0021 | MUST | M | SEQ | Completion shall be followed by an edge with enable low. | REF-001 §4.1 and §3.1.1 | PROF-01 | penable, psel, pready | EXIT | SVA | auto | BND-001 | Phase errors have one owner. |

### 5.4 Transaction-level requirements

| Req ID | Strength | Role | Kind | Requirement | Spec ref | Profile | Signals | Rule key | Check type | Check ID | Bound refs | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| VREQ-APB-0022 | MUST | B | TXN | The transfer tracker shall have no unfinished local request at normal end of test. | REF-002 VCHK-22 and VLIF-04 | PROF-01 | psel, penable, pready, presetn | PENDING_AT_EOT | CLASS | APB_ERRB_PENDING_AT_EOT | BND-004 | Count SETUP until completion, framing abort or reset. Exercise check_phase explicitly in the isolated unit test. |
| VREQ-APB-0023 | SHOULD | M | TXN | After completion, the requester should retain the address and direction while idle. | REF-001 §3.1.2 note and DEC-005 | PROF-01 | paddr, pwrite, psel, penable, pready | IDLE_HOLD | CLASS | auto | - | On idle compare known address and direction independently against the last completion until a new SETUP. Clear on reset or loss of bus context. See DEC-005. |
| VREQ-APB-0024 | SHOULD | S | TXN | A selected transfer should finish within the configured performance budget. | REF-002 VCHK-14 and DEC-006 | PROF-01 | pready, penable, psel | LATENCY | CLASS | auto | BND-005 | Warn once per item at wait count max_wait_cycles + 1. No protocol timeout. |

### 5.5 Configuration, option, and capability requirements

| Req ID | Strength | Role | Kind | Requirement | Spec ref | Profile | Signals | Rule key | Check type | Check ID | Bound refs | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| VREQ-APB-0025 | MAY | M | CAP | A requester may issue a read. | REF-001 §3.3 | PROF-01 | pwrite, psel, penable, paddr | READ | COV | - | BND-006 | - |
| VREQ-APB-0026 | MAY | M | CAP | A requester may issue a write with one strobe for each byte lane. | REF-001 §§3.1–3.2 | PROF-01 | pwrite, pwdata, pstrb, paddr | WRITE | COV | - | BND-003, BND-006, BND-007 | Strobe n marks byte bits 8n through 8n+7. Exercise all masks. Zero-mask acceptance is a profile decision under DEC-002. |
| VREQ-APB-0027 | MAY | S | CAP | A completer may insert zero or more waits. | REF-001 §§3.1.2 and 3.3.2 | PROF-01 | pready, psel, penable | DELAY | COV | - | - | Open upper bound. Include always-ready and long wait runs. |
| VREQ-APB-0028 | MAY | M | CAP | A requester may start another SETUP without dropping select. | REF-001 §3.1.1 and Figure 4-1 | PROF-01 | psel, penable, pready | ADJACENT | COV | - | - | - |
| VREQ-APB-0029 | MAY | S | CAP | A completer may signal failure on either transfer direction at completion. | REF-001 §3.4 and Figures 3-6, 3-7 | PROF-01 | pslverr, pwrite, pready, psel, penable, prdata | ERROR | COV | - | - | A read error invalidates the value. Never infer write rollback. |
| VREQ-APB-0030 | MAY | S | CAP | An integration may omit peripheral error generation and tie the corresponding input at the requester low. | REF-001 Table 2-1 and §3.4 | PROF-01 | pslverr | TIED_LOW | COV | - | - | - |
| VREQ-APB-0031 | MAY | M | CAP | A requester may attach protection and instruction metadata to reads and writes. | REF-001 §3.5 and Table 3-1 | PROF-01 | pprot, pwrite | ATTR | COV | - | BND-008 | Bit 0 privilege, bit 1 non-secure, bit 2 instruction hint. Preserve raw encodings. |
| VREQ-APB-0032 | SHOULD | M | CFG | The requester should default to a data hint unless an instruction access is known. | REF-001 §3.5 | PROF-01 | pprot | HINT | NONE | - | - | NONE: Instruction intent is private. Verify the default via API. Preserve raw PPROT even if a system assigns different semantics to bits 0 and 2. |
| VREQ-APB-0033 | MAY | S | CAP | A completer may change ready outside ACCESS. | REF-001 §3.1.2 | PROF-01 | pready, penable | EARLY | COV | - | - | - |
| VREQ-APB-0034 | MUST | B | CAP | The passive agent shall observe selected transfers without driving any pin. | REF-002 VMON-01 and VAGT-03 | PROF-01 | psel, penable, pready, pwrite | PASSIVE | COV | - | BND-004 | COV: Drive ownership requires external observation of output enables and elaborated connections. Compare each observed item independently. |
| VREQ-APB-0035 | MUST | B | CAP | The VIP shall discard pending work on assertion of active-low reset and resume cleanly. | REF-002 VDRV-03 and VMON-03 | PROF-01 | presetn, pclk | RESET | COV | - | - | COV: Internal item and objection state requires an independent reset scenario. Polarity follows REF-001 Table 2-1. |
| VREQ-APB-0036 | MUST | B | CFG | The compiled profile shall use a 32-bit address and a 32-bit data path. | REF-004 DEC-001 with REF-001 §2.1 | PROF-01 | paddr, pwdata, prdata, pstrb | WIDTH | NONE | - | BND-009, BND-010 | NONE: Structural configuration. APB_AUX_WIDTH rejects mismatches at time zero before traffic. |
| VREQ-APB-0037 | MAY | S | CAP | The completer may provide read data any time up to the final sample. | REF-001 §3.3 and Figures 3-4, 3-5 | PROF-01 | prdata, pready, pwrite | RETURN | COV | - | BND-007 | Vary earlier data to catch early consumption. |
| VREQ-APB-0038 | MAY | M | CAP | The requester may insert an idle interval between transfers. | REF-001 §4.1 | PROF-01 | psel, penable | IDLE | COV | - | - | - |

### 5.6 Boundary analysis

| Bound ID | Quantity | Unit | Valid min | Valid max | Invalid below | Invalid above | Derivation | Source req |
|---|---|---|---|---|---|---|---|---|
| BND-001 | SETUP duration | cycle | 1 | 1 | 0 | 2 | §4.1 and Figure 4-1. Follow immediately with ACCESS. | VREQ-APB-0019 |
| BND-002 | Read byte mask | unsigned | 0 | 0 | - | 1 | §3.2. Also try each individual lane. | VREQ-APB-0011 |
| BND-003 | Write byte mask | unsigned | 0 | 15 | - | - | Four bits from §3.2. No wider code exists on these pins. See DEC-002. | VREQ-APB-0026 |
| BND-004 | Local outstanding requests | count | 0 | 1 | - | 2 | §4.1 serial transfer. Two is a tracker overflow test. End of test requires zero. | VREQ-APB-0022 |
| BND-005 | Wait budget at default setting | cycle | 0 | 16 | - | 17 | DEC-006 performance threshold only. Values above remain legal APB. | VREQ-APB-0024 |
| BND-006 | Address encoding | unsigned | 0 | 4294967295 | - | - | 32-bit profile, raw bus range only. No target decode imposed. | VREQ-APB-0025 |
| BND-007 | Data encoding | unsigned | 0 | 4294967295 | - | - | 32-bit profile. Exercise bit patterns on enabled lanes. | VREQ-APB-0026 |
| BND-008 | Protection encoding | unsigned | 0 | 7 | - | - | Table 3-1. Exercise every three-bit value. | VREQ-APB-0031 |
| BND-009 | Address width | bit | 32 | 32 | 31 | 33 | Fixed build, DEC-001. Invalid values refer only to this profile. | VREQ-APB-0036 |
| BND-010 | Data width | bit | 32 | 32 | 31 | 33 | Fixed build, DEC-001. Also reject widths without whole lanes. | VREQ-APB-0036 |

## 6. VIP functional model

### 6.1 Transaction item fields

| Item field | Type | Width | Rand | Description | Roles |
|---|---|---|---|---|---|
| addr | logic | PARA_ADDR_WIDTH | rand | Raw address | M,S,B |
| write | logic | 1 | rand | Write if high | M,S,B |
| wdata | logic | PARA_DATA_WIDTH | rand | Request data | M,S,B |
| strb | logic | PARA_DATA_WIDTH/8 | rand | Zero on reads | M,S,B |
| prot | logic | 3 | rand | Default zero unless selected | M,S,B |
| rdata | logic | PARA_DATA_WIDTH | rand | Response data | M,S,B |
| slverr | logic | 1 | rand | Response error | M,S,B |
| wait_cycles | int unsigned | 32 | rand | Requested response delay | S |
| gap_cycles | int unsigned | 32 | rand | Requester idle cycles | M |
| wait_count | longint unsigned | 64 | none | Observed waits, trap overflow | M,S,B |
| start_time | time | 64 | none | SETUP timestamp | M,S,B |
| end_time | time | 64 | none | Completion or abort timestamp | M,S,B |
| status | enum:apb_status_e | 2 | none | OK, ERROR, ABORTED_BY_RESET or TIMEOUT | M,S,B |
| malformed | bit | 1 | none | Broken framing | M,S,B |
| reason | string | - | none | Observation detail | M,S,B |
| inj | enum:apb_inj_e | 8 | none | Requested fault or NONE | M,S |
| exp_chk_id | string | - | none | Expected ID for negative scenario | M,S |

Copy, compare, print and record per VITM-05. Compare address, direction, metadata, strobes, enabled write data, qualified response and successful read data only. Preserve raw fields for debug, even on failed reads. APB has no on-wire transaction ID. Finish item_done at completion or abort. TIMEOUT describes a test safety failure only. The monitor never copies injection controls from the driver.

### 6.2 Stimulus capabilities

| Cap ID | Role | Capability | Config knobs | Sequence | Requirements |
|---|---|---|---|---|---|
| CAP-001 | M | Read across the address range | gap_max | apb_read_seq | VREQ-APB-0025, VREQ-APB-0010, VREQ-APB-0011 |
| CAP-002 | M | Write with selected lanes | gap_max | apb_write_seq | VREQ-APB-0026, VREQ-APB-0009, VREQ-APB-0015, VREQ-APB-0016 |
| CAP-003 | S | Ready immediately, after waits or fixed high | wait_max | apb_wait_seq | VREQ-APB-0027, VREQ-APB-0033, VREQ-APB-0020, VREQ-APB-0024 |
| CAP-004 | M | Back-to-back pairs in both directions | zero_delays | apb_pair_seq | VREQ-APB-0028, VREQ-APB-0021 |
| CAP-005 | S | Return a legal read or write error | error_pct | apb_response_error_seq | VREQ-APB-0029, VREQ-APB-0017 |
| CAP-006 | S | Return success only with the error pin low | error_pct | apb_no_error_seq | VREQ-APB-0030 |
| CAP-007 | M | Apply protection encodings and check default hint | default_prot | apb_prot_seq | VREQ-APB-0031, VREQ-APB-0032, VREQ-APB-0014 |
| CAP-008 | B | Observe independently supplied transfers with no output drive | is_active | apb_passive_seq | VREQ-APB-0034, VREQ-APB-0022 |
| CAP-009 | B | Request reset at every phase from the top | none | apb_reset_seq | VREQ-APB-0035 |
| CAP-010 | S | Supply selected read data at completion | wait_max | apb_return_data_seq | VREQ-APB-0037, VREQ-APB-0010 |
| CAP-011 | M | Insert idle gaps and exercise idle retention | gap_max | apb_idle_seq | VREQ-APB-0038, VREQ-APB-0023 |
| CAP-012 | M | Select one requester injection by expected ID | none | apb_error_seq | VREQ-APB-0001, VREQ-APB-0002, VREQ-APB-0003, VREQ-APB-0004, VREQ-APB-0005, VREQ-APB-0006, VREQ-APB-0009, VREQ-APB-0011, VREQ-APB-0012, VREQ-APB-0013, VREQ-APB-0014, VREQ-APB-0015, VREQ-APB-0016, VREQ-APB-0018, VREQ-APB-0019, VREQ-APB-0020, VREQ-APB-0021, VREQ-APB-0023 |
| CAP-013 | S | Select one response injection by expected ID | none | apb_device_error_seq | VREQ-APB-0007, VREQ-APB-0008, VREQ-APB-0010, VREQ-APB-0017, VREQ-APB-0024 |
| CAP-014 | B | Check isolated end-of-test accounting | eot_chk_en | apb_pending_seq | VREQ-APB-0022 |

B sequences coordinate a separate external source or unit harness. A passive agent never owns a sequencer. Only the reset owner drives presetn. Sequence parameters are constrained random with separate distribution controls.

### 6.3 Error injection

A sequence selects one inj value. The owning driver produces the disturbance and returns to legal traffic. For qualification the independent self-test counterpart generates its own equivalent traces. The B accounting test injects a stream event into an isolated checker. It has no pin driver. A legal error response never represents an injection by itself.

| Inj ID | Role | Violation to inject | Mechanism | Violated requirement | Expected check |
|---|---|---|---|---|---|
| INJ-001 | M | Drive one X or Z bit in psel for idle between transfers. | inj = PSEL_X | VREQ-APB-0001 | auto |
| INJ-002 | M | Drive one X or Z bit in penable for idle with select low. | inj = PENABLE_X | VREQ-APB-0002 | auto |
| INJ-003 | M | Drive one X or Z bit in pwrite for SETUP with all strobes low. | inj = PWRITE_X | VREQ-APB-0003 | auto |
| INJ-004 | M | Drive one X or Z bit in paddr for SETUP with a clean ACCESS. | inj = PADDR_X | VREQ-APB-0004 | auto |
| INJ-005 | M | Drive one X or Z bit in pprot for SETUP before a read. | inj = PPROT_X | VREQ-APB-0005 | auto |
| INJ-006 | M | Drive one X or Z bit in pstrb for a write SETUP. | inj = PSTRB_X | VREQ-APB-0006 | auto |
| INJ-007 | S | Drive X or Z on ready for a selected ACCESS. Use low error and stable request fields. Request reset from the reset owner before the next sample. | inj = PREADY_X | VREQ-APB-0007 | auto |
| INJ-008 | S | Drive X or Z on the error pin for one completing write. | inj = PSLVERR_X | VREQ-APB-0008 | auto |
| INJ-009 | M | Drive X on one enabled lane at completion with a clean SETUP. | inj = PWDATA_X | VREQ-APB-0009 | auto |
| INJ-010 | S | Drive X on one read bit at a successful completion. | inj = PRDATA_VALID | VREQ-APB-0010 | auto |
| INJ-011 | M | Pulse lane zero only during read SETUP. Clear before ACCESS. | inj = PSTRB_READ_ZERO | VREQ-APB-0011 | auto |
| INJ-012 | M | Toggle one known paddr bit on entry to ACCESS or after one wait in separate runs. | inj = PADDR_STABLE | VREQ-APB-0012 | auto |
| INJ-013 | M | Change direction from read to write at the first ACCESS in one run and after one wait in another. Keep zero strobes and known data. | inj = PWRITE_STABLE | VREQ-APB-0013 | auto |
| INJ-014 | M | Toggle one known pprot bit on entry to ACCESS or after one wait in separate runs. | inj = PPROT_STABLE | VREQ-APB-0014 | auto |
| INJ-015 | M | Toggle a strobe on entry to write ACCESS or after one wait in separate runs. Keep all data bits known and stable. | inj = PSTRB_STABLE | VREQ-APB-0015 | auto |
| INJ-016 | M | Toggle an enabled data bit on entry to ACCESS or after one wait in separate runs. Also exercise an inactive lane independently. | inj = PWDATA_STABLE | VREQ-APB-0016 | auto |
| INJ-017 | S | Raise pslverr only in a waiting ACCESS, then complete normally. | inj = PSLVERR_QUIET | VREQ-APB-0017 | auto |
| INJ-018 | M | From known idle enter a completing ACCESS directly. | inj = PENABLE_ENTRY | VREQ-APB-0018 | auto |
| INJ-019 | M | Repeat SETUP once with the same fields before ACCESS. Separately try dropping select. | inj = PENABLE_SETUP | VREQ-APB-0019 | auto |
| INJ-020 | M | Drop select and enable after one wait. Preserve other fields and provide idle controls. | inj = PSEL_WAIT | VREQ-APB-0020 | auto |
| INJ-021 | M | Hold selected ACCESS one extra cycle with a ready peer. Keep fields identical. | inj = PENABLE_EXIT | VREQ-APB-0021 | auto |
| INJ-022 | B | End a checker unit test with one tracked SETUP and no later clock. Use a bounded harness. | Self-test event PENDING_EOT in isolation | VREQ-APB-0022 | APB_ERRB_PENDING_AT_EOT |
| INJ-023 | M | In HOLD mode change only a known address bit for one idle sample between transfers. | inj = PADDR_IDLE_HOLD | VREQ-APB-0023 | auto |
| INJ-024 | S | Delay readiness one cycle beyond the configured budget and then complete. | inj = PREADY_LATENCY | VREQ-APB-0024 | auto |

### 6.4 Monitor and collector

| Monitor ID | Observed event | Transaction produced | Analysis port | Notes |
|---|---|---|---|---|
| MON-001 | Selected ACCESS completes | apb_item | ap | A fresh object per transfer. Preserve raw four-state fields and sample error exactly once. |
| MON-002 | Reset interrupts an open transfer | apb_item | ap | One ABORTED_BY_RESET. No ordinary completion or stale response. |
| MON-003 | Lost framing or unknown control | apb_item | ap | One malformed observation per broken transfer. Resynchronize on fresh SETUP or reset. |
| MON-004 | SETUP captured | apb_item | req_fifo | Private nonblocking path to reactive driver. Separate from analysis subscribers. |
| MON-005 | Idle, SETUP, wait, completion or reset | apb_sample | sample_ap | Independent sample stream for idle retention, outstanding tracking and latency. No error reports here. |

Use mon_cb samples exclusively. Maintain in_reset and outstanding independently of the driver. Each subscriber clones before retaining or modifying. Never block observation on a response. Keep the monitor objection from SETUP through completion or abort plus drain_time_ns. Reset wins even over a simultaneous handshake. Malformed observations do not enter normal coverage.

## 7. VIP API and usability contract

### 7.1 Configuration knobs

| Knob | Type | Default | Description | Related |
|---|---|---|---|---|
| gap_max | int unsigned | 3 | Uniform idle gap 0 through gap_max. A directed gap may exceed the random limit. | CAP-001 |
| wait_max | int unsigned | 3 | Uniform wait selection from zero through this bound. Directed values may exceed it. | CAP-003 |
| error_pct | int unsigned | 0 | Legal response error probability from 0 to 100. Explicit response overrides distribution. | CAP-005 |
| default_prot | logic [2:0] | 0 | Unspecified metadata. An explicit item takes precedence. | CAP-007 |
| max_wait_cycles | int unsigned | 16 | Performance threshold. Zero disables the recommendation and is logged. | CAP-003 |
| req_depth | int unsigned | 1 | Only one outstanding request supported. | CAP-010 |
| reset_flush | bit | 1 | Required for this profile. Reject disabling it. | CAP-009 |

All VCFG-02 base knobs remain available, including en_monitor_ap, en_cov, en_txn_chk, trace_en, drain_time_ns, expect_traffic and the waiver list. The test owns one validated apb_cfg per agent. Freeze its knobs for the run. Back-pressure follows wait_max or a directed wait_cycles. Keep the response path separate from subscribers. Trap overflow as APB_AUX_OVERFLOW. Validate percentages, widths, role, vif and fixed options before traffic.

### 7.2 Usability contract

| Contract ID | Topic | Specification |
|---|---|---|
| UC-01 | Package and import | Use `import apb_vip_pkg::*;`. |
| UC-02 | Instantiation steps | Create apb_cfg with vif and role. Set it via uvm_config_db#(apb_cfg) at the exact agent path with key cfg and create apb_agent. Start the chosen sequence for an active role. |
| UC-03 | Default behavior | No unsolicited requests. Default traffic sequence uses legal reads and writes with 0–3 idle cycles and reactive waits of 0–3. Errors and injection off. |
| UC-04 | Mode knobs | Explicit VIP_HOST or VIP_DEVICE independent of is_active. Passive has neither driver nor sequencer. zero_delays eliminates optional local delays only. |
| UC-05 | Width and option control | VIFC-08 macros bind interface parameters and apb_vif_t at compile time. Validate configuration at build. Reject unsupported settings with APB_VIP_CFG. |
| UC-06 | Checker control | cfg.waive with ID and reason. rec_en, xchk_en, eot_chk_en and APB_VIP_CHK_OFF per VCHK-03. Announce disabled groups at startup. |
| UC-07 | Message format | Use check ID as report ID and include ID, requirement, clause, expected and actual values, timestamp. UVM_LOW for summaries and UVM_HIGH for optional traces. |
| UC-08 | Quickstart | apb_quickstart_test connects both agents and checks a write and read without errors. Demonstration only. |
| UC-09 | Reset behavior | Drive reset values immediately. Complete each pending handshake once with ABORTED_BY_RESET. Flush queues, clear history and resume after release. |
| UC-10 | X policy | idle_value selects X by default, ZERO, RANDOM or HOLD for inactive payload. Maintain defined control and reset values. |
| UC-11 | Error injection selection | Only a non-NONE item.inj selects a driver fault. apb_error_seq maps an expected ID to the appropriate role. No callbacks. |
| UC-12 | Documentation set | README per VDOC-01 including quickstart, clock and reset, configuration, TLM, check controls, examples, extension hooks and limitations. |
| UC-13 | Versioning | Semantic VIP version with spec_rev ARM IHI 0024C ID042910 in package and CHANGELOG. Record APB-VIP-SPEC revision separately. |

## 8. Checker requirements

| Policy ID | Topic | Specification |
|---|---|---|
| CP-01 | Severity mapping | ERR uses uvm_error and REC uses uvm_warning. Only an approved, recorded REC policy can lower a recommendation. |
| CP-02 | Role handling | Simulation asserts every enabled check once per port. In formal mode assert the driven role and assume the peer. Review any assumptions at Gate 2. |
| CP-03 | Waiver mechanism | Per-ID cfg.waive with a recorded reason and summary. No release waiver of mandatory rules. Check mutation is a separate negative run. |
| CP-04 | Formal compatibility | Guard UVM calls with VLSIT_VIP_UVM. VLSIT_VIP_FORMAL removes reporting. Keep HDL independent of uvm_pkg. |
| CP-05 | Performance knobs | max_wait_cycles defaults to 16. Warn once when exceeded. Zero disables this recommendation with a startup warning. |
| CP-06 | Unimplemented stub behavior | Warn with ID at time zero and end of run. No mandatory stub at VIP-1. |
| CP-07 | Vacuity control | Pair every assertion with antecedent coverage. Report antecedent and violation counts, waivers and NOT_EXERCISED by ID. |

Pin properties own signal and phase violations. The separate apb_txn_checker consumes observed samples and items for 0022–0024. Track one pending request. Clear on completion, malformed termination or reset. Charge one latency warning on the first excessive wait. Report unfinished work in check_phase. Do not repeat a pin error in the transaction checker. A test with expected traffic but no completed observations fails. Bound overall progress with APB_VIP_TIMEOUT.

### 8.1 Check expressions

SAME evaluates the result on the sampled edge. NEXT evaluates on the following edge. OR denotes logical disjunction. Disable on reset assertion. For 0018 require a sampled reset before stimulus and retain the previous reset level for the first release sample. The testbench holds each reset through at least one rising edge. Assertion cancels outstanding obligations immediately. After release, a selected ACCESS preceded by sampled reset fails 0018. All other history is within a live NEXT obligation. For a knownness failure, suppress dependent comparisons of unknown fields. Check 0016 compares the entire four-state write bus whenever enabled bytes are valid.

| Req ID | Operator | Antecedent | Consequent | Message |
|---|---|---|---|---|
| VREQ-APB-0001 | SAME | presetn | !$isunknown(psel) | Unknown psel |
| VREQ-APB-0002 | SAME | presetn | !$isunknown(penable) | Unknown penable |
| VREQ-APB-0003 | SAME | psel | !$isunknown(pwrite) | Unknown pwrite |
| VREQ-APB-0004 | SAME | psel | !$isunknown(paddr) | Unknown paddr |
| VREQ-APB-0005 | SAME | psel | !$isunknown(pprot) | Unknown pprot |
| VREQ-APB-0006 | SAME | psel && pwrite | !$isunknown(pstrb) | Unknown pstrb |
| VREQ-APB-0007 | SAME | psel && penable | !$isunknown(pready) | Unknown pready |
| VREQ-APB-0008 | SAME | psel && penable && pready | !$isunknown(pslverr) | Unknown pslverr |
| VREQ-APB-0009 | SAME | psel && pwrite && !$isunknown(pstrb) | (!pstrb[0] OR !$isunknown(pwdata[7:0])) && (!pstrb[1] OR !$isunknown(pwdata[15:8])) && (!pstrb[2] OR !$isunknown(pwdata[23:16])) && (!pstrb[3] OR !$isunknown(pwdata[31:24])) | Unknown enabled byte |
| VREQ-APB-0010 | SAME | psel && penable && pready && !pwrite && !pslverr | !$isunknown(prdata) | Missing successful read data |
| VREQ-APB-0011 | SAME | psel && !pwrite | pstrb == 0 | Read strobe asserted or unknown |
| VREQ-APB-0012 | NEXT | psel && (!penable OR !pready) && !$isunknown(paddr) | $isunknown(psel) OR $isunknown(penable) OR !psel OR !penable OR $isunknown(paddr) OR $stable(paddr) | Changed paddr |
| VREQ-APB-0013 | NEXT | psel && (!penable OR !pready) && !$isunknown(pwrite) | $isunknown(psel) OR $isunknown(penable) OR !psel OR !penable OR $isunknown(pwrite) OR $stable(pwrite) | Changed pwrite |
| VREQ-APB-0014 | NEXT | psel && (!penable OR !pready) && !$isunknown(pprot) | $isunknown(psel) OR $isunknown(penable) OR !psel OR !penable OR $isunknown(pprot) OR $stable(pprot) | Changed pprot |
| VREQ-APB-0015 | NEXT | psel && (!penable OR !pready) && pwrite && !$isunknown(pstrb) | $isunknown(psel) OR $isunknown(penable) OR !psel OR !penable OR $isunknown(pwrite) OR !pwrite OR $isunknown(pstrb) OR $stable(pstrb) | Changed pstrb |
| VREQ-APB-0016 | NEXT | psel && (!penable OR !pready) && pwrite && !$isunknown(pstrb) && (!pstrb[0] OR !$isunknown(pwdata[7:0])) && (!pstrb[1] OR !$isunknown(pwdata[15:8])) && (!pstrb[2] OR !$isunknown(pwdata[23:16])) && (!pstrb[3] OR !$isunknown(pwdata[31:24])) | $isunknown(psel) OR $isunknown(penable) OR !psel OR !penable OR $isunknown(pwrite) OR !pwrite OR $isunknown(pstrb) OR !((!pstrb[0] OR !$isunknown(pwdata[7:0])) && (!pstrb[1] OR !$isunknown(pwdata[15:8])) && (!pstrb[2] OR !$isunknown(pwdata[23:16])) && (!pstrb[3] OR !$isunknown(pwdata[31:24]))) OR $stable(pwdata) | Changed pwdata |
| VREQ-APB-0017 | SAME | !psel OR !penable OR !pready | pslverr == 0 | Error pin active outside completion |
| VREQ-APB-0018 | SAME | psel && penable | $past(presetn) && ($isunknown($past(psel)) OR $past(psel)) | ACCESS without SETUP |
| VREQ-APB-0019 | NEXT | psel && !penable | $isunknown(psel) OR (psel && ($isunknown(penable) OR penable)) | Missing ACCESS after SETUP |
| VREQ-APB-0020 | NEXT | psel && penable && !pready | $isunknown(psel) OR (psel && ($isunknown(penable) OR penable)) | Wait terminated early |
| VREQ-APB-0021 | NEXT | psel && penable && pready | $isunknown(penable) OR !penable | ACCESS did not end |

## 9. Coverage requirements

| Cov Req ID | Goal | Requirements | Bins / crosses | Notes |
|---|---|---|---|---|
| CVR-001 | Direction and response | VREQ-APB-0025, VREQ-APB-0026, VREQ-APB-0027, VREQ-APB-0029, VREQ-APB-0030, VREQ-APB-0037 | read/write × success/error × waits 0,1,2–15,16,17,18+ | Exclude error in dedicated fixed-low subtest only |
| CVR-002 | Metadata and lanes | VREQ-APB-0009, VREQ-APB-0011, VREQ-APB-0026, VREQ-APB-0031, VREQ-APB-0032 | write masks 0–15 × protection 0–7 and reads with every protection code | Byte-unique values, alternating and walking data |
| CVR-003 | Consecutive activity | VREQ-APB-0018, VREQ-APB-0019, VREQ-APB-0020, VREQ-APB-0021, VREQ-APB-0028, VREQ-APB-0038 | RR, RW, WR, WW × gaps 0,1,2,3,4+ | Observe both adjacent and idle-separated pairs |
| CVR-004 | Interruptions | VREQ-APB-0022, VREQ-APB-0034, VREQ-APB-0035 | Reset in idle, SETUP, first ACCESS, wait and completion boundary × recovery | Abort, malformed and normal bins disjoint |
| CVR-005 | Accounting | VREQ-APB-0022, VREQ-APB-0024, VREQ-APB-0027, VREQ-APB-0033, VREQ-APB-0034 | Depth 0,1 and isolated overflow, ready in SETUP 0/1/X, observer with zero drives | Separate negative bins |
| CVR-006 | Pin checks | VREQ-APB-0001, VREQ-APB-0002, VREQ-APB-0003, VREQ-APB-0004, VREQ-APB-0005, VREQ-APB-0006, VREQ-APB-0007, VREQ-APB-0008, VREQ-APB-0009, VREQ-APB-0010, VREQ-APB-0011, VREQ-APB-0012, VREQ-APB-0013, VREQ-APB-0014, VREQ-APB-0015, VREQ-APB-0016, VREQ-APB-0017, VREQ-APB-0018, VREQ-APB-0019, VREQ-APB-0020, VREQ-APB-0021 | Every antecedent and observed fault ID including X and Z separately | Cover legal outcomes and injected failures separately |
| CVR-007 | Transaction diagnostics | VREQ-APB-0022, VREQ-APB-0023, VREQ-APB-0024 | All three event triggers and per-ID mutation results | Record missing expected reports independently |
| CVR-008 | Build and field limits | VREQ-APB-0025, VREQ-APB-0026, VREQ-APB-0036, VREQ-APB-0037 | Width extremes, address and data extrema, each address low-bit pair | Invalid builds recorded outside live pin coverage |

## 10. Sequences and compliance tests

| Seq ID | Sequence | Role | Purpose | Requirements |
|---|---|---|---|---|
| SEQ-001 | apb_base_seq | M | Configuration access and common helpers | - |
| SEQ-002 | apb_read_seq | M | Read across the address range | VREQ-APB-0025, VREQ-APB-0010, VREQ-APB-0011 |
| SEQ-003 | apb_write_seq | M | Write with selected lanes | VREQ-APB-0026, VREQ-APB-0009, VREQ-APB-0015, VREQ-APB-0016 |
| SEQ-004 | apb_wait_seq | S | Ready immediately, after waits or fixed high | VREQ-APB-0027, VREQ-APB-0033, VREQ-APB-0020, VREQ-APB-0024 |
| SEQ-005 | apb_pair_seq | M | Back-to-back pairs in both directions | VREQ-APB-0028, VREQ-APB-0021 |
| SEQ-006 | apb_response_error_seq | S | Return a legal read or write error | VREQ-APB-0029, VREQ-APB-0017 |
| SEQ-007 | apb_no_error_seq | S | Return success only with the error pin low | VREQ-APB-0030 |
| SEQ-008 | apb_prot_seq | M | Apply protection encodings and check default hint | VREQ-APB-0031, VREQ-APB-0032, VREQ-APB-0014 |
| SEQ-009 | apb_passive_seq | B | Observe independently supplied transfers with no output drive | VREQ-APB-0034, VREQ-APB-0022 |
| SEQ-010 | apb_reset_seq | B | Request reset at every phase from the top | VREQ-APB-0035 |
| SEQ-011 | apb_return_data_seq | S | Supply selected read data at completion | VREQ-APB-0037, VREQ-APB-0010 |
| SEQ-012 | apb_idle_seq | M | Insert idle gaps and exercise idle retention | VREQ-APB-0038, VREQ-APB-0023 |
| SEQ-013 | apb_error_seq | M | Select a requested fault by ID and dispatch to the owner | VREQ-APB-0001, VREQ-APB-0002, VREQ-APB-0003, VREQ-APB-0004, VREQ-APB-0005, VREQ-APB-0006, VREQ-APB-0009, VREQ-APB-0011, VREQ-APB-0012, VREQ-APB-0013, VREQ-APB-0014, VREQ-APB-0015, VREQ-APB-0016, VREQ-APB-0018, VREQ-APB-0019, VREQ-APB-0020, VREQ-APB-0021, VREQ-APB-0023 |
| SEQ-014 | apb_device_error_seq | S | Select one response injection by expected ID | VREQ-APB-0007, VREQ-APB-0008, VREQ-APB-0010, VREQ-APB-0017, VREQ-APB-0024 |
| SEQ-015 | apb_pending_seq | B | Check isolated end-of-test accounting | VREQ-APB-0022 |

## 11. Qualification plan

| Qual ID | Topic | Specification |
|---|---|---|
| QP-01 | Counterpart model | Self-test only under VQUA-03/14. Use separate stimulus and responses with no VIP code sharing. Same-VIP loopback is limited to quickstart. |
| QP-02 | Independence | Nguyen Quan is the responsible author. Codex assisted in drafting and technical review. A human independent of VIP implementation must review the requirements at Gate 1. Nguyen Quan may sign if independent of implementation. Record that review separately under VQUA-09. |
| QP-03 | Expected-error mechanism | Before each negative trace arm vlsit_vip_expect_catcher with the exact ID, severity, min=max=1 and finite window. Fail on missing, late, duplicate or unrelated reports. |
| QP-04 | Variants and seeds | VAR-01, seeds 1, 17 and 101. Record build identity, variant, command and seed for every run. |
| QP-05 | Simulators | Use Icarus Verilog and vvp on WSL2 for supported tests. From an external build directory use `iverilog -B $IVL -g2012 -gassertions -s $top -o $build/test.vvp -f selftest.f` then `vvp -M $IVL $build/test.vvp +UVM_TESTNAME=$test +seed=$seed`. Require the testbench to apply and log the seed. Fail closed on unsupported features, ignored assertions, missing observations or missing coverage. The full file list is a qualification requirement, not yet executable. |
| QP-06 | Coverage closure | Close all supported bins, trigger all antecedents, kill each check mutation and record any VCOV-06 exclusion with category and reason. No MUST waiver. |
| QP-07 | Lint and formal | Verilator --lint-only -Wall in simulation and VLSIT_VIP_FORMAL modes without UVM, slang with official UVM, sv_portability_lint.py. Formal proofs excluded. |
| QP-08 | Standard verification | Independent review and execution of legal, boundary and violating traces for every in-scope clause and variant. Record expected fields, timing, IDs and severity before running. Derive from Arm alone. No implementation as oracle. |
| QP-09 | Independent RTL | At S5 verify original baselines first, then every role against independently authored pre-existing RTL in a separate environment. Preserve revision, provenance, hierarchy, configurations, logs and verdicts per VDUT-01 through VDUT-08. No AI-built substitute or behavioral replacement. |

| Gate | Criteria |
|---|---|
| VIP-0 | §17, approved R0/R1, revision locked, complete classification, validated specification and documented independent human review. |
| VIP-1 | §17, portability, compile, quickstart, implemented checks and clean trace lint. |
| VIP-2 | §17, all three evidence methods independently satisfied, all mandatory tests, coverage and mutations closed. |
| VIP-3 | §17, three seeds per variant, independent review, first-user trial, trace and release package complete. |

Use separate evidence for each QP-08, QP-01 and QP-09 campaign. For every ERR and REC, demonstrate a clean legal case and an isolated negative case. Rerun with only that check disabled. The expected report must then be missing and the negative test must fail. Also demonstrate reset recovery, passive isolation, independent instances, early sampling of inactive payload, two simultaneous independent faults and capability readback per VQUA-07. Use an independent reference checker when available. Missing logs remain NOT_RUN.

## 12. Deliverables and packaging

| Pkg ID | Item | Specification |
|---|---|---|
| PK-01 | Directory layout | Follows VFIL-01 with no deviation |
| PK-02 | Package and filelist | apb_vip_pkg.sv and sim/apb_vip.f |
| PK-03 | Documentation | README, traceability report, qualification report, release notes |
| PK-04 | Versioning | Semantic version plus spec_rev tag ARM IHI 0024C (ID042910), APB v2.0 |
| PK-05 | License and attribution | Apache-2.0 for VLSIT_OPEN_VIP_CORE and VLSIT base. Preserve attribution. Exclude standards, external RTL and qualification workspaces. |

## 13. Traceability matrix

Reserved for S2 after human approval. No implementation or verification status is implied.

| Req ID | Check ID | Cov ID | Sequence / injection | Test pos | Test neg | Status |
|---|---|---|---|---|---|---|
| (generated) | - | - | - | - | - | not generated |

## 14. Assumptions, dependencies, and decisions

| Decision ID | Type | Statement | Impact | Resolution / status |
|---|---|---|---|---|
| DEC-001 | Decision | Qualify one A32/D32 port with the full APB4 pin set. | Widths and profile | Approve VAR-01 only. Exclude other widths, multi-select arbitration, APB3, APB5, RAL and formal until separately scoped. |
| DEC-002 | Decision | Issue C specifies lane enables without an explicit minimum active count or general alignment rule here. | Masks and address | Preserve every address bit and mask including zero. No automatic protocol error or prediction of target effects. Test zero masks separately. |
| DEC-003 | Decision | Apply VCHK-13 and a four-state validity policy at meaningful samples. | Checks 0001–0011 | Ignore unqualified payloads. Check both select and enable outside reset. Known read data required only on success. |
| DEC-004 | Decision | Treat write strobes and protection as request controls from SETUP through completion. | Checks 0014–0015 | Use §§3.1–3.3 with Table 2-1. Keep the full write bus stable, including disabled lanes. A stable X in a disabled lane is allowed. |
| DEC-005 | Decision | Hold address and direction is a recommendation. Inactive payload defaults to X per VIFC-10. | Check 0023 | Compare only observable known samples. A HOLD subtest must exercise the recommendation. Clear context when another transfer may own the bus. |
| DEC-006 | Decision | APB has no finite protocol wait limit. The local performance threshold is 16 by default. | Check 0024 and BND-005 | Warn on wait 17 once, still wait for completion. Run timeout is a separate fatal safety mechanism. |
| DEC-007 | Decision | Observe the local select only. Shared enable can toggle while another port is selected. | Checks 0018–0021 | Ignore unselected transfers. After a local completion the next cycle must have enable low. No global one-hot check. |
| DEC-008 | Decision | Reset overrides any coincident completion. Assertion may occur between samples. The testbench holds reset across a rising edge to initialize history. | Monitor and driver lifecycle | Cancel pending work once. Clear history and start a fresh epoch. A new transfer starts with SETUP. |
| DEC-009 | Dependency | Nguyen Quan owns the document. Codex assisted with technical review. | Independent human review under VQUA-09 | Before VIP-0 lock, confirm the reviewer did not implement the VIP and record their review. An AI review alone cannot meet this gate. |
| DEC-010 | Dependency | Icarus Verilog 12.0 and vvp replace Verilator for simulation by user request. Verilator remains lint-only. | VPRT-02, UVM, SVA, X/Z and coverage | Four-state smoke passed. Both concurrent assertion probes, clocking block, covergroup and class constraint examples failed compilation on this build. Full native execution is blocked. Keep the original UVM, checking and coverage contract. Unsupported tests stay NOT_RUN and block the corresponding maturity gate. Resolve tool support before claiming qualification. No silent fallback or waiver. |
| DEC-011 | Decision | Use three deterministic seeds per variant for the proposed regression. | Reproducibility | Seeds 1, 17 and 101 in regression.list. Record every run and preserve original independent baseline settings. |
| DEC-012 | Assumption | No separate public Issue C erratum identified in the Arm search. | Revision control | Use only REF-001. Reopen the affected gate for a relevant correction. |
| DEC-013 | Decision | An optional peripheral error output may be tied low by integration. | OPT-03 | Keep the VIP input present. Test tied-low separately and never infer error-generation support. |
| DEC-014 | Decision | Use timing and typing from VLSIT v2.1 where older scaffold defaults differ. | Implementation contract | Use inj under VITM-03, an external self-test counterpart only under VQUA-14, and dedicated check owners under VARC-02. |
| DEC-015 | Decision | The local VIP does not implement upstream bus conversion or a register model. | §3.4.3 and target state | Exclude cross-bus mapping and side effects. Keep independent RTL isolated under VRES-04. |

## 15. Glossary

| Term | Definition |
|---|---|
| M / requester | Initiates APB requests. Called bridge or master in Issue C. |
| S / completer | Answers selected requests. Called slave in Issue C. |
| B / observer | Passive view of the same port, with no output drive. |
| Wait | Selected ACCESS sampled with ready low. |
| Completion | Rising edge with select, enable and ready high outside reset. |
| ERR / REC | Mandatory check error or recommendation warning. |
| Orphan ACCESS | Selected ACCESS without a valid preceding transfer context. |
| Oracle | Independently derived expected outcome for a verification stimulus. |

## 16. References used to shape this template

This specification follows `VLSIT_ASIC_VIP_Specification_Template.md`. The practice behind it is in `docs/VLSIT_VIP_Build_Process.md`.
