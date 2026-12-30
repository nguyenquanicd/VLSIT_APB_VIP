/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test package of the apb VIP: counterpart, base test, and one class per
 *                self-test.
 */

`timescale 1ns/1ps

`include "uvm_macros.svh"

package apb_st_pkg;

  import uvm_pkg::*;
  import vlsit_vip_base_pkg::*;
  import apb_vip_pkg::*;

  `include "apb_counterpart.svh"
  `include "apb_st_test_base.svh"
  `include "st_apb_errm_psel_x_pos.svh"
  `include "st_apb_errm_psel_x_neg.svh"
  `include "st_apb_errm_penable_x_pos.svh"
  `include "st_apb_errm_penable_x_neg.svh"
  `include "st_apb_errm_pwrite_x_pos.svh"
  `include "st_apb_errm_pwrite_x_neg.svh"
  `include "st_apb_errm_paddr_x_pos.svh"
  `include "st_apb_errm_paddr_x_neg.svh"
  `include "st_apb_errm_pprot_x_pos.svh"
  `include "st_apb_errm_pprot_x_neg.svh"
  `include "st_apb_errm_pstrb_x_pos.svh"
  `include "st_apb_errm_pstrb_x_neg.svh"
  `include "st_apb_errs_pready_x_pos.svh"
  `include "st_apb_errs_pready_x_neg.svh"
  `include "st_apb_errs_pslverr_x_pos.svh"
  `include "st_apb_errs_pslverr_x_neg.svh"
  `include "st_apb_errm_pwdata_x_pos.svh"
  `include "st_apb_errm_pwdata_x_neg.svh"
  `include "st_apb_errs_prdata_valid_pos.svh"
  `include "st_apb_errs_prdata_valid_neg.svh"
  `include "st_apb_errm_pstrb_read_zero_pos.svh"
  `include "st_apb_errm_pstrb_read_zero_neg.svh"
  `include "st_apb_errm_paddr_stable_pos.svh"
  `include "st_apb_errm_paddr_stable_neg.svh"
  `include "st_apb_errm_pwrite_stable_pos.svh"
  `include "st_apb_errm_pwrite_stable_neg.svh"
  `include "st_apb_errm_pprot_stable_pos.svh"
  `include "st_apb_errm_pprot_stable_neg.svh"
  `include "st_apb_errm_pstrb_stable_pos.svh"
  `include "st_apb_errm_pstrb_stable_neg.svh"
  `include "st_apb_errm_pwdata_stable_pos.svh"
  `include "st_apb_errm_pwdata_stable_neg.svh"
  `include "st_apb_recs_pslverr_quiet_pos.svh"
  `include "st_apb_recs_pslverr_quiet_neg.svh"
  `include "st_apb_errm_penable_entry_pos.svh"
  `include "st_apb_errm_penable_entry_neg.svh"
  `include "st_apb_errm_penable_setup_pos.svh"
  `include "st_apb_errm_penable_setup_neg.svh"
  `include "st_apb_errm_psel_wait_pos.svh"
  `include "st_apb_errm_psel_wait_neg.svh"
  `include "st_apb_errm_penable_exit_pos.svh"
  `include "st_apb_errm_penable_exit_neg.svh"
  `include "st_apb_errb_pending_at_eot_pos.svh"
  `include "st_apb_errb_pending_at_eot_neg.svh"
  `include "st_apb_recm_paddr_idle_hold_pos.svh"
  `include "st_apb_recm_paddr_idle_hold_neg.svh"
  `include "st_apb_recs_pready_latency_pos.svh"
  `include "st_apb_recs_pready_latency_neg.svh"
  `include "st_cap_001_cap.svh"
  `include "st_cap_002_cap.svh"
  `include "st_cap_003_cap.svh"
  `include "st_cap_004_cap.svh"
  `include "st_cap_005_cap.svh"
  `include "st_cap_006_cap.svh"
  `include "st_cap_007_cap.svh"
  `include "st_cap_008_cap.svh"
  `include "st_cap_009_cap.svh"
  `include "st_cap_010_cap.svh"
  `include "st_cap_011_cap.svh"
  `include "st_cap_012_cap.svh"
  `include "st_cap_013_cap.svh"
  `include "st_cap_014_cap.svh"
  `include "st_passive.svh"
  `include "st_two_instances.svh"
  `include "st_x_idle.svh"
  `include "st_reset_mid_transfer.svh"
  `include "st_double_fault.svh"

endpackage
