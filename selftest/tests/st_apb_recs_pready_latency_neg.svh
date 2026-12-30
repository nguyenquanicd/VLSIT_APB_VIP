/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_apb_recs_pready_latency_neg: Produce exactly one violation for
 *                APB_RECS_PREADY_LATENCY with INJ-024: Delay readiness one cycle beyond the
 *                configured budget and then complete.. Nothing else may violate the protocol.
 */

class st_apb_recs_pready_latency_neg extends apb_st_test_base;

  `uvm_component_utils(st_apb_recs_pready_latency_neg)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_apb_recs_pready_latency_neg");
    m_catcher.expect_error("APB_RECS_PREADY_LATENCY", 1, 1);
    m_catcher.start_window();
    counterpart.st_apb_recs_pready_latency_neg_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_apb_recs_pready_latency_neg");
  endtask

endclass
