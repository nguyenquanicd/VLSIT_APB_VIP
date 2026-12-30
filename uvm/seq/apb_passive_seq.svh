/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Sequence apb_passive_seq: Observe independently supplied transfers with no
 *                output drive.
 */

class apb_passive_seq extends apb_base_seq;
  `uvm_object_utils(apb_passive_seq)
  function new(string name = "apb_passive_seq");
    super.new(name);
  endfunction
  // External coordinator drives the endpoints or reset. Start on null.
  uvm_blocking_put_port #(apb_item) requests;
  uvm_blocking_get_port #(apb_item) results;
  virtual task body();
    apb_item command = apb_item::type_id::create("observe_external");
    if (get_sequencer() != null || requests == null || results == null)
      `uvm_fatal("APB_VIP_CFG", "Use an external coordinator with bound request and result ports")
    command.reason = "observe_external";
    command.wait_cycles = directed_wait < 0 ? 0 : directed_wait;
    requests.put(command);
    results.get(last_item);
    if (last_item == null)
      `uvm_error("APB_VIP_SEQ", "Missing coordinator observation")
  endtask
endclass
