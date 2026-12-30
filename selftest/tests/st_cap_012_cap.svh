/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_cap_012_cap: Show the capability of VREQ-APB-0001;VREQ-
 *                APB-0002;VREQ-APB-0003;VREQ-APB-0004;VREQ-APB-0005;VREQ-APB-0006;VREQ-
 *                APB-0009;VREQ-APB-0011;VREQ-APB-0012;VREQ-APB-0013;VREQ-APB-0014;VREQ-
 *                APB-0015;VREQ-APB-0016;VREQ-APB-0018;VREQ-APB-0019;VREQ-APB-0020;VREQ-
 *                APB-0021;VREQ-APB-0023: generate or present it so the VIP monitor reports it
 *                with matching fields.
 */

class st_cap_012_cap extends apb_st_test_base;

  `uvm_component_utils(st_cap_012_cap)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_cap_012_cap");
    counterpart.st_cap_012_cap_stim();
    counterpart.wait_cycles(4);
    phase.drop_objection(this, "st_cap_012_cap");
  endtask

endclass
