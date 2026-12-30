/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Sequence apb_pair_seq: Back-to-back pairs in both directions.
 */

class apb_pair_seq extends apb_base_seq;
  `uvm_object_utils(apb_pair_seq)
  function new(string name = "apb_pair_seq");
    super.new(name);
  endfunction
  rand bit first_write;
  rand bit second_write;
  virtual task body();
    repeat (num_items) begin
      send_one(int'(first_write));
      send_one(int'(second_write), -1, -1, 0);
    end
  endtask
endclass
