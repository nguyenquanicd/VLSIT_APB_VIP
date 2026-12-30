/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_apb_errm_pwrite_stable_neg: Produce exactly one violation for
 *                APB_ERRM_PWRITE_STABLE with INJ-013: Change direction from read to write at
 *                the first ACCESS in one run and after one wait in another. Keep zero strobes
 *                and known data.. Nothing else may violate the protocol.
 */

class st_apb_errm_pwrite_stable_neg extends apb_st_test_base;

  `uvm_component_utils(st_apb_errm_pwrite_stable_neg)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_apb_errm_pwrite_stable_neg");
    m_catcher.expect_error("APB_ERRM_PWRITE_STABLE", 1, 1);
    m_catcher.start_window();
    counterpart.st_apb_errm_pwrite_stable_neg_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_apb_errm_pwrite_stable_neg");
  endtask

endclass
