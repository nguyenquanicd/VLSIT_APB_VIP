/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_x_idle: With the VIP host active and idle_value X, check from the
 *                counterpart that payload is X whenever its qualifier is inactive (VIFC-10).
 */

class st_x_idle extends apb_st_test_base;

  `uvm_component_utils(st_x_idle)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void configure_vip(apb_cfg c);
    c.is_active = 1'b1;
    c.role = VIP_HOST;
    c.idle_value = VIP_IDLE_X;
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_x_idle");
    counterpart.st_x_idle_stim();
    counterpart.wait_cycles(4);
    phase.drop_objection(this, "st_x_idle");
  endtask

endclass
