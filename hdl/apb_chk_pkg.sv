/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Check indices, group masks, and check names of the apb VIP. UVM-free so lint
 *                and formal tools can use it (VIFC-06).
 */

`timescale 1ns/1ps

package apb_chk_pkg;

  // Number of checks, which is the width of the enable vector.
  localparam int unsigned LPARA_NCHK = 24;

  // Bit i is 1 when check i is a recommendation (REC) check (group switch rec_en).
  localparam bit [LPARA_NCHK-1:0] LPARA_REC_MASK = 24'b110000010000000000000000;

  // Bit i is 1 when check i is an X check (group switch xchk_en, VCHK-13).
  localparam bit [LPARA_NCHK-1:0] LPARA_XCHK_MASK = 24'b000000000000001111111111;

  // Bit i is 1 when check i is a pin-level SVA check (it has fire and antecedent counters).
  localparam bit [LPARA_NCHK-1:0] LPARA_SVA_MASK = 24'b000111111111111111111111;

  localparam int unsigned CHK_IDX_APB_ERRM_PSEL_X = 0;
  localparam int unsigned CHK_IDX_APB_ERRM_PENABLE_X = 1;
  localparam int unsigned CHK_IDX_APB_ERRM_PWRITE_X = 2;
  localparam int unsigned CHK_IDX_APB_ERRM_PADDR_X = 3;
  localparam int unsigned CHK_IDX_APB_ERRM_PPROT_X = 4;
  localparam int unsigned CHK_IDX_APB_ERRM_PSTRB_X = 5;
  localparam int unsigned CHK_IDX_APB_ERRS_PREADY_X = 6;
  localparam int unsigned CHK_IDX_APB_ERRS_PSLVERR_X = 7;
  localparam int unsigned CHK_IDX_APB_ERRM_PWDATA_X = 8;
  localparam int unsigned CHK_IDX_APB_ERRS_PRDATA_VALID = 9;
  localparam int unsigned CHK_IDX_APB_ERRM_PSTRB_READ_ZERO = 10;
  localparam int unsigned CHK_IDX_APB_ERRM_PADDR_STABLE = 11;
  localparam int unsigned CHK_IDX_APB_ERRM_PWRITE_STABLE = 12;
  localparam int unsigned CHK_IDX_APB_ERRM_PPROT_STABLE = 13;
  localparam int unsigned CHK_IDX_APB_ERRM_PSTRB_STABLE = 14;
  localparam int unsigned CHK_IDX_APB_ERRM_PWDATA_STABLE = 15;
  localparam int unsigned CHK_IDX_APB_RECS_PSLVERR_QUIET = 16;
  localparam int unsigned CHK_IDX_APB_ERRM_PENABLE_ENTRY = 17;
  localparam int unsigned CHK_IDX_APB_ERRM_PENABLE_SETUP = 18;
  localparam int unsigned CHK_IDX_APB_ERRM_PSEL_WAIT = 19;
  localparam int unsigned CHK_IDX_APB_ERRM_PENABLE_EXIT = 20;
  localparam int unsigned CHK_IDX_APB_ERRB_PENDING_AT_EOT = 21;
  localparam int unsigned CHK_IDX_APB_RECM_PADDR_IDLE_HOLD = 22;
  localparam int unsigned CHK_IDX_APB_RECS_PREADY_LATENCY = 23;

  // Returns the enable-vector index of a check ID, or -1 for an unknown ID.
  function automatic int apb_chk_index(string id);
    if (id == "APB_ERRM_PSEL_X") return 0;
    if (id == "APB_ERRM_PENABLE_X") return 1;
    if (id == "APB_ERRM_PWRITE_X") return 2;
    if (id == "APB_ERRM_PADDR_X") return 3;
    if (id == "APB_ERRM_PPROT_X") return 4;
    if (id == "APB_ERRM_PSTRB_X") return 5;
    if (id == "APB_ERRS_PREADY_X") return 6;
    if (id == "APB_ERRS_PSLVERR_X") return 7;
    if (id == "APB_ERRM_PWDATA_X") return 8;
    if (id == "APB_ERRS_PRDATA_VALID") return 9;
    if (id == "APB_ERRM_PSTRB_READ_ZERO") return 10;
    if (id == "APB_ERRM_PADDR_STABLE") return 11;
    if (id == "APB_ERRM_PWRITE_STABLE") return 12;
    if (id == "APB_ERRM_PPROT_STABLE") return 13;
    if (id == "APB_ERRM_PSTRB_STABLE") return 14;
    if (id == "APB_ERRM_PWDATA_STABLE") return 15;
    if (id == "APB_RECS_PSLVERR_QUIET") return 16;
    if (id == "APB_ERRM_PENABLE_ENTRY") return 17;
    if (id == "APB_ERRM_PENABLE_SETUP") return 18;
    if (id == "APB_ERRM_PSEL_WAIT") return 19;
    if (id == "APB_ERRM_PENABLE_EXIT") return 20;
    if (id == "APB_ERRB_PENDING_AT_EOT") return 21;
    if (id == "APB_RECM_PADDR_IDLE_HOLD") return 22;
    if (id == "APB_RECS_PREADY_LATENCY") return 23;
    return -1;
  endfunction

  // Returns the check ID of an index, or an empty string.
  function automatic string apb_chk_name(int unsigned idx);
    if (idx == 0) return "APB_ERRM_PSEL_X";
    if (idx == 1) return "APB_ERRM_PENABLE_X";
    if (idx == 2) return "APB_ERRM_PWRITE_X";
    if (idx == 3) return "APB_ERRM_PADDR_X";
    if (idx == 4) return "APB_ERRM_PPROT_X";
    if (idx == 5) return "APB_ERRM_PSTRB_X";
    if (idx == 6) return "APB_ERRS_PREADY_X";
    if (idx == 7) return "APB_ERRS_PSLVERR_X";
    if (idx == 8) return "APB_ERRM_PWDATA_X";
    if (idx == 9) return "APB_ERRS_PRDATA_VALID";
    if (idx == 10) return "APB_ERRM_PSTRB_READ_ZERO";
    if (idx == 11) return "APB_ERRM_PADDR_STABLE";
    if (idx == 12) return "APB_ERRM_PWRITE_STABLE";
    if (idx == 13) return "APB_ERRM_PPROT_STABLE";
    if (idx == 14) return "APB_ERRM_PSTRB_STABLE";
    if (idx == 15) return "APB_ERRM_PWDATA_STABLE";
    if (idx == 16) return "APB_RECS_PSLVERR_QUIET";
    if (idx == 17) return "APB_ERRM_PENABLE_ENTRY";
    if (idx == 18) return "APB_ERRM_PENABLE_SETUP";
    if (idx == 19) return "APB_ERRM_PSEL_WAIT";
    if (idx == 20) return "APB_ERRM_PENABLE_EXIT";
    if (idx == 21) return "APB_ERRB_PENDING_AT_EOT";
    if (idx == 22) return "APB_RECM_PADDR_IDLE_HOLD";
    if (idx == 23) return "APB_RECS_PREADY_LATENCY";
    return "";
  endfunction

endpackage
