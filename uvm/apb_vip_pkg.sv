/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Package of the apb VIP: the only package a user imports (VAPI-01). Compile
 *                after uvm_pkg, vlsit_vip_base_pkg, and the hdl/ files. VIP version 0.1.0.
 */

`timescale 1ns/1ps

`include "uvm_macros.svh"
`include "apb_defines.svh"

package apb_vip_pkg;

  import uvm_pkg::*;
  import vlsit_vip_base_pkg::*;
  import apb_chk_pkg::*;

  // spec_rev and semantic version of this VIP (VAPI-04).
  localparam string APB_VIP_SPEC_REV_STR = `APB_VIP_SPEC_REV;
  localparam string APB_VIP_VERSION = "0.1.0";

  // Virtual interface type bound to the width macros (VIFC-08).
  typedef virtual apb_if #(.PARA_ADDR_WIDTH(`APB_VIP_ADDR_WIDTH), .PARA_DATA_WIDTH(`APB_VIP_DATA_WIDTH)) apb_vif_t;

  `include "apb_cfg.svh"
  `include "apb_item.svh"

  // The sequencer needs no protocol code: a typedef of the base sequencer (VFIL-01).
  typedef vlsit_vip_sequencer_base #(apb_item, apb_cfg) apb_sequencer;

  `include "apb_monitor.svh"
  `include "apb_txn_checker.svh"
  `include "apb_coverage.svh"
  `include "apb_driver_host.svh"
  `include "apb_driver_device.svh"
  `include "apb_agent.svh"
  `include "apb_seq_list.svh"

  `include "apb_access_list_seq.svh"
  `include "apb_responder.svh"
endpackage
