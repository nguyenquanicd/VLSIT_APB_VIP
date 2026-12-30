/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Sequence apb_write_seq: Write with selected lanes.
 */

class apb_write_seq extends apb_base_seq;
  `uvm_object_utils(apb_write_seq)
  function new(string name = "apb_write_seq");
    super.new(name);
  endfunction
  virtual task body();
    repeat (num_items) send_one(1);
  endtask
endclass
