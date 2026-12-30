/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_cap_013_cap: Show the capability of VREQ-APB-0007;VREQ-
 *                APB-0008;VREQ-APB-0010;VREQ-APB-0017;VREQ-APB-0024: generate or present it so
 *                the VIP monitor reports it with matching fields.
 */

class st_cap_013_cap extends apb_st_test_base;

  `uvm_component_utils(st_cap_013_cap)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_cap_013_cap");
    counterpart.st_cap_013_cap_stim();
    counterpart.wait_cycles(4);
    phase.drop_objection(this, "st_cap_013_cap");
  endtask

endclass
