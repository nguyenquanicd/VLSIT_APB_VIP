/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test top of the apb VIP: clock, reset, two interfaces (the second for
 *                st_two_instances), and the test selected with +UVM_TESTNAME.
 */

`timescale 1ns/1ps

`include "apb_defines.svh"

module apb_st_tb_top;

  import uvm_pkg::*;
  import apb_vip_pkg::*;
  import apb_st_pkg::*;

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
  apb_if #(.PARA_ADDR_WIDTH(`APB_VIP_ADDR_WIDTH), .PARA_DATA_WIDTH(`APB_VIP_DATA_WIDTH)) u_if_b (.pclk(pclk), .presetn(presetn));

  initial begin
    uvm_config_db #(apb_vif_t)::set(null, "uvm_test_top", "vif", u_if);
    uvm_config_db #(apb_vif_t)::set(null, "uvm_test_top", "vif_b", u_if_b);
    run_test();
  end

endmodule
