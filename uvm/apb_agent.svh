/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Agent of the apb VIP (VAGT-01 to VAGT-04). It applies the waivers and group
 *                switches of the cfg to the checker enable vector and prints the check summary
 *                at the end of the test.
 */

class apb_agent extends vlsit_vip_agent_base #(apb_cfg, apb_item, apb_driver_host, apb_driver_device,
                                              apb_sequencer, apb_monitor, apb_coverage,
                                              apb_txn_checker);

  `uvm_component_utils(apb_agent)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (txn_chk != null) begin
      monitor.sample_ap.connect(txn_chk.samples);
      if (!cfg.en_monitor_ap) monitor.internal_ap.connect(txn_chk.analysis_export);
    end
    if (cov != null) begin
      monitor.sample_ap.connect(cov.samples);
      if (!cfg.en_monitor_ap) monitor.internal_ap.connect(cov.analysis_export);
      if (txn_chk != null) txn_chk.violation_ap.connect(cov.violations);
    end
  endfunction

  virtual function bit has_txn_checker();
    return 1'b1;
  endfunction

  // Clears enable bits for waived checks, disabled REC checks, and disabled X checks. Bits are
  // only cleared, so several agents on one interface never re-enable each other's waivers.
  virtual function void apply_check_controls();
    string ids[$];
    int    idx;
    logic [apb_chk_pkg::LPARA_NCHK-1:0] mask;
    mask = '1;
    if (!cfg.rec_en) begin
      `uvm_warning("VLSIT_VIP_CHK_GROUP", "all REC checks are disabled (rec_en = 0)")
    end
    if (!cfg.xchk_en) begin
      `uvm_warning("VLSIT_VIP_CHK_GROUP", "all X checks are disabled (xchk_en = 0)")
    end
    for (int unsigned i = 0; i < apb_chk_pkg::LPARA_NCHK; i++) begin
      if (apb_chk_pkg::LPARA_REC_MASK[i] && !cfg.rec_en) begin
        mask[i] = 1'b0;
      end
      if (apb_chk_pkg::LPARA_XCHK_MASK[i] && !cfg.xchk_en) begin
        mask[i] = 1'b0;
      end
    end
    cfg.get_waived(ids);
    foreach (ids[i]) begin
      idx = apb_chk_pkg::apb_chk_index(ids[i]);
      if (idx < 0) begin
        `uvm_error("APB_VIP_CFG", $sformatf("waiver of unknown check ID %s", ids[i]))
      end else begin
        mask[idx] = 1'b0;
      end
    end
    if (cfg.vif.controls_set && cfg.vif.chk_en !== mask)
      `uvm_fatal("APB_VIP_CFG", "Conflicting checker controls on a shared interface")
    if (!cfg.vif.controls_set) begin
      cfg.vif.chk_en = mask;
      cfg.vif.controls_set = 1;
    end
  endfunction

  // One line per pin-level check (VCHK-07): fired count, antecedent count, and state. A check
  // whose antecedent never occurred is NOT_EXERCISED. Printed once per interface.
  virtual function void report_check_summary();
    string id;
    string state;
    if (cfg.vif.summary_done) begin
      return;
    end
    cfg.vif.summary_done = 1'b1;
    for (int unsigned i = 0; i < apb_chk_pkg::LPARA_NCHK; i++) begin
      if (!apb_chk_pkg::LPARA_SVA_MASK[i]) begin
        continue;
      end
      id = apb_chk_pkg::apb_chk_name(i);
      state = !cfg.vif.chk_en[i] ? "WAIVED" : ((cfg.vif.chk_ante_cnt[i] == 0) ? "NOT_EXERCISED" : "ACTIVE");
      `uvm_info("VLSIT_VIP_CHK_SUMMARY", $sformatf("check=%s fired=%0d antecedent=%0d state=%s",
                id, cfg.vif.chk_fire_cnt[i], cfg.vif.chk_ante_cnt[i], state), UVM_NONE)
    end
  endfunction

endclass
