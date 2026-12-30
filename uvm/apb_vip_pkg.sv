/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Package of the apb VIP: the only package a user imports (VAPI-01). Compile
 *                after uvm_pkg, vlsit_vip_base_pkg, and the hdl/ files. VIP version 0.1.0.
 */

`timescale 1ns/1ps

`include "uvm_macros.svh"
`include "apb_defines.svh"

package apb_vip_pkg;

  import uvm_pkg::*;
  import vlsit_vip_base_pkg::*;
  import apb_chk_pkg::*;

  // spec_rev and semantic version of this VIP (VAPI-04).
  localparam string APB_VIP_SPEC_REV_STR = `APB_VIP_SPEC_REV;
  localparam string APB_VIP_VERSION = "0.1.0";

  // Virtual interface type bound to the width macros (VIFC-08).
  typedef virtual apb_if #(.PARA_ADDR_WIDTH(`APB_VIP_ADDR_WIDTH), .PARA_DATA_WIDTH(`APB_VIP_DATA_WIDTH)) apb_vif_t;

  `include "apb_cfg.svh"
  `include "apb_item.svh"

  // The sequencer needs no protocol code: a typedef of the base sequencer (VFIL-01).
  typedef vlsit_vip_sequencer_base #(apb_item, apb_cfg) apb_sequencer;

  `include "apb_monitor.svh"
  `include "apb_txn_checker.svh"
  `include "apb_coverage.svh"
  `include "apb_driver_host.svh"
  `include "apb_driver_device.svh"
  `include "apb_agent.svh"
  `include "apb_seq_list.svh"

  `include "apb_access_list_seq.svh"
  `include "apb_responder.svh"

  // The driver completes the original request in place.
  class apb_reg_adapter extends uvm_reg_adapter;
    `uvm_object_utils(apb_reg_adapter)
    typedef apb_item item_t;
    bit [2:0] protection;
    function new(string name="apb_reg_adapter");
      super.new(name);
      supports_byte_enable=1;
      provides_responses=0;
    endfunction
    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
      item_t q;
      q=item_t::type_id::create("reg_access");
      if((rw.addr >> $bits(q.addr))!=0 || rw.n_bits>$bits(q.wdata)) begin
        `uvm_fatal("APB_RAL","Register map operation exceeds APB geometry")
        return null;
      end
      q.addr=rw.addr; q.write=rw.kind inside {UVM_WRITE,UVM_BURST_WRITE};
      q.wdata=q.write?rw.data:'0;
      q.strb=q.write?rw.byte_en:'0;
      q.prot=protection; q.gap_cycles=0; q.wait_cycles=0;
      return q;
    endfunction
    virtual function void bus2reg(uvm_sequence_item bus_item,ref uvm_reg_bus_op rw);
      item_t q;
      rw.status=UVM_NOT_OK;
      if(!$cast(q,bus_item) || q==null) begin
        `uvm_error("APB_RAL","Unexpected APB transaction type")
        return;
      end
      rw.kind=q.write?UVM_WRITE:UVM_READ;
      rw.addr=q.addr; rw.data=q.write?q.wdata:q.rdata;
      rw.n_bits=$bits(q.wdata);
      rw.byte_en='0;
      for(int i=0;i<$bits(q.strb);i++) rw.byte_en[i]=q.write?q.strb[i]:1'b1;
      if(q.malformed || q.status!=VIP_STATUS_OK || q.slverr!==0 || $isunknown({q.write,q.addr,q.strb})) return;
      rw.status=UVM_IS_OK;
      for(int i=0;i<$bits(q.strb);i++)
        if(rw.byte_en[i] && $isunknown(q.write?q.wdata[8*i+:8]:q.rdata[8*i+:8]))
          rw.status=UVM_HAS_X;
    endfunction
  endclass
endpackage
