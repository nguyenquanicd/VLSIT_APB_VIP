/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : The only configuration object of the apb agent (VCFG-01): base knobs from
 *                vlsit_vip_agent_cfg, the virtual interface, and the protocol knobs of the
 *                specification.
 */

class apb_cfg extends vlsit_vip_agent_cfg;

  // Virtual interface of the agent; set it before the agent is built (VCFG-05).
  apb_vif_t vif;
  bit request_waiting;  // Private FIFO occupancy, maintained by monitor and reactive driver.

  // Uniform idle gap 0 through gap_max. A directed gap may exceed the random limit.
  int unsigned gap_max = 3;
  // Uniform wait selection from zero through this bound. Directed values may exceed it.
  int unsigned wait_max = 3;
  // Legal response error probability from 0 to 100. Explicit response overrides distribution.
  int unsigned error_pct = 0;
  // Unspecified metadata. An explicit item takes precedence.
  logic [2:0] default_prot = 0;
  // Performance threshold. Zero disables the recommendation and is logged.
  int unsigned max_wait_cycles = 16;
  // Only one outstanding request supported.
  int unsigned req_depth = 1;
  // Required for this profile. Reject disabling it.
  bit reset_flush = 1;

  `uvm_object_utils(apb_cfg)

  function new(string name = "apb_cfg");
    super.new(name);
    spec_rev = `APB_VIP_SPEC_REV;
  endfunction

  // VCFG-04. Configuration is frozen for this agent after build.
  virtual function void validate();
    super.validate();
    if (vif == null || req_depth != 1 || !reset_flush || error_pct > 100 ||
        $isunknown(default_prot) || !(role inside {VIP_HOST, VIP_DEVICE}))
      `uvm_fatal("APB_VIP_CFG", "Invalid vif, role, depth, reset, error rate or protection")
    if (max_wait_cycles == 0)
      `uvm_warning("APB_VIP_CFG", "Latency recommendation disabled")
    if (!eot_chk_en)
      `uvm_warning("APB_VIP_CFG", "End-of-test checks disabled")
  endfunction
endclass
