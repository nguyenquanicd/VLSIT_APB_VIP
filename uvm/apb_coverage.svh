/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Functional coverage of the apb VIP (VCOV-01 to VCOV-07). It samples observed
 *                items only. Valid and invalid boundary values are separate bins; malformed and
 *                aborted transfers have their own covergroup. Covergroup forms follow VPRT-50.
 */

`uvm_analysis_imp_decl(_violation)
class apb_coverage extends vlsit_vip_cov_base #(apb_item, apb_cfg);

  `uvm_component_utils(apb_coverage)

  // COV_APB_0009 for VREQ-APB-0009: Write byte mask (unsigned) from BND-003.
  covergroup cg_cov_apb_0009 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0009";
    cp_value : coverpoint value {
      bins valid_range = {[0:15]};
    }
  endgroup

  // COV_APB_0011 for VREQ-APB-0011: Read byte mask (unsigned) from BND-002.
  covergroup cg_cov_apb_0011 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0011";
    cp_value : coverpoint value {
      bins valid_value = {0};
      bins inv_above = {1};
    }
  endgroup

  // COV_APB_0018 for VREQ-APB-0018: SETUP duration (cycle) from BND-001.
  covergroup cg_cov_apb_0018 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0018";
    cp_value : coverpoint value {
      bins valid_value = {1};
      bins inv_below = {0};
      bins inv_above = {2};
    }
  endgroup

  // COV_APB_0019 for VREQ-APB-0019: SETUP duration (cycle) from BND-001.
  covergroup cg_cov_apb_0019 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0019";
    cp_value : coverpoint value {
      bins valid_value = {1};
      bins inv_below = {0};
      bins inv_above = {2};
    }
  endgroup

  // COV_APB_0021 for VREQ-APB-0021: SETUP duration (cycle) from BND-001.
  covergroup cg_cov_apb_0021 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0021";
    cp_value : coverpoint value {
      bins valid_value = {1};
      bins inv_below = {0};
      bins inv_above = {2};
    }
  endgroup

  // COV_APB_0022 for VREQ-APB-0022: Local outstanding requests (count) from BND-004.
  covergroup cg_cov_apb_0022 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0022";
    cp_value : coverpoint value {
      bins valid_range = {[0:1]};
      bins inv_above = {2};
    }
  endgroup

  // COV_APB_0024 for VREQ-APB-0024: Wait budget at default setting (cycle) from BND-005.
  covergroup cg_cov_apb_0024 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0024";
    cp_value : coverpoint value {
      bins valid_range = {[0:16]};
      bins inv_above = {17};
    }
  endgroup

  // COV_APB_0025 for VREQ-APB-0025: Address encoding (unsigned) from BND-006.
  covergroup cg_cov_apb_0025 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0025";
    cp_value : coverpoint value {
      bins low = {32'd0}; bins high = {32'hffff_ffff}; bins other = {[1:32'hffff_fffe]};
    }
  endgroup

  // COV_APB_0026 for VREQ-APB-0026: Write byte mask (unsigned) from BND-003.
  covergroup cg_cov_apb_0026 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0026";
    cp_value : coverpoint value {
      bins valid_range = {[0:15]};
    }
  endgroup

  // COV_APB_0027 for VREQ-APB-0027: the scenario was observed at least once.
  covergroup cg_cov_apb_0027 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0027";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // COV_APB_0028 for VREQ-APB-0028: the scenario was observed at least once.
  covergroup cg_cov_apb_0028 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0028";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // COV_APB_0029 for VREQ-APB-0029: the scenario was observed at least once.
  covergroup cg_cov_apb_0029 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0029";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // COV_APB_0030 for VREQ-APB-0030: the scenario was observed at least once.
  covergroup cg_cov_apb_0030 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0030";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // COV_APB_0031 for VREQ-APB-0031: Protection encoding (unsigned) from BND-008.
  covergroup cg_cov_apb_0031 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0031";
    cp_value : coverpoint value {
      bins valid_range = {[0:7]};
    }
  endgroup

  // COV_APB_0033 for VREQ-APB-0033: the scenario was observed at least once.
  covergroup cg_cov_apb_0033 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0033";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // COV_APB_0034 for VREQ-APB-0034: Local outstanding requests (count) from BND-004.
  covergroup cg_cov_apb_0034 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0034";
    cp_value : coverpoint value {
      bins valid_range = {[0:1]};
      bins inv_above = {2};
    }
  endgroup

  // COV_APB_0035 for VREQ-APB-0035: the scenario was observed at least once.
  covergroup cg_cov_apb_0035 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0035";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // COV_APB_0037 for VREQ-APB-0037: Data encoding (unsigned) from BND-007.
  covergroup cg_cov_apb_0037 with function sample(int unsigned value);
    option.per_instance = 1;
    option.name = "COV_APB_0037";
    cp_value : coverpoint value {
      bins low = {32'd0}; bins high = {32'hffff_ffff}; bins other = {[1:32'hffff_fffe]};
    }
  endgroup

  // COV_APB_0038 for VREQ-APB-0038: the scenario was observed at least once.
  covergroup cg_cov_apb_0038 with function sample(bit seen);
    option.per_instance = 1;
    option.name = "COV_APB_0038";
    cp_seen : coverpoint seen { bins hit = {1'b1}; }
  endgroup

  // Status of every observed transfer, including aborted and malformed ones (VCOV-04).
  covergroup cg_status with function sample(vlsit_vip_status_e st, bit bad);
    option.per_instance = 1;
    option.name = "COV_APB_STATUS";
    cp_status : coverpoint st;
    cp_malformed : coverpoint bad { bins clean = {1'b0}; bins malformed = {1'b1}; }
  endgroup

  uvm_analysis_imp_sample #(apb_sample, apb_coverage) samples;
  uvm_analysis_imp_violation #(int unsigned, apb_coverage) violations;
  protected int unsigned old_fire[apb_chk_pkg::LPARA_NCHK];
  protected int unsigned setup_count, gap, this_gap, wait_samples;
  protected bit previous_valid, previous_write, idle_context, have_request;
  protected bit was_reset, early_ready_seen;
  protected logic [31:0] idle_addr;
  protected logic idle_dir;
  protected int unsigned bus_phase;

  // CVR-001. Latency boundaries refer to the approved default budget.
  covergroup cg_response with function sample(bit wr, bit err, longint unsigned n);
    option.per_instance = 1;
    direction: coverpoint wr;
    response: coverpoint err;
    latency: coverpoint n {
      bins immediate = {0};
      bins one = {1};
      bins several = {[2:15]};
      bins budget = {16};
      bins over = {17};
      bins extended_wait = {[18:$]};
    }
    response_matrix: cross direction, response, latency;
  endgroup

  // CVR-002. The read path has no active byte lanes.
  covergroup cg_write with function sample(bit [3:0] lanes, bit [2:0] attr);
    option.per_instance = 1;
    mask: coverpoint lanes {bins values[] = {[0:15]};}
    protection: coverpoint attr {bins codes[] = {[0:7]};}
    lane_matrix: cross mask, protection;
  endgroup
  covergroup cg_read with function sample(bit [2:0] attr);
    option.per_instance = 1;
    protection: coverpoint attr {bins codes[] = {[0:7]};}
  endgroup
  // CVR-003. Reset breaks adjacency.
  covergroup cg_pairs with function sample(bit [1:0] pair_kind, int unsigned cycles);
    option.per_instance = 1;
    orders: coverpoint pair_kind {bins pairs[] = {[0:3]};}
    gaps: coverpoint cycles {bins short_gaps[] = {[0:3]}; bins longer = {[4:$]};}
    transitions: cross orders, gaps;
  endgroup

  // CVR-004. Sample the interrupted phase once and record recovery separately.
  covergroup cg_reset with function sample(int unsigned prior_phase, bit resumed);
    option.per_instance = 1;
    interrupted: coverpoint prior_phase {bins phases[] = {[0:4]};}
    restart: coverpoint resumed;
    reset_matrix: cross interrupted, restart;
  endgroup
  protected bit recovery_pending;
  protected int unsigned reset_phase;

  // CVR-005. Ready has no handshake meaning in SETUP.
  covergroup cg_early with function sample(logic ready);
    option.per_instance = 1;
    early: coverpoint ready {bins low = {0}; bins high = {1}; bins unknown_val = {1'bx,1'bz};}
  endgroup

  // CVR-006 and CVR-007. Only checker events feed these bins.
  covergroup cg_injection with function sample(int unsigned idx);
    option.per_instance = 1;
    detected: coverpoint idx {bins per_check[] = {[0:23]};}
  endgroup
  covergroup cg_cov_apb_0023 with function sample(bit retained);
    option.per_instance = 1;
    option.name = "COV_APB_0023";
    hold_result: coverpoint retained {bins held = {1}; bins changed = {0};}
  endgroup

  // CVR-008. Unsupported widths are recorded by the external build harness.
  covergroup cg_fields with function sample(bit [31:0] a, bit [31:0] d, bit wr);
    option.per_instance = 1;
    low_address: coverpoint a[1:0];
    addresses: coverpoint a {bins low = {0}; bins high = {32'hffff_ffff}; bins middle = {[1:32'hffff_fffe]};}
    payload: coverpoint d {bins low = {0}; bins high = {32'hffff_ffff}; bins middle = {[1:32'hffff_fffe]};}
    direction: coverpoint wr;
    extrema: cross payload, direction;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_cov_apb_0009 = new();
    cg_cov_apb_0011 = new();
    cg_cov_apb_0018 = new();
    cg_cov_apb_0019 = new();
    cg_cov_apb_0021 = new();
    cg_cov_apb_0022 = new();
    cg_cov_apb_0024 = new();
    cg_cov_apb_0025 = new();
    cg_cov_apb_0026 = new();
    cg_cov_apb_0027 = new();
    cg_cov_apb_0028 = new();
    cg_cov_apb_0029 = new();
    cg_cov_apb_0030 = new();
    cg_cov_apb_0031 = new();
    cg_cov_apb_0033 = new();
    cg_cov_apb_0034 = new();
    cg_cov_apb_0035 = new();
    cg_cov_apb_0037 = new();
    cg_cov_apb_0038 = new();
    samples = new("samples", this);
    violations = new("violations", this);
    cg_response = new();
    cg_write = new();
    cg_read = new();
    cg_pairs = new();
    cg_reset = new();
    cg_early = new();
    cg_fields = new();
    cg_cov_apb_0023 = new();
    cg_status = new();
    cg_injection = new();
  endfunction

  function void write_violation(int unsigned idx);
    if (idx < apb_chk_pkg::LPARA_NCHK) cg_injection.sample(idx);
  endfunction

  protected function void sample_violations();
    foreach (old_fire[i]) begin
      if (cfg.vif.chk_fire_cnt[i] != old_fire[i]) begin
        write_violation(i);
        old_fire[i] = cfg.vif.chk_fire_cnt[i];
      end
    end
  endfunction

  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    sample_violations();
  endfunction

  function void write_sample(apb_sample s);
    bit known_a, known_d;
    sample_violations();
    if (s.reset_on) begin
      if (!was_reset) begin
        reset_phase = bus_phase;
        cg_reset.sample(reset_phase, 0);
        recovery_pending = 1;
      end
      was_reset = 1;
      previous_valid = 0;
      idle_context = 0;
      setup_count = 0;
      have_request = 0;
      gap = 0;
      bus_phase = 0;
      return;
    end
    was_reset = 0;
    cg_cov_apb_0022.sample(cfg.outstanding);
    if (!cfg.is_active) cg_cov_apb_0034.sample(cfg.outstanding);
    if ($isunknown({s.sel,s.en})) begin
      idle_context = 0;
      previous_valid = 0;
      setup_count = 0;
      have_request = 0;
      return;
    end
    if (!s.sel) begin
      bus_phase = 0;
      if (s.en || have_request) begin
        previous_valid = 0;
        idle_context = 0;
      end
      have_request = 0;
      setup_count = 0;
      if (gap != '1) gap++;
      known_a = !$isunknown({s.addr,idle_addr});
      known_d = !$isunknown({s.wr,idle_dir});
      if (idle_context && (known_a || known_d))
        cg_cov_apb_0023.sample((!known_a || s.addr == idle_addr) && (!known_d || s.wr == idle_dir));
      return;
    end
    idle_context = 0;
    if (!s.en) begin
      setup_count++;
      this_gap = gap;
      gap = 0;
      wait_samples = 0;
      have_request = 1;
      early_ready_seen = 1;
      cg_early.sample(s.ready);
      bus_phase = 1;
    end else begin
      if (setup_count != 0 || !have_request) begin
        cg_cov_apb_0018.sample(setup_count);
        cg_cov_apb_0019.sample(setup_count);
        cg_cov_apb_0021.sample(setup_count);
      end
      setup_count = 0;
      if (have_request) begin
        bus_phase = wait_samples == 0 ? 2 : 3;
        if (s.ready === 1'b0) wait_samples++;
        else begin
          have_request = 0;
          if (s.ready === 1'b1) bus_phase = 4;
        end
      end
    end
    if (s.wr === 1'b0 && !$isunknown(s.strb) && s.strb != 0)
      cg_cov_apb_0011.sample(s.strb);
  endfunction

  virtual function void write(apb_item t);
    cg_status.sample(t.status, t.malformed);
    if (t.malformed || t.status inside {VIP_STATUS_ABORTED_BY_RESET,VIP_STATUS_TIMEOUT}) begin
      previous_valid = 0;
      idle_context = 0;
      if (t.status == VIP_STATUS_ABORTED_BY_RESET) cg_cov_apb_0035.sample(1);
      return;
    end
    if ($isunknown({t.write,t.addr,t.strb,t.prot,t.slverr})) return;
    if (recovery_pending) begin
      cg_reset.sample(reset_phase, 1);
      recovery_pending = 0;
    end
    cg_response.sample(t.write, t.slverr, t.wait_count);
    cg_cov_apb_0024.sample(int'(t.wait_count));
    cg_cov_apb_0031.sample(t.prot);
    cg_cov_apb_0027.sample(1);
    if (early_ready_seen) cg_cov_apb_0033.sample(1);
    if (t.write) begin
      cg_write.sample(t.strb, t.prot);
      cg_cov_apb_0009.sample(t.strb);
      cg_cov_apb_0026.sample(t.strb);
      if (t.strb == '1 && !$isunknown(t.wdata)) cg_fields.sample(t.addr, t.wdata, 1);
    end else begin
      cg_read.sample(t.prot);
      cg_cov_apb_0011.sample(t.strb);
      cg_cov_apb_0025.sample(t.addr);
      if (!t.slverr && !$isunknown(t.rdata)) begin
        cg_cov_apb_0037.sample(t.rdata);
        cg_fields.sample(t.addr, t.rdata, 0);
      end
    end
    if (t.slverr) cg_cov_apb_0029.sample(1);
    else cg_cov_apb_0030.sample(1);
    if (previous_valid) begin
      cg_pairs.sample({previous_write,t.write},this_gap);
      if (this_gap == 0) cg_cov_apb_0028.sample(1);
      else cg_cov_apb_0038.sample(1);
    end
    idle_addr = t.addr;
    idle_dir = t.write;
    idle_context = 1;
    previous_valid = 1;
    previous_write = t.write;
  endfunction
endclass
