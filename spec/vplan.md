# APB4 Verification IP Specification - verification plan

Generated 2026-12-29T20:57:49Z from `apb_vip_spec.md` (spec version 0.3,
locked revision ARM IHI 0024C (ID042910), APB v2.0). Status: draft until Gate 1 and Gate 2 approvals.

## 1. Summary

- Requirements: 38
- Checks: 24 (SVA 21, CLASS 3)
- Qualification traces: 48 per variant (one positive and one negative per check)
- Capability tests: 11 per variant
- Variants: 1

| Strength | Check type | Count |
|---|---|---:|
| MAY | COV | 10 |
| MUST | CLASS | 1 |
| MUST | COV | 2 |
| MUST | NONE | 1 |
| MUST | SVA | 20 |
| SHOULD | CLASS | 2 |
| SHOULD | NONE | 1 |
| SHOULD | SVA | 1 |

## 2. Checks

| Check ID | Requirement | Strength | Role | Type | Positive trace | Negative trace | Injection |
|---|---|---|---|---|---|---|---|
| APB_ERRM_PSEL_X | VREQ-APB-0001 | MUST | M | SVA | st_apb_errm_psel_x_pos | st_apb_errm_psel_x_neg | INJ-001 |
| APB_ERRM_PENABLE_X | VREQ-APB-0002 | MUST | M | SVA | st_apb_errm_penable_x_pos | st_apb_errm_penable_x_neg | INJ-002 |
| APB_ERRM_PWRITE_X | VREQ-APB-0003 | MUST | M | SVA | st_apb_errm_pwrite_x_pos | st_apb_errm_pwrite_x_neg | INJ-003 |
| APB_ERRM_PADDR_X | VREQ-APB-0004 | MUST | M | SVA | st_apb_errm_paddr_x_pos | st_apb_errm_paddr_x_neg | INJ-004 |
| APB_ERRM_PPROT_X | VREQ-APB-0005 | MUST | M | SVA | st_apb_errm_pprot_x_pos | st_apb_errm_pprot_x_neg | INJ-005 |
| APB_ERRM_PSTRB_X | VREQ-APB-0006 | MUST | M | SVA | st_apb_errm_pstrb_x_pos | st_apb_errm_pstrb_x_neg | INJ-006 |
| APB_ERRS_PREADY_X | VREQ-APB-0007 | MUST | S | SVA | st_apb_errs_pready_x_pos | st_apb_errs_pready_x_neg | INJ-007 |
| APB_ERRS_PSLVERR_X | VREQ-APB-0008 | MUST | S | SVA | st_apb_errs_pslverr_x_pos | st_apb_errs_pslverr_x_neg | INJ-008 |
| APB_ERRM_PWDATA_X | VREQ-APB-0009 | MUST | M | SVA | st_apb_errm_pwdata_x_pos | st_apb_errm_pwdata_x_neg | INJ-009 |
| APB_ERRS_PRDATA_VALID | VREQ-APB-0010 | MUST | S | SVA | st_apb_errs_prdata_valid_pos | st_apb_errs_prdata_valid_neg | INJ-010 |
| APB_ERRM_PSTRB_READ_ZERO | VREQ-APB-0011 | MUST | M | SVA | st_apb_errm_pstrb_read_zero_pos | st_apb_errm_pstrb_read_zero_neg | INJ-011 |
| APB_ERRM_PADDR_STABLE | VREQ-APB-0012 | MUST | M | SVA | st_apb_errm_paddr_stable_pos | st_apb_errm_paddr_stable_neg | INJ-012 |
| APB_ERRM_PWRITE_STABLE | VREQ-APB-0013 | MUST | M | SVA | st_apb_errm_pwrite_stable_pos | st_apb_errm_pwrite_stable_neg | INJ-013 |
| APB_ERRM_PPROT_STABLE | VREQ-APB-0014 | MUST | M | SVA | st_apb_errm_pprot_stable_pos | st_apb_errm_pprot_stable_neg | INJ-014 |
| APB_ERRM_PSTRB_STABLE | VREQ-APB-0015 | MUST | M | SVA | st_apb_errm_pstrb_stable_pos | st_apb_errm_pstrb_stable_neg | INJ-015 |
| APB_ERRM_PWDATA_STABLE | VREQ-APB-0016 | MUST | M | SVA | st_apb_errm_pwdata_stable_pos | st_apb_errm_pwdata_stable_neg | INJ-016 |
| APB_RECS_PSLVERR_QUIET | VREQ-APB-0017 | SHOULD | S | SVA | st_apb_recs_pslverr_quiet_pos | st_apb_recs_pslverr_quiet_neg | INJ-017 |
| APB_ERRM_PENABLE_ENTRY | VREQ-APB-0018 | MUST | M | SVA | st_apb_errm_penable_entry_pos | st_apb_errm_penable_entry_neg | INJ-018 |
| APB_ERRM_PENABLE_SETUP | VREQ-APB-0019 | MUST | M | SVA | st_apb_errm_penable_setup_pos | st_apb_errm_penable_setup_neg | INJ-019 |
| APB_ERRM_PSEL_WAIT | VREQ-APB-0020 | MUST | M | SVA | st_apb_errm_psel_wait_pos | st_apb_errm_psel_wait_neg | INJ-020 |
| APB_ERRM_PENABLE_EXIT | VREQ-APB-0021 | MUST | M | SVA | st_apb_errm_penable_exit_pos | st_apb_errm_penable_exit_neg | INJ-021 |
| APB_ERRB_PENDING_AT_EOT | VREQ-APB-0022 | MUST | B | CLASS | st_apb_errb_pending_at_eot_pos | st_apb_errb_pending_at_eot_neg | INJ-022 |
| APB_RECM_PADDR_IDLE_HOLD | VREQ-APB-0023 | SHOULD | M | CLASS | st_apb_recm_paddr_idle_hold_pos | st_apb_recm_paddr_idle_hold_neg | INJ-023 |
| APB_RECS_PREADY_LATENCY | VREQ-APB-0024 | SHOULD | S | CLASS | st_apb_recs_pready_latency_pos | st_apb_recs_pready_latency_neg | INJ-024 |

## 3. Coverage items

| Coverage ID | Requirement | Kind | Source |
|---|---|---|---|
| COV_APB_0001 | VREQ-APB-0001 | SIG | check antecedent |
| COV_APB_0002 | VREQ-APB-0002 | SIG | check antecedent |
| COV_APB_0003 | VREQ-APB-0003 | SIG | check antecedent |
| COV_APB_0004 | VREQ-APB-0004 | SIG | check antecedent |
| COV_APB_0005 | VREQ-APB-0005 | SIG | check antecedent |
| COV_APB_0006 | VREQ-APB-0006 | SIG | check antecedent |
| COV_APB_0007 | VREQ-APB-0007 | SIG | check antecedent |
| COV_APB_0008 | VREQ-APB-0008 | SIG | check antecedent |
| COV_APB_0009 | VREQ-APB-0009 | SIG | boundary bins |
| COV_APB_0010 | VREQ-APB-0010 | SIG | check antecedent |
| COV_APB_0011 | VREQ-APB-0011 | SIG | boundary bins |
| COV_APB_0012 | VREQ-APB-0012 | SIG | check antecedent |
| COV_APB_0013 | VREQ-APB-0013 | SIG | check antecedent |
| COV_APB_0014 | VREQ-APB-0014 | SIG | check antecedent |
| COV_APB_0015 | VREQ-APB-0015 | SIG | check antecedent |
| COV_APB_0016 | VREQ-APB-0016 | SIG | check antecedent |
| COV_APB_0017 | VREQ-APB-0017 | SIG | check antecedent |
| COV_APB_0018 | VREQ-APB-0018 | SEQ | boundary bins |
| COV_APB_0019 | VREQ-APB-0019 | SEQ | boundary bins |
| COV_APB_0020 | VREQ-APB-0020 | SEQ | check antecedent |
| COV_APB_0021 | VREQ-APB-0021 | SEQ | boundary bins |
| COV_APB_0022 | VREQ-APB-0022 | TXN | boundary bins |
| COV_APB_0023 | VREQ-APB-0023 | TXN | check antecedent |
| COV_APB_0024 | VREQ-APB-0024 | TXN | boundary bins |
| COV_APB_0025 | VREQ-APB-0025 | CAP | boundary bins |
| COV_APB_0026 | VREQ-APB-0026 | CAP | boundary bins |
| COV_APB_0027 | VREQ-APB-0027 | CAP | capability |
| COV_APB_0028 | VREQ-APB-0028 | CAP | capability |
| COV_APB_0029 | VREQ-APB-0029 | CAP | capability |
| COV_APB_0030 | VREQ-APB-0030 | CAP | capability |
| COV_APB_0031 | VREQ-APB-0031 | CAP | boundary bins |
| COV_APB_0033 | VREQ-APB-0033 | CAP | capability |
| COV_APB_0034 | VREQ-APB-0034 | CAP | boundary bins |
| COV_APB_0035 | VREQ-APB-0035 | CAP | capability |
| COV_APB_0037 | VREQ-APB-0037 | CAP | boundary bins |
| COV_APB_0038 | VREQ-APB-0038 | CAP | capability |

### 3.1 Boundary bins

| Bound ID | Quantity | Valid bins | Invalid bins | Source requirement |
|---|---|---|---|---|
| BND-001 | SETUP duration | 1 to 1 cycle | 0, 2 | VREQ-APB-0019 |
| BND-002 | Read byte mask | 0 to 0 unsigned | 1 | VREQ-APB-0011 |
| BND-003 | Write byte mask | 0 to 15 unsigned | none | VREQ-APB-0026 |
| BND-004 | Local outstanding requests | 0 to 1 count | 2 | VREQ-APB-0022 |
| BND-005 | Wait budget at default setting | 0 to 16 cycle | 17 | VREQ-APB-0024 |
| BND-006 | Address encoding | 0 to 4294967295 unsigned | none | VREQ-APB-0025 |
| BND-007 | Data encoding | 0 to 4294967295 unsigned | none | VREQ-APB-0026 |
| BND-008 | Protection encoding | 0 to 7 unsigned | none | VREQ-APB-0031 |
| BND-009 | Address width | 32 to 32 bit | 31, 33 | VREQ-APB-0036 |
| BND-010 | Data width | 32 to 32 bit | 31, 33 | VREQ-APB-0036 |

## 4. Capabilities and sequences

| Cap ID | Role | Capability | Sequence | Test | Requirements |
|---|---|---|---|---|---|
| CAP-001 | M | Read across the address range | apb_read_seq | st_cap_001_cap | VREQ-APB-0025, VREQ-APB-0010, VREQ-APB-0011 |
| CAP-002 | M | Write with selected lanes | apb_write_seq | st_cap_002_cap | VREQ-APB-0026, VREQ-APB-0009, VREQ-APB-0015, VREQ-APB-0016 |
| CAP-003 | S | Ready immediately, after waits or fixed high | apb_wait_seq | st_cap_003_cap | VREQ-APB-0027, VREQ-APB-0033, VREQ-APB-0020, VREQ-APB-0024 |
| CAP-004 | M | Back-to-back pairs in both directions | apb_pair_seq | st_cap_004_cap | VREQ-APB-0028, VREQ-APB-0021 |
| CAP-005 | S | Return a legal read or write error | apb_response_error_seq | st_cap_005_cap | VREQ-APB-0029, VREQ-APB-0017 |
| CAP-006 | S | Return success only with the error pin low | apb_no_error_seq | st_cap_006_cap | VREQ-APB-0030 |
| CAP-007 | M | Apply protection encodings and check default hint | apb_prot_seq | st_cap_007_cap | VREQ-APB-0031, VREQ-APB-0032, VREQ-APB-0014 |
| CAP-008 | B | Observe independently supplied transfers with no output drive | apb_passive_seq | st_cap_008_cap | VREQ-APB-0034, VREQ-APB-0022 |
| CAP-009 | B | Request reset at every phase from the top | apb_reset_seq | st_cap_009_cap | VREQ-APB-0035 |
| CAP-010 | S | Supply selected read data at completion | apb_return_data_seq | st_cap_010_cap | VREQ-APB-0037, VREQ-APB-0010 |
| CAP-011 | M | Insert idle gaps and exercise idle retention | apb_idle_seq | st_cap_011_cap | VREQ-APB-0038, VREQ-APB-0023 |
| CAP-012 | M | Select one requester injection by expected ID | apb_error_seq | st_cap_012_cap | VREQ-APB-0001, VREQ-APB-0002, VREQ-APB-0003, VREQ-APB-0004, VREQ-APB-0005, VREQ-APB-0006, VREQ-APB-0009, VREQ-APB-0011, VREQ-APB-0012, VREQ-APB-0013, VREQ-APB-0014, VREQ-APB-0015, VREQ-APB-0016, VREQ-APB-0018, VREQ-APB-0019, VREQ-APB-0020, VREQ-APB-0021, VREQ-APB-0023 |
| CAP-013 | S | Select one response injection by expected ID | apb_device_error_seq | st_cap_013_cap | VREQ-APB-0007, VREQ-APB-0008, VREQ-APB-0010, VREQ-APB-0017, VREQ-APB-0024 |
| CAP-014 | B | Check isolated end-of-test accounting | apb_pending_seq | st_cap_014_cap | VREQ-APB-0022 |

## 5. Error injections

| Injection | Role | Violated requirement | Expected check |
|---|---|---|---|
| INJ-001 | M | VREQ-APB-0001 | APB_ERRM_PSEL_X |
| INJ-002 | M | VREQ-APB-0002 | APB_ERRM_PENABLE_X |
| INJ-003 | M | VREQ-APB-0003 | APB_ERRM_PWRITE_X |
| INJ-004 | M | VREQ-APB-0004 | APB_ERRM_PADDR_X |
| INJ-005 | M | VREQ-APB-0005 | APB_ERRM_PPROT_X |
| INJ-006 | M | VREQ-APB-0006 | APB_ERRM_PSTRB_X |
| INJ-007 | S | VREQ-APB-0007 | APB_ERRS_PREADY_X |
| INJ-008 | S | VREQ-APB-0008 | APB_ERRS_PSLVERR_X |
| INJ-009 | M | VREQ-APB-0009 | APB_ERRM_PWDATA_X |
| INJ-010 | S | VREQ-APB-0010 | APB_ERRS_PRDATA_VALID |
| INJ-011 | M | VREQ-APB-0011 | APB_ERRM_PSTRB_READ_ZERO |
| INJ-012 | M | VREQ-APB-0012 | APB_ERRM_PADDR_STABLE |
| INJ-013 | M | VREQ-APB-0013 | APB_ERRM_PWRITE_STABLE |
| INJ-014 | M | VREQ-APB-0014 | APB_ERRM_PPROT_STABLE |
| INJ-015 | M | VREQ-APB-0015 | APB_ERRM_PSTRB_STABLE |
| INJ-016 | M | VREQ-APB-0016 | APB_ERRM_PWDATA_STABLE |
| INJ-017 | S | VREQ-APB-0017 | APB_RECS_PSLVERR_QUIET |
| INJ-018 | M | VREQ-APB-0018 | APB_ERRM_PENABLE_ENTRY |
| INJ-019 | M | VREQ-APB-0019 | APB_ERRM_PENABLE_SETUP |
| INJ-020 | M | VREQ-APB-0020 | APB_ERRM_PSEL_WAIT |
| INJ-021 | M | VREQ-APB-0021 | APB_ERRM_PENABLE_EXIT |
| INJ-022 | B | VREQ-APB-0022 | APB_ERRB_PENDING_AT_EOT |
| INJ-023 | M | VREQ-APB-0023 | APB_RECM_PADDR_IDLE_HOLD |
| INJ-024 | S | VREQ-APB-0024 | APB_RECS_PREADY_LATENCY |

## 6. Plan gaps

- None found.

## 7. Open decisions

- DEC-012: No separate public Issue C erratum identified in the Arm search. (Use only REF-001. Reopen the affected gate for a relevant correction.)

## 8. Approval

Awaiting user sign-off (Gate 2). No code is generated before approval.
