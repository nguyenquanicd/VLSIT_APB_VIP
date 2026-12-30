/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_apb_errm_pwdata_stable_neg: Produce exactly one violation for
 *                APB_ERRM_PWDATA_STABLE with INJ-016: Toggle an enabled data bit on entry to
 *                ACCESS or after one wait in separate runs. Also exercise an inactive lane
 *                independently.. Nothing else may violate the protocol.
 */

class st_apb_errm_pwdata_stable_neg extends apb_st_test_base;

  `uvm_component_utils(st_apb_errm_pwdata_stable_neg)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_apb_errm_pwdata_stable_neg");
    m_catcher.expect_error("APB_ERRM_PWDATA_STABLE", 1, 1);
    m_catcher.start_window();
    counterpart.st_apb_errm_pwdata_stable_neg_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_apb_errm_pwdata_stable_neg");
  endtask

endclass
