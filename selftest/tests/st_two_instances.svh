/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Self-test st_two_instances: Inject one violation on the first interface only;
 *                a second agent with a different cfg on the second interface must stay clean
 *                (VAGT-04).
 */

class st_two_instances extends apb_st_test_base;

  apb_cfg   cfg_b;
  apb_agent agent_b;

  `uvm_component_utils(st_two_instances)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    cfg_b = apb_cfg::type_id::create("cfg_b");
    cfg_b.vif = counterpart.vif_b;
    cfg_b.is_active = 1'b0;
    cfg_b.rec_en = 1'b0;
    uvm_config_db #(apb_cfg)::set(this, "agent_b", "cfg", cfg_b);
    agent_b = apb_agent::type_id::create("agent_b", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "st_two_instances");
    m_catcher.expect_error("APB_ERRM_PSEL_X", 1, 1);
    m_catcher.start_window();
    counterpart.st_two_instances_stim();
    counterpart.wait_cycles(4);
    m_catcher.end_window();
    phase.drop_objection(this, "st_two_instances");
  endtask

endclass
