/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Sequence apb_device_error_seq: Select one response injection by expected ID.
 */

class apb_device_error_seq extends apb_base_seq;
  `uvm_object_utils(apb_device_error_seq)
  function new(string name = "apb_device_error_seq");
    super.new(name);
  endfunction
  virtual task body();
    apb_sequencer sqr;
    apb_inj_e fault = select_fault();
    if (!$cast(sqr, get_sequencer()) || sqr == null)
      `uvm_fatal("APB_VIP_CFG", "Fault injection needs an active sequencer")
    if (sqr.cfg.role != VIP_DEVICE || !(fault inside {PREADY_X,PSLVERR_X,PRDATA_VALID,PSLVERR_QUIET,PREADY_LATENCY}))
      `uvm_fatal("APB_VIP_CFG", "Select a valid check ID for this role")
    send_one(-1, 0, -1, 0, fault);
  endtask
endclass
