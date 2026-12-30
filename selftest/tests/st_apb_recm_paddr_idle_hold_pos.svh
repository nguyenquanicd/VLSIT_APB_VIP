/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_apb_recm_paddr_idle_hold_pos: Drive legal traffic that reaches
 *                the valid boundary of APB_RECM_PADDR_IDLE_HOLD, so its antecedent is true and
 *                the property holds.
 */

class st_apb_recm_paddr_idle_hold_pos extends apb_st_test_base;

  `uvm_component_utils(st_apb_recm_paddr_idle_hold_pos)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_apb_recm_paddr_idle_hold_pos");
    counterpart.st_apb_recm_paddr_idle_hold_pos_stim();
    counterpart.wait_cycles(4);
    phase.drop_objection(this, "st_apb_recm_paddr_idle_hold_pos");
  endtask

endclass
