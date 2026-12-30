/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_apb_errs_pready_x_neg: Produce exactly one violation for
 *                APB_ERRS_PREADY_X with INJ-007: Drive X or Z on ready for a selected ACCESS.
 *                Use low error and stable request fields. Request reset from the reset owner
 *                before the next sample.. Nothing else may violate the protocol.
 */

class st_apb_errs_pready_x_neg extends apb_st_test_base;

  `uvm_component_utils(st_apb_errs_pready_x_neg)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_apb_errs_pready_x_neg");
    m_catcher.expect_error("APB_ERRS_PREADY_X", 1, 1);
    m_catcher.start_window();
    counterpart.st_apb_errs_pready_x_neg_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_apb_errs_pready_x_neg");
  endtask

endclass
