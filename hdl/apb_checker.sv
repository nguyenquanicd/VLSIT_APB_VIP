/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Pin-level protocol checker of the apb VIP: one assertion per requirement with
 *                check type SVA, a paired cover of its antecedent, fire and antecedent counters
 *                for the check summary (VCHK-07), and one enable bit per check. UVM-free
 *                (VIFC-06); SVA subset VPRT-30.
 */

`timescale 1ns/1ps

`include "vlsit_vip_chk_macros.svh"

interface apb_checker
  import apb_chk_pkg::*;
#(
  // Parameter Description: APB_VIP_ADDR_WIDTH
  // Parameter values: legal values are 32; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_ADDR_WIDTH = 32,
  // Parameter Description: APB_VIP_DATA_WIDTH
  // Parameter values: legal values are 32; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_DATA_WIDTH = 32,
  // Parameter Description: role of the DUT in a formal run: 0 none (every check is asserted), 1
  //   DUT is the host, 2 DUT is the device.
  // Parameter values: legal values are 0, 1, or 2; default is 0.
  // Parameter unit: none
  parameter logic [31:0] PARA_DUT_ROLE = 0
) (
  input logic pclk,
  input logic presetn,
  input logic psel,
  input logic penable,
  input logic [(PARA_ADDR_WIDTH)-1:0] paddr,
  input logic pwrite,
  input logic [(PARA_DATA_WIDTH)-1:0] pwdata,
  input logic [(PARA_DATA_WIDTH/8)-1:0] pstrb,
  input logic [2:0] pprot,
  input logic pready,
  input logic [(PARA_DATA_WIDTH)-1:0] prdata,
  input logic pslverr,
  input logic [LPARA_NCHK-1:0] i_chk_en,
  output int unsigned o_fire_cnt [LPARA_NCHK],
  output int unsigned o_ante_cnt [LPARA_NCHK]
);

  // Roles whose checks become assumptions in a formal run (VCHK-10).
  localparam bit LPARA_ASSUME_M = (PARA_DUT_ROLE == 2);
  localparam bit LPARA_ASSUME_S = (PARA_DUT_ROLE == 1);
  localparam bit LPARA_ASSUME_B = 1'b0;

  // Clock and reset used by every check.
  wire w_clk = pclk;
  wire w_rst_active = ~presetn;

  // Counters of the check summary (VCHK-07): failures and antecedent matches per check.
  int unsigned r_fire_cnt [LPARA_NCHK] = '{default: 0};
  int unsigned r_ante_cnt [LPARA_NCHK] = '{default: 0};
  assign o_fire_cnt = r_fire_cnt;
  assign o_ante_cnt = r_ante_cnt;

  // VREQ-APB-0001 (MUST, role M): The VIP shall check that psel is known outside reset.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0001: cover of the antecedent (label c_APB_ERRM_PSEL_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PSEL_X, M, "VREQ-APB-0001 REF-002 VCHK-13, DEC-003", "Unknown psel",
    (presetn) |-> (!$isunknown(psel)),
    presetn)

  // VREQ-APB-0002 (MUST, role M): The VIP shall check that penable is known outside reset.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0002: cover of the antecedent (label c_APB_ERRM_PENABLE_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PENABLE_X, M, "VREQ-APB-0002 REF-002 VCHK-13, DEC-003", "Unknown penable",
    (presetn) |-> (!$isunknown(penable)),
    presetn)

  // VREQ-APB-0003 (MUST, role M): The VIP shall check that pwrite is known when selected.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0003: cover of the antecedent (label c_APB_ERRM_PWRITE_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PWRITE_X, M, "VREQ-APB-0003 REF-002 VCHK-13, DEC-003", "Unknown pwrite",
    (psel) |-> (!$isunknown(pwrite)),
    psel)

  // VREQ-APB-0004 (MUST, role M): The VIP shall check that paddr is known when selected.
  // Spec reference: REF-001 Table 2-1 and DEC-003
  // Coverage ID COV_APB_0004: cover of the antecedent (label c_APB_ERRM_PADDR_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PADDR_X, M, "VREQ-APB-0004 REF-001 Table 2-1 and DEC-003", "Unknown paddr",
    (psel) |-> (!$isunknown(paddr)),
    psel)

  // VREQ-APB-0005 (MUST, role M): The VIP shall check that pprot is known when selected.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0005: cover of the antecedent (label c_APB_ERRM_PPROT_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PPROT_X, M, "VREQ-APB-0005 REF-002 VCHK-13, DEC-003", "Unknown pprot",
    (psel) |-> (!$isunknown(pprot)),
    psel)

  // VREQ-APB-0006 (MUST, role M): The VIP shall check that pstrb is known during selected writes.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0006: cover of the antecedent (label c_APB_ERRM_PSTRB_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PSTRB_X, M, "VREQ-APB-0006 REF-002 VCHK-13, DEC-003", "Unknown pstrb",
    (psel && pwrite) |-> (!$isunknown(pstrb)),
    psel && pwrite)

  // VREQ-APB-0007 (MUST, role S): The VIP shall check that pready is known during selected ACCESS.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0007: cover of the antecedent (label c_APB_ERRS_PREADY_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRS_PREADY_X, S, "VREQ-APB-0007 REF-002 VCHK-13, DEC-003", "Unknown pready",
    (psel && penable) |-> (!$isunknown(pready)),
    psel && penable)

  // VREQ-APB-0008 (MUST, role S): The VIP shall check that pslverr is known at completion.
  // Spec reference: REF-002 VCHK-13, DEC-003
  // Coverage ID COV_APB_0008: cover of the antecedent (label c_APB_ERRS_PSLVERR_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRS_PSLVERR_X, S, "VREQ-APB-0008 REF-002 VCHK-13, DEC-003", "Unknown pslverr",
    (psel && penable && pready) |-> (!$isunknown(pslverr)),
    psel && penable && pready)

  // VREQ-APB-0009 (MUST, role M): Enabled bytes shall contain known data during a selected write.
  // Spec reference: REF-001 `3.2, Figure 3-3 and DEC-003
  // Coverage ID COV_APB_0009: cover of the antecedent (label c_APB_ERRM_PWDATA_X).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PWDATA_X, M, "VREQ-APB-0009 REF-001 `3.2, Figure 3-3 and DEC-003", "Unknown enabled byte",
    (psel && pwrite && !$isunknown(pstrb)) |-> ((!pstrb[0] || !$isunknown(pwdata[7:0])) && (!pstrb[1] || !$isunknown(pwdata[15:8])) && (!pstrb[2] || !$isunknown(pwdata[23:16])) && (!pstrb[3] || !$isunknown(pwdata[31:24]))),
    psel && pwrite && !$isunknown(pstrb))

  // VREQ-APB-0010 (MUST, role S): A successful read shall have valid data at the completion
  // sample.
  // Spec reference: REF-001 `3.3.1 and `3.4.2
  // Coverage ID COV_APB_0010: cover of the antecedent (label c_APB_ERRS_PRDATA_VALID).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRS_PRDATA_VALID, S, "VREQ-APB-0010 REF-001 `3.3.1 and `3.4.2", "Missing successful read data",
    (psel && penable && pready && !pwrite && !pslverr) |-> (!$isunknown(prdata)),
    psel && penable && pready && !pwrite && !pslverr)

  // VREQ-APB-0011 (MUST, role M): A selected read shall use a zero byte mask throughout the
  // transfer.
  // Spec reference: REF-001 `3.2 and Table 2-1
  // Coverage ID COV_APB_0011: cover of the antecedent (label c_APB_ERRM_PSTRB_READ_ZERO).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PSTRB_READ_ZERO, M, "VREQ-APB-0011 REF-001 `3.2 and Table 2-1", "Read strobe asserted or unknown",
    (psel && !pwrite) |-> (pstrb == 0),
    psel && !pwrite)

  // VREQ-APB-0012 (MUST, role M): The requester shall preserve paddr from SETUP through every
  // ACCESS including completion.
  // Spec reference: REF-001 `4.1, ``3.1.2 and 3.3.2
  // Coverage ID COV_APB_0012: cover of the antecedent (label c_APB_ERRM_PADDR_STABLE).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PADDR_STABLE, M, "VREQ-APB-0012 REF-001 `4.1, ``3.1.2 and 3.3.2", "Changed paddr",
    (psel && (!penable || !pready) && !$isunknown(paddr)) |=> ($isunknown(psel) || $isunknown(penable) || !psel || !penable || $isunknown(paddr) || $stable(paddr)),
    psel && (!penable || !pready) && !$isunknown(paddr))

  // VREQ-APB-0013 (MUST, role M): The requester shall preserve pwrite from SETUP through every
  // ACCESS including completion.
  // Spec reference: REF-001 `4.1, ``3.1.2 and 3.3.2
  // Coverage ID COV_APB_0013: cover of the antecedent (label c_APB_ERRM_PWRITE_STABLE).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PWRITE_STABLE, M, "VREQ-APB-0013 REF-001 `4.1, ``3.1.2 and 3.3.2", "Changed pwrite",
    (psel && (!penable || !pready) && !$isunknown(pwrite)) |=> ($isunknown(psel) || $isunknown(penable) || !psel || !penable || $isunknown(pwrite) || $stable(pwrite)),
    psel && (!penable || !pready) && !$isunknown(pwrite))

  // VREQ-APB-0014 (MUST, role M): The requester shall preserve pprot from SETUP through every
  // ACCESS including completion.
  // Spec reference: REF-001 ``3.1–3.3 and DEC-004
  // Coverage ID COV_APB_0014: cover of the antecedent (label c_APB_ERRM_PPROT_STABLE).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PPROT_STABLE, M, "VREQ-APB-0014 REF-001 ``3.1–3.3 and DEC-004", "Changed pprot",
    (psel && (!penable || !pready) && !$isunknown(pprot)) |=> ($isunknown(psel) || $isunknown(penable) || !psel || !penable || $isunknown(pprot) || $stable(pprot)),
    psel && (!penable || !pready) && !$isunknown(pprot))

  // VREQ-APB-0015 (MUST, role M): The requester shall preserve pstrb from write SETUP through
  // every ACCESS including completion.
  // Spec reference: REF-001 ``3.1–3.2 and DEC-004
  // Coverage ID COV_APB_0015: cover of the antecedent (label c_APB_ERRM_PSTRB_STABLE).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PSTRB_STABLE, M, "VREQ-APB-0015 REF-001 ``3.1–3.2 and DEC-004", "Changed pstrb",
    (psel && (!penable || !pready) && pwrite && !$isunknown(pstrb)) |=> ($isunknown(psel) || $isunknown(penable) || !psel || !penable || $isunknown(pwrite) || !pwrite || $isunknown(pstrb) || $stable(pstrb)),
    psel && (!penable || !pready) && pwrite && !$isunknown(pstrb))

  // VREQ-APB-0016 (MUST, role M): The requester shall preserve pwdata from write SETUP through
  // every ACCESS including completion.
  // Spec reference: REF-001 `4.1 and `3.1.2
  // Coverage ID COV_APB_0016: cover of the antecedent (label c_APB_ERRM_PWDATA_STABLE).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PWDATA_STABLE, M, "VREQ-APB-0016 REF-001 `4.1 and `3.1.2", "Changed pwdata",
    (psel && (!penable || !pready) && pwrite && !$isunknown(pstrb) && (!pstrb[0] || !$isunknown(pwdata[7:0])) && (!pstrb[1] || !$isunknown(pwdata[15:8])) && (!pstrb[2] || !$isunknown(pwdata[23:16])) && (!pstrb[3] || !$isunknown(pwdata[31:24]))) |=> ($isunknown(psel) || $isunknown(penable) || !psel || !penable || $isunknown(pwrite) || !pwrite || $isunknown(pstrb) || !((!pstrb[0] || !$isunknown(pwdata[7:0])) && (!pstrb[1] || !$isunknown(pwdata[15:8])) && (!pstrb[2] || !$isunknown(pwdata[23:16])) && (!pstrb[3] || !$isunknown(pwdata[31:24]))) || $stable(pwdata)),
    psel && (!penable || !pready) && pwrite && !$isunknown(pstrb) && (!pstrb[0] || !$isunknown(pwdata[7:0])) && (!pstrb[1] || !$isunknown(pwdata[15:8])) && (!pstrb[2] || !$isunknown(pwdata[23:16])) && (!pstrb[3] || !$isunknown(pwdata[31:24])))

  // VREQ-APB-0017 (SHOULD, role S): The completer should keep its error output low outside a
  // completion.
  // Spec reference: REF-001 `3.4
  // Coverage ID COV_APB_0017: cover of the antecedent (label c_APB_RECS_PSLVERR_QUIET).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_REC(APB_RECS_PSLVERR_QUIET, S, "VREQ-APB-0017 REF-001 `3.4", "Error pin active outside completion",
    (!psel || !penable || !pready) |-> (pslverr == 0),
    !psel || !penable || !pready)

  // VREQ-APB-0018 (MUST, role M): A newly selected port shall begin with SETUP.
  // Spec reference: REF-001 `4.1, Figure 4-1
  // Coverage ID COV_APB_0018: cover of the antecedent (label c_APB_ERRM_PENABLE_ENTRY).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PENABLE_ENTRY, M, "VREQ-APB-0018 REF-001 `4.1, Figure 4-1", "ACCESS without SETUP",
    (psel && penable) |-> ($past(presetn, 1) && ($isunknown($past(psel, 1)) || $past(psel, 1))),
    psel && penable)

  // VREQ-APB-0019 (MUST, role M): SETUP shall lead to selected ACCESS on the next edge.
  // Spec reference: REF-001 `4.1
  // Coverage ID COV_APB_0019: cover of the antecedent (label c_APB_ERRM_PENABLE_SETUP).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PENABLE_SETUP, M, "VREQ-APB-0019 REF-001 `4.1", "Missing ACCESS after SETUP",
    (psel && !penable) |=> ($isunknown(psel) || (psel && ($isunknown(penable) || penable))),
    psel && !penable)

  // VREQ-APB-0020 (MUST, role M): The requester shall continue selected ACCESS after each sampled
  // wait.
  // Spec reference: REF-001 ``3.1.2, 3.3.2 and 4.1
  // Coverage ID COV_APB_0020: cover of the antecedent (label c_APB_ERRM_PSEL_WAIT).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PSEL_WAIT, M, "VREQ-APB-0020 REF-001 ``3.1.2, 3.3.2 and 4.1", "Wait terminated early",
    (psel && penable && !pready) |=> ($isunknown(psel) || (psel && ($isunknown(penable) || penable))),
    psel && penable && !pready)

  // VREQ-APB-0021 (MUST, role M): Completion shall be followed by an edge with enable low.
  // Spec reference: REF-001 `4.1 and `3.1.1
  // Coverage ID COV_APB_0021: cover of the antecedent (label c_APB_ERRM_PENABLE_EXIT).
  // Property from the specification Section 8.1.
  `VLSIT_VIP_CHK_ERR(APB_ERRM_PENABLE_EXIT, M, "VREQ-APB-0021 REF-001 `4.1 and `3.1.1", "ACCESS did not end",
    (psel && penable && pready) |=> ($isunknown(penable) || !penable),
    psel && penable && pready)

endinterface
