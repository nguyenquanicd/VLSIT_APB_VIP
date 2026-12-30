/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Sequence apb_prot_seq: Apply protection encodings and check default hint.
 */

class apb_prot_seq extends apb_base_seq;
  `uvm_object_utils(apb_prot_seq)
  function new(string name = "apb_prot_seq");
    super.new(name);
  endfunction
  virtual task body();
    send_one();
    for (int i = 0; i < 8; i++) begin
      send_one(0, -1, i);
      send_one(1, -1, i);
    end
  endtask
endclass
