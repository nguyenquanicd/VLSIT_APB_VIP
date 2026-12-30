/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_double_fault: Inject two independent violations in one run; both
 *                check IDs must be reported exactly once each (VQUA-07).
 */

class st_double_fault extends apb_st_test_base;

  `uvm_component_utils(st_double_fault)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_double_fault");
    m_catcher.expect_error("APB_ERRM_PSEL_X", 1, 1);
    m_catcher.expect_error("APB_ERRM_PENABLE_X", 1, 1);
    m_catcher.start_window();
    counterpart.st_double_fault_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_double_fault");
  endtask

endclass
