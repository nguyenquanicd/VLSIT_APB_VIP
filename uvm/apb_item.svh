/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Transaction item of the apb VIP: one protocol transfer (VITM-01 to VITM-05).
 *                The injection field and exp_chk_id request a violation; status and timestamps
 *                describe the observation. do_compare compares protocol payload only.
 */


// Error injection kinds, one per INJ row of the specification (VITM-03, VDRV-05).
typedef enum bit [7:0] {
  APB_INJ_NONE = 0,
  PSEL_X,
  PENABLE_X,
  PWRITE_X,
  PADDR_X,
  PPROT_X,
  PSTRB_X,
  PREADY_X,
  PSLVERR_X,
  PWDATA_X,
  PRDATA_VALID,
  PSTRB_READ_ZERO,
  PADDR_STABLE,
  PWRITE_STABLE,
  PPROT_STABLE,
  PSTRB_STABLE,
  PWDATA_STABLE,
  PSLVERR_QUIET,
  PENABLE_ENTRY,
  PENABLE_SETUP,
  PSEL_WAIT,
  PENABLE_EXIT,
  APB_INJ_022,
  PADDR_IDLE_HOLD,
  PREADY_LATENCY
} apb_inj_e;

typedef vlsit_vip_status_e apb_status_e;

class apb_item extends uvm_sequence_item;

  // Raw address
  rand logic [((`APB_VIP_ADDR_WIDTH))-1:0] addr;
  // Write if high
  rand logic write;
  // Request data
  rand logic [((`APB_VIP_DATA_WIDTH))-1:0] wdata;
  // Zero on reads
  rand logic [((`APB_VIP_DATA_WIDTH)/8)-1:0] strb;
  // Default zero unless selected
  rand logic [2:0] prot;
  // Response data
  rand logic [((`APB_VIP_DATA_WIDTH))-1:0] rdata;
  // Response error
  rand logic slverr;
  // Requested response delay
  rand int unsigned wait_cycles;
  // Requester idle cycles
  rand int unsigned gap_cycles;
  // Observed waits, trap overflow
  longint unsigned wait_count;
  // SETUP timestamp
  time start_time;
  // Completion or abort timestamp
  time end_time;
  // OK, ERROR, ABORTED_BY_RESET or TIMEOUT
  apb_status_e status = VIP_STATUS_OK;
  bit malformed;
  string reason;
  apb_inj_e inj = APB_INJ_NONE;
  string exp_chk_id;

  constraint legal_strobes { !write -> strb == 0; }
  constraint default_delays {
    soft wait_cycles inside {[0:3]};
    soft gap_cycles inside {[0:3]};
  }
  constraint default_attr { soft prot == 0; }
  constraint default_response { soft slverr == 0; }

  `uvm_object_utils(apb_item)

  function new(string name = "apb_item");
    super.new(name);
  endfunction

  // Derives exp_chk_id from the injection so the expectation cannot drift (VQUA-04).
  function void post_randomize();
    case (inj)
      PSEL_X: exp_chk_id = "APB_ERRM_PSEL_X";
      PENABLE_X: exp_chk_id = "APB_ERRM_PENABLE_X";
      PWRITE_X: exp_chk_id = "APB_ERRM_PWRITE_X";
      PADDR_X: exp_chk_id = "APB_ERRM_PADDR_X";
      PPROT_X: exp_chk_id = "APB_ERRM_PPROT_X";
      PSTRB_X: exp_chk_id = "APB_ERRM_PSTRB_X";
      PREADY_X: exp_chk_id = "APB_ERRS_PREADY_X";
      PSLVERR_X: exp_chk_id = "APB_ERRS_PSLVERR_X";
      PWDATA_X: exp_chk_id = "APB_ERRM_PWDATA_X";
      PRDATA_VALID: exp_chk_id = "APB_ERRS_PRDATA_VALID";
      PSTRB_READ_ZERO: exp_chk_id = "APB_ERRM_PSTRB_READ_ZERO";
      PADDR_STABLE: exp_chk_id = "APB_ERRM_PADDR_STABLE";
      PWRITE_STABLE: exp_chk_id = "APB_ERRM_PWRITE_STABLE";
      PPROT_STABLE: exp_chk_id = "APB_ERRM_PPROT_STABLE";
      PSTRB_STABLE: exp_chk_id = "APB_ERRM_PSTRB_STABLE";
      PWDATA_STABLE: exp_chk_id = "APB_ERRM_PWDATA_STABLE";
      PSLVERR_QUIET: exp_chk_id = "APB_RECS_PSLVERR_QUIET";
      PENABLE_ENTRY: exp_chk_id = "APB_ERRM_PENABLE_ENTRY";
      PENABLE_SETUP: exp_chk_id = "APB_ERRM_PENABLE_SETUP";
      PSEL_WAIT: exp_chk_id = "APB_ERRM_PSEL_WAIT";
      PENABLE_EXIT: exp_chk_id = "APB_ERRM_PENABLE_EXIT";
      APB_INJ_022: exp_chk_id = "APB_ERRB_PENDING_AT_EOT";
      PADDR_IDLE_HOLD: exp_chk_id = "APB_RECM_PADDR_IDLE_HOLD";
      PREADY_LATENCY: exp_chk_id = "APB_RECS_PREADY_LATENCY";
      default: exp_chk_id = "";
    endcase
  endfunction

  virtual function string convert2string();
    return $sformatf("addr=%08h write=%b wdata=%08h strb=%h prot=%b rdata=%08h err=%b waits=%0d start=%0t end=%0t status=%s malformed=%b reason=%s inj=%s exp=%s",
      addr, write, wdata, strb, prot, rdata, slverr, wait_count, start_time, end_time,
      status.name(), malformed, reason, inj.name(), exp_chk_id);
  endfunction

  virtual function void do_copy(uvm_object rhs);
    apb_item r;
    super.do_copy(rhs);
    if (!$cast(r, rhs)) begin
      `uvm_fatal("APB_VIP_ITEM", "do_copy: rhs is not a apb_item")
    end
    addr = r.addr;
    write = r.write;
    wdata = r.wdata;
    strb = r.strb;
    prot = r.prot;
    rdata = r.rdata;
    slverr = r.slverr;
    wait_cycles = r.wait_cycles;
    gap_cycles = r.gap_cycles;
    wait_count = r.wait_count;
    start_time = r.start_time;
    end_time = r.end_time;
    status = r.status;
    malformed = r.malformed;
    reason = r.reason;
    inj = r.inj;
    exp_chk_id = r.exp_chk_id;
  endfunction

  virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    apb_item r;
    if (!$cast(r, rhs)) return 0;
    if ({addr, write, prot, strb, slverr} !==
        {r.addr, r.write, r.prot, r.strb, r.slverr}) return 0;
    if (write) begin
      foreach (strb[i]) begin
        if (strb[i] && wdata[8*i +: 8] !== r.wdata[8*i +: 8]) return 0;
      end
    end else if (!slverr && rdata !== r.rdata) return 0;
    return 1;
  endfunction

  virtual function void do_record(uvm_recorder recorder);
    super.do_record(recorder);
    recorder.record_string("apb", convert2string());
    recorder.record_field("addr", addr, $bits(addr), UVM_HEX);
    recorder.record_field("wdata", wdata, $bits(wdata), UVM_HEX);
    recorder.record_field("rdata", rdata, $bits(rdata), UVM_HEX);
  endfunction
endclass
