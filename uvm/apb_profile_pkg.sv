// SPDX-License-Identifier: Apache-2.0
package apb_profile_pkg;
  timeunit 1ns; timeprecision 1ps;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class transfer_item #(int AW=32,DW=32,UW=8) extends uvm_sequence_item;
    typedef transfer_item #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)

    rand bit write;
    rand logic [AW-1:0] address;
    rand logic [DW-1:0] data;
    rand logic [DW/8-1:0] strobes;
    rand logic [3:0] protection;
    rand logic [UW-1:0] request_user,write_user;
    logic [DW-1:0] read_data;
    logic [UW-1:0] read_user,response_user;
    constraint read_mask { !write -> strobes==0; }

    int status;
    function new(string name="transfer_item");
      super.new(name);
    endfunction
  endclass

  class source_driver #(int AW=32,DW=32,UW=8) extends uvm_driver #(transfer_item #(AW,DW,UW));
    typedef source_driver #(AW,DW,UW) self_t;
    `uvm_component_param_utils(self_t)
    typedef virtual apb5_link_if #(AW,DW,UW) vif_t;
    vif_t bus;
    int unsigned watchdog=100000;
    function new(string name,uvm_component parent);
      super.new(name,parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db #(vif_t)::get(this,"","vif",bus))
        `uvm_fatal("PROFILE","Missing typed source interface")
      void'(uvm_config_db #(int unsigned)::get(this,"","watchdog",watchdog));
    endfunction
    task run_phase(uvm_phase phase);
      bit done;
      bus.idle();
      forever begin
        seq_item_port.get_next_item(req);
        done=0;
        fork
          begin
            bus.access(req.write,req.address,req.data,req.strobes,req.protection,
              req.request_user,req.write_user,req.read_data,req.read_user,req.response_user,req.status);
            done=1;
          end
          repeat(watchdog) @(posedge bus.pclk);
        join_any
        disable fork;
        if(!done) begin req.status=4; bus.idle(); end
        seq_item_port.item_done();
      end
    endtask
  endclass

  class source_agent #(int AW=32,DW=32,UW=8) extends uvm_agent;
    typedef source_agent #(AW,DW,UW) self_t;
    `uvm_component_param_utils(self_t)
    typedef uvm_sequencer #(transfer_item #(AW,DW,UW)) sequencer_t;
    typedef source_driver #(AW,DW,UW) driver_t;
    sequencer_t sequencer;
    driver_t driver;
    function new(string name,uvm_component parent);
      super.new(name,parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(get_is_active()==UVM_ACTIVE) begin
        sequencer=sequencer_t::type_id::create("sequencer",this);
        driver=driver_t::type_id::create("driver",this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if(driver!=null) driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass
endpackage
