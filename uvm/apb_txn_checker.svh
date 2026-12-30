/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Transaction-level checker of the apb VIP (VCHK-20 to VCHK-23). It owns every
 *                CLASS check, subscribes to the monitor, bounds its queues, and reports pending
 *                work at the end of the test. It never re-checks a pin-level rule.
 */

class apb_txn_checker extends vlsit_vip_txn_checker_base #(apb_item, apb_cfg);

  // Check summary counters per check ID (VCHK-07).
  protected int unsigned m_fire[string];
  protected int unsigned m_ante[string];

  `uvm_component_utils(apb_txn_checker)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Counts an antecedent match; call it when the item is in the scope of the check.
  protected function void note_ante(string id);
    m_ante[id] = m_ante.exists(id) ? m_ante[id] + 1 : 1;
  endfunction

  // Reports a violation with the check ID as message ID (VCHK-02), unless the check is waived.
  protected function void report_violation(string id, bit is_rec, string text);
    if (cfg.is_waived(id) || (is_rec && !cfg.rec_en)) begin
      return;
    end
    violation_ap.write(apb_chk_pkg::apb_chk_index(id));
    m_fire[id] = m_fire.exists(id) ? m_fire[id] + 1 : 1;
    if (is_rec) begin
      `uvm_warning(id, text)
    end else begin
      `uvm_error(id, text)
    end
  endfunction

  // VREQ-APB-0022 (MUST, role B): The transfer tracker shall have no unfinished local request at
  // normal end of test. Spec reference: REF-002 VCHK-22 and VLIF-04. Coverage ID COV_APB_0022.
  // report_violation("APB_ERRB_PENDING_AT_EOT", 0, "VREQ-APB-0022 REF-002 VCHK-22 and VLIF-04:
  // <seen, expected>") on a violation.
  uvm_analysis_imp_sample #(apb_sample, apb_txn_checker) samples;
  uvm_analysis_port #(int unsigned) violation_ap;
  protected bit tracking, hold_valid, warned;
  protected logic [31:0] held_addr;
  protected logic held_write;
  protected longint unsigned waits;

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    samples = new("samples", this);
    violation_ap = new("violation_ap", this);
  endfunction

  // VREQ-APB-0023, VREQ-APB-0024. Count only meaningful samples.
  function void write_sample(apb_sample s);
    bit addr_known, dir_known;
    if (s.reset_on || $isunknown({s.sel,s.en})) begin
      tracking = 0;
      hold_valid = 0;
      return;
    end
    if (!s.sel) begin
      tracking = 0;
      if (s.en) hold_valid = 0;
      addr_known = !$isunknown({s.addr,held_addr});
      dir_known = !$isunknown({s.wr,held_write});
      if (hold_valid && (addr_known || dir_known)) begin
        note_ante("APB_RECM_PADDR_IDLE_HOLD");
        if ((addr_known && s.addr != held_addr) || (dir_known && s.wr != held_write))
          report_violation("APB_RECM_PADDR_IDLE_HOLD", 1,
            $sformatf("VREQ-APB-0023 REF-001 3.1.2 at %0t idle addr/write %h/%b expected %h/%b",
                      $time, s.addr, s.wr, held_addr, held_write));
      end
    end else if (!s.en) begin
      tracking = 1;
      hold_valid = 0;
      waits = 0;
      warned = 0;
    end else if (tracking) begin
      if ($isunknown(s.ready)) tracking = 0;
      else begin
        if (cfg.max_wait_cycles != 0) note_ante("APB_RECS_PREADY_LATENCY");
        if (!s.ready) begin
          waits++;
          if (cfg.max_wait_cycles != 0 && waits > cfg.max_wait_cycles && !warned) begin
            warned = 1;
            report_violation("APB_RECS_PREADY_LATENCY", 1,
              $sformatf("VREQ-APB-0024 VCHK-14 at %0t waits=%0d budget=%0d", $time, waits, cfg.max_wait_cycles));
          end
        end else tracking = 0;
      end
    end else hold_valid = 0;
  endfunction

  virtual function void write(apb_item t);
    hold_valid = !t.malformed && t.status inside {VIP_STATUS_OK, VIP_STATUS_ERROR};
    held_addr = t.addr;
    held_write = t.write;
    if (!hold_valid) tracking = 0;
  endfunction

  virtual function void check_pending();
    note_ante("APB_ERRB_PENDING_AT_EOT");
    if (tracking || cfg.outstanding != 0)
      report_violation("APB_ERRB_PENDING_AT_EOT", 0,
        $sformatf("VREQ-APB-0022 VCHK-22 at %0t expected empty stream, pending=%0b depth=%0d", $time, tracking, cfg.outstanding));
  endfunction

  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("VLSIT_VIP_CHK_SUMMARY", $sformatf("check=APB_ERRB_PENDING_AT_EOT fired=%0d antecedent=%0d state=%s",
              m_fire.exists("APB_ERRB_PENDING_AT_EOT") ? m_fire["APB_ERRB_PENDING_AT_EOT"] : 0, m_ante.exists("APB_ERRB_PENDING_AT_EOT") ? m_ante["APB_ERRB_PENDING_AT_EOT"] : 0,
              cfg.is_waived("APB_ERRB_PENDING_AT_EOT") ? "WAIVED" : (m_ante.exists("APB_ERRB_PENDING_AT_EOT") ? "ACTIVE" : "NOT_EXERCISED")), UVM_NONE)
    `uvm_info("VLSIT_VIP_CHK_SUMMARY", $sformatf("check=APB_RECM_PADDR_IDLE_HOLD fired=%0d antecedent=%0d state=%s",
              m_fire.exists("APB_RECM_PADDR_IDLE_HOLD") ? m_fire["APB_RECM_PADDR_IDLE_HOLD"] : 0, m_ante.exists("APB_RECM_PADDR_IDLE_HOLD") ? m_ante["APB_RECM_PADDR_IDLE_HOLD"] : 0,
              cfg.is_waived("APB_RECM_PADDR_IDLE_HOLD") ? "WAIVED" : (m_ante.exists("APB_RECM_PADDR_IDLE_HOLD") ? "ACTIVE" : "NOT_EXERCISED")), UVM_NONE)
    `uvm_info("VLSIT_VIP_CHK_SUMMARY", $sformatf("check=APB_RECS_PREADY_LATENCY fired=%0d antecedent=%0d state=%s",
              m_fire.exists("APB_RECS_PREADY_LATENCY") ? m_fire["APB_RECS_PREADY_LATENCY"] : 0, m_ante.exists("APB_RECS_PREADY_LATENCY") ? m_ante["APB_RECS_PREADY_LATENCY"] : 0,
              cfg.is_waived("APB_RECS_PREADY_LATENCY") ? "WAIVED" : (m_ante.exists("APB_RECS_PREADY_LATENCY") ? "ACTIVE" : "NOT_EXERCISED")), UVM_NONE)
  endfunction

endclass
