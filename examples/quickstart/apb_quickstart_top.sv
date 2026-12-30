/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Top of the quickstart example of the apb VIP: clock, reset, interface, and the
 *                quickstart test.
 */

`timescale 1ns/1ps

`include "apb_defines.svh"

module apb_quickstart_top;

  import uvm_pkg::*;
  import apb_vip_pkg::*;
  import apb_quickstart_pkg::*;

  logic pclk;
  logic presetn;

  // Clock and reset generation is the only place where a delay is allowed (VP-08).
  initial pclk = 1'b0;
  always #5 pclk = ~pclk;

  initial begin
    presetn = 1'b0;
    repeat (5) @(posedge pclk);
    presetn <= 1'b1;
  end

  apb_if #(.PARA_ADDR_WIDTH(`APB_VIP_ADDR_WIDTH), .PARA_DATA_WIDTH(`APB_VIP_DATA_WIDTH)) u_if (.pclk(pclk), .presetn(presetn));

  initial begin
    uvm_config_db #(apb_vif_t)::set(null, "uvm_test_top", "vif", u_if);
    run_test("apb_quickstart_test");
  end

  // Last-resort example timeout. Normal completion depends on observed transfers.
  initial begin
    repeat (10000) @(posedge pclk);
    begin : report_timeout
      uvm_pkg::uvm_report_fatal("APB_VIP_TIMEOUT", "APB example did not finish");
    end
  end
endmodule
