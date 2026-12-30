/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_passive: Drive legal traffic from the counterpart while the VIP
 *                agent is passive; the VIP must observe every transfer and drive no pin
 *                (VAGT-03).
 */

class st_passive extends apb_st_test_base;

  `uvm_component_utils(st_passive)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_passive");
    counterpart.st_passive_stim();
    counterpart.wait_cycles(4);
    phase.drop_objection(this, "st_passive");
  endtask

endclass
