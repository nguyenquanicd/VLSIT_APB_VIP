/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_apb_errm_pstrb_read_zero_neg: Produce exactly one violation for
 *                APB_ERRM_PSTRB_READ_ZERO with INJ-011: Pulse lane zero only during read SETUP.
 *                Clear before ACCESS.. Nothing else may violate the protocol.
 */

class st_apb_errm_pstrb_read_zero_neg extends apb_st_test_base;

  `uvm_component_utils(st_apb_errm_pstrb_read_zero_neg)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_apb_errm_pstrb_read_zero_neg");
    m_catcher.expect_error("APB_ERRM_PSTRB_READ_ZERO", 1, 1);
    m_catcher.start_window();
    counterpart.st_apb_errm_pstrb_read_zero_neg_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_apb_errm_pstrb_read_zero_neg");
  endtask

endclass
