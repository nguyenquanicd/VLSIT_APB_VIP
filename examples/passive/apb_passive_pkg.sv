/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Passive example of the apb VIP: an observe-only agent next to the traffic
 *                source (VAPI-02).
 */

`timescale 1ns/1ps

`include "uvm_macros.svh"

package apb_passive_pkg;

  import uvm_pkg::*;
  import vlsit_vip_base_pkg::*;
  import apb_vip_pkg::*;

  class apb_passive_test extends uvm_test;

    apb_cfg   host_cfg;
    apb_cfg   device_cfg;
    apb_cfg   mon_cfg;
    uvm_tlm_analysis_fifo #(apb_item) observations;
    apb_agent host;
    apb_agent device;
    apb_agent observer;

    `uvm_component_utils(apb_passive_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      observations = new("observations", this);
      host_cfg   = apb_cfg::type_id::create("host_cfg");
      device_cfg = apb_cfg::type_id::create("device_cfg");
      mon_cfg    = apb_cfg::type_id::create("mon_cfg");
      if (!uvm_config_db #(apb_vif_t)::get(this, "", "vif", host_cfg.vif)) begin
        `uvm_fatal("APB_VIP_CFG", "virtual interface vif not found in uvm_config_db")
      end
      device_cfg.vif  = host_cfg.vif;
      mon_cfg.vif     = host_cfg.vif;
      device_cfg.role = VIP_DEVICE;
      // Only the primary observer reports stream diagnostics on this shared interface.
      device_cfg.en_txn_chk = 0;
      device_cfg.en_cov = 0;
      host_cfg.en_txn_chk = 0;
      host_cfg.en_cov = 0;
      mon_cfg.is_active = 1'b0;   // observe only: no sequencer, no driver
      uvm_config_db #(apb_cfg)::set(this, "host", "cfg", host_cfg);
      uvm_config_db #(apb_cfg)::set(this, "device", "cfg", device_cfg);
      uvm_config_db #(apb_cfg)::set(this, "observer", "cfg", mon_cfg);
      host     = apb_agent::type_id::create("host", this);
      device   = apb_agent::type_id::create("device", this);
      observer = apb_agent::type_id::create("observer", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      observer.ap.connect(observations.analysis_export);
    endfunction

    protected task check_result(apb_item sent);
      apb_item observed;
      observations.get(observed);
      if (observed.status != VIP_STATUS_OK || observed.malformed ||
          !observed.compare(sent) || observed.wait_count != sent.wait_count)
        `uvm_error("APB_VIP_EXAMPLE", "Observed transfer differs from completed request")
    endtask

    virtual task run_phase(uvm_phase phase);
      apb_write_seq wr = apb_write_seq::type_id::create("wr");
      apb_read_seq rd = apb_read_seq::type_id::create("rd");
      phase.raise_objection(this, "bounded APB example");
      wr.start(host.sequencer);
      check_result(wr.last_item);
      rd.start(host.sequencer);
      check_result(rd.last_item);
      @(host_cfg.vif.mon_cb);
      if (observer.monitor.completed != 2 || mon_cfg.outstanding != 0 ||
          !observations.is_empty() || observer.monitor.framing_errors != 0)
        `uvm_error("APB_VIP_EXAMPLE", "Expected two complete transfers and no residue")
      phase.drop_objection(this, "bounded APB example");
    endtask
  endclass
endpackage
