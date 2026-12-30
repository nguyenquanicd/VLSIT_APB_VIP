/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Independent counterpart of the apb VIP self-test (VQUA-03). It shares no
 *                checker, monitor, or driver code with the VIP and drives legal and illegal
 *                traffic cycle by cycle.
 */

class apb_counterpart extends uvm_object;

  apb_vif_t vif;
  apb_vif_t vif_b;

  `uvm_object_utils(apb_counterpart)

  function new(string name = "apb_counterpart");
    super.new(name);
  endfunction

  // Waits for n clocks of the monitor clocking block.
  task wait_cycles(int unsigned n);
    repeat (n) begin
      @(vif.mon_cb);
    end
  endtask

  // One stimulus task per self-test. Each stub fails until it is implemented. Write the stimulus
  // from the specification, not from the VIP code (VQUA-03).

  // VIP_TODO(st_apb_errm_psel_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PSEL_X, so its antecedent is true and the property holds.
  task st_apb_errm_psel_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_psel_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_psel_x_neg): Produce exactly one violation for APB_ERRM_PSEL_X with
  // INJ-001: Drive one X or Z bit in psel for idle between transfers.. Nothing else may violate
  // the protocol.
  task st_apb_errm_psel_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_psel_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PENABLE_X, so its antecedent is true and the property holds.
  task st_apb_errm_penable_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_x_neg): Produce exactly one violation for APB_ERRM_PENABLE_X with
  // INJ-002: Drive one X or Z bit in penable for idle with select low.. Nothing else may violate
  // the protocol.
  task st_apb_errm_penable_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwrite_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PWRITE_X, so its antecedent is true and the property holds.
  task st_apb_errm_pwrite_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwrite_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwrite_x_neg): Produce exactly one violation for APB_ERRM_PWRITE_X with
  // INJ-003: Drive one X or Z bit in pwrite for SETUP with all strobes low.. Nothing else may
  // violate the protocol.
  task st_apb_errm_pwrite_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwrite_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_paddr_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PADDR_X, so its antecedent is true and the property holds.
  task st_apb_errm_paddr_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_paddr_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_paddr_x_neg): Produce exactly one violation for APB_ERRM_PADDR_X with
  // INJ-004: Drive one X or Z bit in paddr for SETUP with a clean ACCESS.. Nothing else may
  // violate the protocol.
  task st_apb_errm_paddr_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_paddr_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pprot_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PPROT_X, so its antecedent is true and the property holds.
  task st_apb_errm_pprot_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pprot_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pprot_x_neg): Produce exactly one violation for APB_ERRM_PPROT_X with
  // INJ-005: Drive one X or Z bit in pprot for SETUP before a read.. Nothing else may violate the
  // protocol.
  task st_apb_errm_pprot_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pprot_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pstrb_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PSTRB_X, so its antecedent is true and the property holds.
  task st_apb_errm_pstrb_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pstrb_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pstrb_x_neg): Produce exactly one violation for APB_ERRM_PSTRB_X with
  // INJ-006: Drive one X or Z bit in pstrb for a write SETUP.. Nothing else may violate the
  // protocol.
  task st_apb_errm_pstrb_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pstrb_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errs_pready_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRS_PREADY_X, so its antecedent is true and the property holds.
  task st_apb_errs_pready_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errs_pready_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errs_pready_x_neg): Produce exactly one violation for APB_ERRS_PREADY_X with
  // INJ-007: Drive X or Z on ready for a selected ACCESS. Use low error and stable request fields.
  // Request reset from the reset owner before the next sample.. Nothing else may violate the
  // protocol.
  task st_apb_errs_pready_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errs_pready_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errs_pslverr_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRS_PSLVERR_X, so its antecedent is true and the property holds.
  task st_apb_errs_pslverr_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errs_pslverr_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errs_pslverr_x_neg): Produce exactly one violation for APB_ERRS_PSLVERR_X with
  // INJ-008: Drive X or Z on the error pin for one completing write.. Nothing else may violate the
  // protocol.
  task st_apb_errs_pslverr_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errs_pslverr_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwdata_x_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PWDATA_X, so its antecedent is true and the property holds.
  task st_apb_errm_pwdata_x_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwdata_x_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwdata_x_neg): Produce exactly one violation for APB_ERRM_PWDATA_X with
  // INJ-009: Drive X on one enabled lane at completion with a clean SETUP.. Nothing else may
  // violate the protocol.
  task st_apb_errm_pwdata_x_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwdata_x_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errs_prdata_valid_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRS_PRDATA_VALID, so its antecedent is true and the property holds.
  task st_apb_errs_prdata_valid_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errs_prdata_valid_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errs_prdata_valid_neg): Produce exactly one violation for
  // APB_ERRS_PRDATA_VALID with INJ-010: Drive X on one read bit at a successful completion..
  // Nothing else may violate the protocol.
  task st_apb_errs_prdata_valid_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errs_prdata_valid_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pstrb_read_zero_pos): Drive legal traffic that reaches the valid boundary
  // of APB_ERRM_PSTRB_READ_ZERO, so its antecedent is true and the property holds.
  task st_apb_errm_pstrb_read_zero_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pstrb_read_zero_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pstrb_read_zero_neg): Produce exactly one violation for
  // APB_ERRM_PSTRB_READ_ZERO with INJ-011: Pulse lane zero only during read SETUP. Clear before
  // ACCESS.. Nothing else may violate the protocol.
  task st_apb_errm_pstrb_read_zero_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pstrb_read_zero_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_paddr_stable_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PADDR_STABLE, so its antecedent is true and the property holds.
  task st_apb_errm_paddr_stable_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_paddr_stable_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_paddr_stable_neg): Produce exactly one violation for
  // APB_ERRM_PADDR_STABLE with INJ-012: Toggle one known paddr bit on entry to ACCESS or after one
  // wait in separate runs.. Nothing else may violate the protocol.
  task st_apb_errm_paddr_stable_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_paddr_stable_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwrite_stable_pos): Drive legal traffic that reaches the valid boundary
  // of APB_ERRM_PWRITE_STABLE, so its antecedent is true and the property holds.
  task st_apb_errm_pwrite_stable_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwrite_stable_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwrite_stable_neg): Produce exactly one violation for
  // APB_ERRM_PWRITE_STABLE with INJ-013: Change direction from read to write at the first ACCESS
  // in one run and after one wait in another. Keep zero strobes and known data.. Nothing else may
  // violate the protocol.
  task st_apb_errm_pwrite_stable_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwrite_stable_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pprot_stable_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PPROT_STABLE, so its antecedent is true and the property holds.
  task st_apb_errm_pprot_stable_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pprot_stable_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pprot_stable_neg): Produce exactly one violation for
  // APB_ERRM_PPROT_STABLE with INJ-014: Toggle one known pprot bit on entry to ACCESS or after one
  // wait in separate runs.. Nothing else may violate the protocol.
  task st_apb_errm_pprot_stable_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pprot_stable_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pstrb_stable_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PSTRB_STABLE, so its antecedent is true and the property holds.
  task st_apb_errm_pstrb_stable_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pstrb_stable_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pstrb_stable_neg): Produce exactly one violation for
  // APB_ERRM_PSTRB_STABLE with INJ-015: Toggle a strobe on entry to write ACCESS or after one wait
  // in separate runs. Keep all data bits known and stable.. Nothing else may violate the protocol.
  task st_apb_errm_pstrb_stable_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pstrb_stable_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwdata_stable_pos): Drive legal traffic that reaches the valid boundary
  // of APB_ERRM_PWDATA_STABLE, so its antecedent is true and the property holds.
  task st_apb_errm_pwdata_stable_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwdata_stable_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_pwdata_stable_neg): Produce exactly one violation for
  // APB_ERRM_PWDATA_STABLE with INJ-016: Toggle an enabled data bit on entry to ACCESS or after
  // one wait in separate runs. Also exercise an inactive lane independently.. Nothing else may
  // violate the protocol.
  task st_apb_errm_pwdata_stable_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_pwdata_stable_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_recs_pslverr_quiet_pos): Drive legal traffic that reaches the valid boundary
  // of APB_RECS_PSLVERR_QUIET, so its antecedent is true and the property holds.
  task st_apb_recs_pslverr_quiet_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_recs_pslverr_quiet_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_recs_pslverr_quiet_neg): Produce exactly one violation for
  // APB_RECS_PSLVERR_QUIET with INJ-017: Raise pslverr only in a waiting ACCESS, then complete
  // normally.. Nothing else may violate the protocol.
  task st_apb_recs_pslverr_quiet_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_recs_pslverr_quiet_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_entry_pos): Drive legal traffic that reaches the valid boundary
  // of APB_ERRM_PENABLE_ENTRY, so its antecedent is true and the property holds.
  task st_apb_errm_penable_entry_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_entry_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_entry_neg): Produce exactly one violation for
  // APB_ERRM_PENABLE_ENTRY with INJ-018: From known idle enter a completing ACCESS directly..
  // Nothing else may violate the protocol.
  task st_apb_errm_penable_entry_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_entry_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_setup_pos): Drive legal traffic that reaches the valid boundary
  // of APB_ERRM_PENABLE_SETUP, so its antecedent is true and the property holds.
  task st_apb_errm_penable_setup_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_setup_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_setup_neg): Produce exactly one violation for
  // APB_ERRM_PENABLE_SETUP with INJ-019: Repeat SETUP once with the same fields before ACCESS.
  // Separately try dropping select.. Nothing else may violate the protocol.
  task st_apb_errm_penable_setup_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_setup_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_psel_wait_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PSEL_WAIT, so its antecedent is true and the property holds.
  task st_apb_errm_psel_wait_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_psel_wait_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_psel_wait_neg): Produce exactly one violation for APB_ERRM_PSEL_WAIT with
  // INJ-020: Drop select and enable after one wait. Preserve other fields and provide idle
  // controls.. Nothing else may violate the protocol.
  task st_apb_errm_psel_wait_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_psel_wait_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_exit_pos): Drive legal traffic that reaches the valid boundary of
  // APB_ERRM_PENABLE_EXIT, so its antecedent is true and the property holds.
  task st_apb_errm_penable_exit_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_exit_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errm_penable_exit_neg): Produce exactly one violation for
  // APB_ERRM_PENABLE_EXIT with INJ-021: Hold selected ACCESS one extra cycle with a ready peer.
  // Keep fields identical.. Nothing else may violate the protocol.
  task st_apb_errm_penable_exit_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errm_penable_exit_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errb_pending_at_eot_pos): Drive legal traffic that reaches the valid boundary
  // of APB_ERRB_PENDING_AT_EOT, so its antecedent is true and the property holds.
  task st_apb_errb_pending_at_eot_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errb_pending_at_eot_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_errb_pending_at_eot_neg): Produce exactly one violation for
  // APB_ERRB_PENDING_AT_EOT with INJ-022: End a checker unit test with one tracked SETUP and no
  // later clock. Use a bounded harness.. Nothing else may violate the protocol.
  task st_apb_errb_pending_at_eot_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_errb_pending_at_eot_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_recm_paddr_idle_hold_pos): Drive legal traffic that reaches the valid boundary
  // of APB_RECM_PADDR_IDLE_HOLD, so its antecedent is true and the property holds.
  task st_apb_recm_paddr_idle_hold_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_recm_paddr_idle_hold_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_recm_paddr_idle_hold_neg): Produce exactly one violation for
  // APB_RECM_PADDR_IDLE_HOLD with INJ-023: In HOLD mode change only a known address bit for one
  // idle sample between transfers.. Nothing else may violate the protocol.
  task st_apb_recm_paddr_idle_hold_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_recm_paddr_idle_hold_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_recs_pready_latency_pos): Drive legal traffic that reaches the valid boundary
  // of APB_RECS_PREADY_LATENCY, so its antecedent is true and the property holds.
  task st_apb_recs_pready_latency_pos_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_recs_pready_latency_pos stimulus is not implemented")
  endtask

  // VIP_TODO(st_apb_recs_pready_latency_neg): Produce exactly one violation for
  // APB_RECS_PREADY_LATENCY with INJ-024: Delay readiness one cycle beyond the configured budget
  // and then complete.. Nothing else may violate the protocol.
  task st_apb_recs_pready_latency_neg_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_apb_recs_pready_latency_neg stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_001_cap): Show the capability of VREQ-APB-0025;VREQ-APB-0010;VREQ-APB-0011:
  // generate or present it so the VIP monitor reports it with matching fields.
  task st_cap_001_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_001_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_002_cap): Show the capability of VREQ-APB-0026;VREQ-APB-0009;VREQ-
  // APB-0015;VREQ-APB-0016: generate or present it so the VIP monitor reports it with matching
  // fields.
  task st_cap_002_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_002_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_003_cap): Show the capability of VREQ-APB-0027;VREQ-APB-0033;VREQ-
  // APB-0020;VREQ-APB-0024: generate or present it so the VIP monitor reports it with matching
  // fields.
  task st_cap_003_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_003_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_004_cap): Show the capability of VREQ-APB-0028;VREQ-APB-0021: generate or
  // present it so the VIP monitor reports it with matching fields.
  task st_cap_004_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_004_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_005_cap): Show the capability of VREQ-APB-0029;VREQ-APB-0017: generate or
  // present it so the VIP monitor reports it with matching fields.
  task st_cap_005_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_005_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_006_cap): Show the capability of VREQ-APB-0030: generate or present it so the
  // VIP monitor reports it with matching fields.
  task st_cap_006_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_006_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_007_cap): Show the capability of VREQ-APB-0031;VREQ-APB-0032;VREQ-APB-0014:
  // generate or present it so the VIP monitor reports it with matching fields.
  task st_cap_007_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_007_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_008_cap): Show the capability of VREQ-APB-0034;VREQ-APB-0022: generate or
  // present it so the VIP monitor reports it with matching fields.
  task st_cap_008_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_008_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_009_cap): Show the capability of VREQ-APB-0035: generate or present it so the
  // VIP monitor reports it with matching fields.
  task st_cap_009_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_009_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_010_cap): Show the capability of VREQ-APB-0037;VREQ-APB-0010: generate or
  // present it so the VIP monitor reports it with matching fields.
  task st_cap_010_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_010_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_011_cap): Show the capability of VREQ-APB-0038;VREQ-APB-0023: generate or
  // present it so the VIP monitor reports it with matching fields.
  task st_cap_011_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_011_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_012_cap): Show the capability of VREQ-APB-0001;VREQ-APB-0002;VREQ-
  // APB-0003;VREQ-APB-0004;VREQ-APB-0005;VREQ-APB-0006;VREQ-APB-0009;VREQ-APB-0011;VREQ-
  // APB-0012;VREQ-APB-0013;VREQ-APB-0014;VREQ-APB-0015;VREQ-APB-0016;VREQ-APB-0018;VREQ-
  // APB-0019;VREQ-APB-0020;VREQ-APB-0021;VREQ-APB-0023: generate or present it so the VIP monitor
  // reports it with matching fields.
  task st_cap_012_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_012_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_013_cap): Show the capability of VREQ-APB-0007;VREQ-APB-0008;VREQ-
  // APB-0010;VREQ-APB-0017;VREQ-APB-0024: generate or present it so the VIP monitor reports it
  // with matching fields.
  task st_cap_013_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_013_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_cap_014_cap): Show the capability of VREQ-APB-0022: generate or present it so the
  // VIP monitor reports it with matching fields.
  task st_cap_014_cap_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_cap_014_cap stimulus is not implemented")
  endtask

  // VIP_TODO(st_passive): Drive legal traffic from the counterpart while the VIP agent is passive;
  // the VIP must observe every transfer and drive no pin (VAGT-03).
  task st_passive_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_passive stimulus is not implemented")
  endtask

  // VIP_TODO(st_two_instances): Inject one violation on the first interface only; a second agent
  // with a different cfg on the second interface must stay clean (VAGT-04).
  task st_two_instances_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_two_instances stimulus is not implemented")
  endtask

  // VIP_TODO(st_x_idle): With the VIP host active and idle_value X, check from the counterpart
  // that payload is X whenever its qualifier is inactive (VIFC-10).
  task st_x_idle_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_x_idle stimulus is not implemented")
  endtask

  // VIP_TODO(st_reset_mid_transfer): Assert reset in the middle of a transfer; the VIP must
  // abandon it, drive reset values, and recover after release (VDRV-03).
  task st_reset_mid_transfer_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_reset_mid_transfer stimulus is not implemented")
  endtask

  // VIP_TODO(st_double_fault): Inject two independent violations in one run; both check IDs must
  // be reported exactly once each (VQUA-07).
  task st_double_fault_stim();
    `uvm_error("VLSIT_VIP_QUAL", "VIP_TODO st_double_fault stimulus is not implemented")
  endtask

endclass
