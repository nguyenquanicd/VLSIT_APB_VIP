/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Error sequence of the apb VIP (VSEQ-03): sends one item that carries the
 *                requested injection. The driver produces exactly that violation; exp_chk_id
 *                names the check that must fire.
 */

class apb_error_seq extends apb_base_seq;
  `uvm_object_utils(apb_error_seq)
  function new(string name = "apb_error_seq");
    super.new(name);
  endfunction
  virtual task body();
    apb_sequencer sqr;
    apb_inj_e fault = select_fault();
    if (!$cast(sqr, get_sequencer()) || sqr == null)
      `uvm_fatal("APB_VIP_CFG", "Fault injection needs an active sequencer")
    if (sqr.cfg.role != VIP_HOST || !(fault inside {PSEL_X,PENABLE_X,PWRITE_X,PADDR_X,PPROT_X,PSTRB_X,PWDATA_X,PSTRB_READ_ZERO,PADDR_STABLE,PWRITE_STABLE,PPROT_STABLE,PSTRB_STABLE,PWDATA_STABLE,PENABLE_ENTRY,PENABLE_SETUP,PSEL_WAIT,PENABLE_EXIT,PADDR_IDLE_HOLD}))
      `uvm_fatal("APB_VIP_CFG", "Select a valid check ID for this role")
    send_one(-1, 0, -1, 0, fault);
  endtask
endclass
