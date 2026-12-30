/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Parameter macros of the apb VIP. They bind the UVM class library to the
 *                interface parameters (VIFC-08). Override one with +define+<MACRO>=<value> at
 *                compile time.
 */

`ifndef APB_DEFINES_SVH
`define APB_DEFINES_SVH

// PARA_ADDR_WIDTH: APB_VIP_ADDR_WIDTH Unit: bit. Legal values: 32.
`ifndef APB_VIP_ADDR_WIDTH
  `define APB_VIP_ADDR_WIDTH 32
`endif

// PARA_DATA_WIDTH: APB_VIP_DATA_WIDTH Unit: bit. Legal values: 32.
`ifndef APB_VIP_DATA_WIDTH
  `define APB_VIP_DATA_WIDTH 32
`endif

// Specification revision implemented by this VIP (spec_rev, VAPI-04).
`define APB_VIP_SPEC_REV "ARM IHI 0024C (ID042910), APB v2.0"

`endif
