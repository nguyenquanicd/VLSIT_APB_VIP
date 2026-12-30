/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_reset_mid_transfer: Assert reset in the middle of a transfer; the
 *                VIP must abandon it, drive reset values, and recover after release (VDRV-03).
 */

class st_reset_mid_transfer extends apb_st_test_base;

  `uvm_component_utils(st_reset_mid_transfer)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_reset_mid_transfer");
    counterpart.st_reset_mid_transfer_stim();
    counterpart.wait_cycles(4);
    phase.drop_objection(this, "st_reset_mid_transfer");
  endtask

endclass
