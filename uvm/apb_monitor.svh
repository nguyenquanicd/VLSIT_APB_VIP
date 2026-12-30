/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Monitor of the apb VIP: decodes the pins through mon_cb into one new apb_item
 *                per transfer and tracks the reset (VMON-01 to VMON-05). It never checks and
 *                never drives.
 */

// One sampled edge for private, synchronous observers. No driver state.
typedef struct packed {
  logic reset_on, sel, en, wr, ready, err;
  logic [31:0] addr, wd, rd;
  logic [3:0] strb;
  logic [2:0] prot;
} apb_sample;
`uvm_analysis_imp_decl(_sample)

class apb_monitor extends vlsit_vip_monitor_base #(apb_item, apb_cfg);
  `uvm_component_utils(apb_monitor)
  uvm_analysis_port #(apb_sample) sample_ap;
  uvm_analysis_port #(apb_item) internal_ap;
  protected apb_item pending;
  protected bit recovering;
  int unsigned completed;
  int unsigned aborts;
  int unsigned framing_errors;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    sample_ap = new("sample_ap", this);
    internal_ap = new("internal_ap", this);
  endfunction

  protected function apb_item capture(apb_sample s);
    apb_item t = apb_item::type_id::create("observed");
    t.start_time = $time;
    t.addr = s.addr;
    t.write = s.wr;
    t.wdata = s.wd;
    t.strb = s.strb;
    t.prot = s.prot;
    return t;
  endfunction

  protected function void finish_observation(apb_item t);
    t.end_time = $time;
    if (t.malformed) framing_errors++;
    else if (t.status == VIP_STATUS_ABORTED_BY_RESET) aborts++;
    else completed++;
    if (cfg.trace_en) begin
      void'(begin_tr(t));
      end_tr(t);
    end
    if (!cfg.en_monitor_ap) internal_ap.write(t);
    publish(t);
    if (pending != null) begin
      pending = null;
      transfer_ended();
    end
  endfunction

  // MON-002. Reset also invalidates partially decoded frames between edges.
  virtual task track_reset();
    forever begin
      cfg.in_reset = (cfg.vif.presetn !== 1'b1);
      if (cfg.in_reset) begin
        recovering = 0;
        if (pending != null) begin
          pending.status = VIP_STATUS_ABORTED_BY_RESET;
          finish_observation(pending);
        end
      end
      @(cfg.vif.presetn);
    end
  endtask

  protected function void abandon(apb_sample s, string why);
    apb_item t;
    if (recovering && pending == null) return;
    t = pending == null ? capture(s) : pending;
    t.malformed = 1;
    t.reason = why;
    finish_observation(t);
    recovering = 1;
  endfunction

  // MON-001, MON-003, MON-004 and MON-005. Sample before classifying.
  virtual task collect_trans();
    apb_sample s;
    apb_item snapshot;
    forever begin
      @(cfg.vif.mon_cb);
      s.reset_on = cfg.in_reset || cfg.vif.presetn !== 1'b1;
      s.sel = cfg.vif.mon_cb.psel;
      s.en = cfg.vif.mon_cb.penable;
      s.wr = cfg.vif.mon_cb.pwrite;
      s.addr = cfg.vif.mon_cb.paddr;
      s.wd = cfg.vif.mon_cb.pwdata;
      s.strb = cfg.vif.mon_cb.pstrb;
      s.prot = cfg.vif.mon_cb.pprot;
      s.ready = cfg.vif.mon_cb.pready;
      s.rd = cfg.vif.mon_cb.prdata;
      s.err = cfg.vif.mon_cb.pslverr;
      sample_ap.write(s);
      if (s.reset_on) continue;
      if ($isunknown({s.sel,s.en})) begin
        abandon(s, "unknown phase");
      end else if (!s.sel) begin
        if (pending != null) abandon(s, "select dropped before completion");
        recovering = 0;
      end else if (!s.en) begin
        if (pending != null) abandon(s, "SETUP repeated");
        recovering = 0;
        pending = capture(s);
        transfer_started();
        if (cfg.is_active && cfg.role == VIP_DEVICE) begin
          if (cfg.request_waiting)
            `uvm_fatal("APB_AUX_OVERFLOW", "Reactive request path depth exceeded")
          cfg.request_waiting = 1;
          snapshot = capture(s);
          publish_request(snapshot);
        end
      end else if (pending == null) begin
        abandon(s, "ACCESS without SETUP");
      end else if ($isunknown(s.ready)) begin
        abandon(s, "unknown ready");
      end else if (!s.ready) begin
        pending.wait_count++;
      end else begin
        pending.rdata = s.rd;
        pending.slverr = s.err;
        pending.status = s.err === 0 ? VIP_STATUS_OK : VIP_STATUS_ERROR;
        if ($isunknown(s.err)) begin
          pending.malformed = 1;
          pending.reason = "unknown terminal status";
        end
        finish_observation(pending);
      end
    end
  endtask

  // The pending check has one owner, apb_txn_checker (VARC-02).
  virtual function void check_phase(uvm_phase phase);
    if (cfg.expect_traffic && completed == 0)
      `uvm_error("APB_VIP_NO_TRAFFIC", "No selected completion was observed")
  endfunction
endclass
