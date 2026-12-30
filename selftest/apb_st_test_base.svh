/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Base test of the apb self-test: the VIP agent under test (passive by default)
 *                and the independent counterpart on the same interface. +VLSIT_MUTATE=<check
 *                ID> waives that check for checker mutation (VQUA-06).
 */

class apb_st_test_base extends vlsit_vip_st_test_base;

  apb_cfg         vip_cfg;
  apb_agent       vip_agent;
  apb_counterpart counterpart;

  `uvm_component_utils(apb_st_test_base)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Tests override this hook to select the VIP role under test (default: passive host-side
  // monitor).
  virtual function void configure_vip(apb_cfg c);
    c.is_active = 1'b0;
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    vip_cfg = apb_cfg::type_id::create("vip_cfg");
    counterpart = apb_counterpart::type_id::create("counterpart");
    if (!uvm_config_db #(apb_vif_t)::get(this, "", "vif", vip_cfg.vif)) begin
      `uvm_fatal("APB_VIP_QUAL", "virtual interface vif not found in uvm_config_db")
    end
    void'(uvm_config_db #(apb_vif_t)::get(this, "", "vif_b", counterpart.vif_b));
    counterpart.vif = vip_cfg.vif;
    configure_vip(vip_cfg);
    if (m_mutate != "") begin
      vip_cfg.waive(m_mutate, "checker mutation (VQUA-06)");
    end
    uvm_config_db #(apb_cfg)::set(this, "vip_agent", "cfg", vip_cfg);
    vip_agent = apb_agent::type_id::create("vip_agent", this);
  endfunction

endclass
