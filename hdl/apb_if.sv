/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Interface of the apb VIP: signals, clocking blocks per role, modports, the
 *                embedded checker, its enable vector, and its counters. Reset polarity: active-
 *                low. Define APB_VIP_CHK_OFF to remove the checker without editing the
 *                testbench (VCHK-03).
 */

`timescale 1ns/1ps

interface apb_if
  import apb_chk_pkg::*;
#(
  // Parameter Description: APB_VIP_ADDR_WIDTH
  // Parameter values: legal values are 32; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_ADDR_WIDTH = 32,
  // Parameter Description: APB_VIP_DATA_WIDTH
  // Parameter values: legal values are 32; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_DATA_WIDTH = 32
) (
  input logic pclk,
  input logic presetn
);

  // Protocol signals (VIFC-02).
  logic psel;  // driven by host
  logic penable;  // driven by host
  logic [(PARA_ADDR_WIDTH)-1:0] paddr;  // driven by host
  logic pwrite;  // driven by host
  logic [(PARA_DATA_WIDTH)-1:0] pwdata;  // driven by host
  logic [(PARA_DATA_WIDTH/8)-1:0] pstrb;  // driven by host
  logic [2:0] pprot;  // driven by host
  logic pready;  // driven by device
  logic [(PARA_DATA_WIDTH)-1:0] prdata;  // driven by device
  logic pslverr;  // driven by device

  // Enable bit per check; the agent clears bits for waivers and group switches (VCHK-03).
  logic [LPARA_NCHK-1:0] chk_en = '1;

  // Check summary counters (VCHK-07) and the flag that lets one agent print the summary.
  // Driven only by the checker outputs (or tied to zero without the checker).
  int unsigned chk_fire_cnt [LPARA_NCHK];
  int unsigned chk_ante_cnt [LPARA_NCHK];
  bit          summary_done;
  bit          controls_set;
  // VREQ-APB-0036. No width outside VAR-01 is qualified.
  initial begin
    if (PARA_ADDR_WIDTH != 32 || PARA_DATA_WIDTH != 32 || $bits(pstrb) != 4)
      $fatal(1, "APB_AUX_WIDTH expected A32/D32 and four byte lanes");
`ifdef APB_VIP_CHK_OFF
    $warning("APB_VIP_CFG pin checks disabled by APB_VIP_CHK_OFF");
`endif
  end

  // Clocking blocks per role (VIFC-03, VPRT-62). Output skew 1 time unit; inputs sampled at 1step.
  clocking host_cb @(posedge pclk);
    default input #1step output #1;
    output psel, penable, paddr, pwrite, pwdata, pstrb, pprot;
    input pready, prdata, pslverr;
  endclocking

  clocking device_cb @(posedge pclk);
    default input #1step output #1;
    output pready, prdata, pslverr;
    input psel, penable, paddr, pwrite, pwdata, pstrb, pprot;
  endclocking

  clocking mon_cb @(posedge pclk);
    default input #1step;
    input psel, penable, paddr, pwrite, pwdata, pstrb, pprot, pready, prdata, pslverr;
  endclocking

  // Modports document the direction per role (VIFC-05).
  modport host_mp (clocking host_cb, input pclk, input presetn);
  modport device_mp (clocking device_cb, input pclk, input presetn);
  modport mon_mp (clocking mon_cb, input pclk, input presetn);

  // Embedded protocol checker (VCHK-16).
`ifndef APB_VIP_CHK_OFF
  apb_checker #(
    .PARA_ADDR_WIDTH(PARA_ADDR_WIDTH),
    .PARA_DATA_WIDTH(PARA_DATA_WIDTH),
    .PARA_DUT_ROLE(0)
  ) u_checker (
    .pclk(pclk),
    .presetn(presetn),
    .psel(psel),
    .penable(penable),
    .paddr(paddr),
    .pwrite(pwrite),
    .pwdata(pwdata),
    .pstrb(pstrb),
    .pprot(pprot),
    .pready(pready),
    .prdata(prdata),
    .pslverr(pslverr),
    .i_chk_en(chk_en),
    .o_fire_cnt(chk_fire_cnt),
    .o_ante_cnt(chk_ante_cnt)
  );
`else
  assign chk_fire_cnt = '{default: 0};
  assign chk_ante_cnt = '{default: 0};
`endif

endinterface
