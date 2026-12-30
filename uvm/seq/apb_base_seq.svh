/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Base sequence of the apb VIP (VSEQ-01): sends a number of random legal items.
 */

class apb_base_seq extends uvm_sequence #(apb_item);
  `uvm_object_utils(apb_base_seq)
  function new(string name = "apb_base_seq");
    super.new(name);
  endfunction

  rand int unsigned num_items = 1;
  constraint c_num_items { num_items inside {[1:64]}; }
  apb_item last_item;
  // Optional explicit payload. Gap and wait overrides are independent.
  apb_item template_item;
  int directed_gap = -1;
  int directed_wait = -1;
  apb_inj_e inj_kind = APB_INJ_NONE;
  string exp_chk_id;

  protected function apb_inj_e select_fault();
    apb_item t = apb_item::type_id::create("lookup");
    if (exp_chk_id != "") begin
      for (int i = 1; i <= apb_chk_pkg::LPARA_NCHK; i++) begin
        t.inj = apb_inj_e'(i);
        t.post_randomize();
        if (t.exp_chk_id == exp_chk_id) return t.inj;
      end
      `uvm_fatal("APB_VIP_CFG", "Unknown expected check ID")
    end
    return inj_kind;
  endfunction

  protected task send_one(int dir = -1, int response = -1, int attr = -1,
                          int gap = -1, apb_inj_e fault = APB_INJ_NONE);
    apb_sequencer sqr;
    apb_item t = apb_item::type_id::create("request");
    if (!$cast(sqr, get_sequencer()) || sqr == null)
      `uvm_fatal("APB_VIP_CFG", "Active sequence requires apb_sequencer")
    if (template_item != null) t.copy(template_item);
    else begin
      if (!t.randomize()) begin
        `uvm_error("APB_VIP_SEQ", "Transaction randomization failed")
        return;
      end
      t.prot = sqr.cfg.default_prot;
      t.gap_cycles = $urandom_range(sqr.cfg.gap_max);
      t.wait_cycles = $urandom_range(sqr.cfg.wait_max);
      t.slverr = $urandom_range(99) < sqr.cfg.error_pct;
      if (dir == 1 && !t.write) t.strb = $urandom_range(15);
    end
    if (dir >= 0) t.write = dir[0];
    if (response >= 0) t.slverr = response[0];
    if (attr >= 0) t.prot = attr[2:0];
    if (directed_wait >= 0) t.wait_cycles = directed_wait;
    if (directed_gap >= 0) t.gap_cycles = directed_gap;
    if (gap >= 0) t.gap_cycles = gap;
    t.inj = fault;
    case (fault)
      PSTRB_READ_ZERO, PWRITE_X, PWRITE_STABLE: t.write = 0;
      PSTRB_STABLE, PSTRB_X: t.write = 1;
      PWDATA_STABLE, PWDATA_X: begin t.write = 1; t.strb[0] = 1; end
      default: ;
    endcase
    if (!t.write) t.strb = 0;
    t.post_randomize();
    exp_chk_id = t.exp_chk_id;
    start_item(t);
    finish_item(t);
    last_item = t;
  endtask

  virtual task body();
    repeat (num_items) send_one();
  endtask
endclass
