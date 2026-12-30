/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Sequence apb_idle_seq: Insert idle gaps and exercise idle retention.
 */

class apb_idle_seq extends apb_base_seq;
  `uvm_object_utils(apb_idle_seq)
  function new(string name = "apb_idle_seq");
    super.new(name);
  endfunction
  rand int unsigned idle_cycles = 1;
  constraint c_gap { idle_cycles inside {[1:64]}; }
  virtual task body();
    send_one();
    repeat (num_items) send_one(-1, -1, -1, idle_cycles);
  endtask
endclass
