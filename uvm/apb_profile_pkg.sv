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
    int unsigned wait_cycles;
    time started,finished;
    logic wakeup;
    bit malformed,aborted_by_reset;
    virtual function void do_copy(uvm_object rhs);
      self_t source;
      if(!$cast(source,rhs)) begin
        `uvm_fatal("COPY","Incompatible transfer item")
        return;
      end
      super.do_copy(rhs);
      write=source.write;
      address=source.address;
      data=source.data;
      strobes=source.strobes;
      protection=source.protection;
      request_user=source.request_user;
      write_user=source.write_user;
      read_data=source.read_data;
      read_user=source.read_user;
      response_user=source.response_user;
      status=source.status;
      wait_cycles=source.wait_cycles;
      started=source.started;
      finished=source.finished;
      wakeup=source.wakeup;
      malformed=source.malformed;
      aborted_by_reset=source.aborted_by_reset;
    endfunction
    virtual function bit do_compare(uvm_object rhs,uvm_comparer comparer);
      self_t other;
      if(!$cast(other,rhs) || other==null) return 0;
      if(write!==other.write) return 0;
      if(address!==other.address) return 0;
      if(data!==other.data) return 0;
      if(strobes!==other.strobes) return 0;
      if(protection!==other.protection) return 0;
      if(request_user!==other.request_user) return 0;
      if(write_user!==other.write_user) return 0;
      if(read_data!==other.read_data) return 0;
      if(read_user!==other.read_user) return 0;
      if(response_user!==other.response_user) return 0;
      if(wakeup!==other.wakeup) return 0;
      return 1;
    endfunction
    virtual function string convert2string();
      return $sformatf("write=%b address=%h data=%h read_data=%h strobes=%h waits=%0d status=%0d",write,address,data,read_data,strobes,wait_cycles,status);
    endfunction
    virtual function void do_record(uvm_recorder recorder);
      super.do_record(recorder);
      recorder.record_string("transaction",convert2string());
    endfunction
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
        req.started=$time;
        req.wait_cycles=0; req.wakeup=1;
        req.aborted_by_reset=0;
        done=0;
        fork
          begin
            bus.access(req.write,req.address,req.data,req.strobes,req.protection,
              req.request_user,req.write_user,req.read_data,req.read_user,req.response_user,req.status);
            done=1;
          end
          repeat(watchdog) begin
            @(bus.monitor_cb);
            if(bus.monitor_cb.presetn===1 && bus.monitor_cb.psel===1 &&
               bus.monitor_cb.penable===1 && bus.monitor_cb.pready!==1) req.wait_cycles++;
          end
        join_any
        disable fork;
        if(!done) begin req.status=4; bus.idle(); end
        req.finished=$time;
        req.aborted_by_reset=req.status==2;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class transfer_monitor #(int AW=32,DW=32,UW=8) extends uvm_monitor;
    typedef transfer_monitor #(AW,DW,UW) self_t;
    `uvm_component_param_utils(self_t)
    typedef virtual apb5_link_if #(AW,DW,UW) vif_t;
    typedef transfer_item #(AW,DW,UW) item_t;
    uvm_analysis_port #(int unsigned) outstanding_ap;
    uvm_analysis_port #(item_t) observed;
    vif_t bus;
    function new(string name,uvm_component parent);
      super.new(name,parent); observed=new("observed",this); outstanding_ap=new("outstanding_ap",this);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db #(vif_t)::get(this,"","vif",bus) &&
         !uvm_config_db #(vif_t)::get(get_parent(),"driver","vif",bus))
        `uvm_fatal("PROFILE","Missing monitor interface")
    endfunction
    int unsigned outstanding,drain_time_ns=0,decode_limit=200000;
    bit in_reset=1;
    function bit changed_request(item_t q);
      if(bus.monitor_cb.pwrite!==q.write || bus.monitor_cb.paddr!==q.address ||
         bus.monitor_cb.pauser!==q.request_user || bus.monitor_cb.pstrb!==q.strobes ||
         {bus.monitor_cb.pnse,bus.monitor_cb.pprot}!==q.protection) return 1;
      if(q.write && (bus.monitor_cb.pwdata!==q.data || bus.monitor_cb.pwuser!==q.write_user)) return 1;
      return 0;
    endfunction
    task run_phase(uvm_phase phase);
      item_t item;
      void'(uvm_config_db #(int unsigned)::get(this,"","drain_time_ns",drain_time_ns));
      void'(uvm_config_db #(int unsigned)::get(this,"","decode_limit",decode_limit));
      if(drain_time_ns) phase.phase_done.set_drain_time(this,drain_time_ns*1ns);
      forever begin
        bit complete;
        @(bus.monitor_cb);
        in_reset=bus.monitor_cb.presetn!==1;
        complete=0;
        if(item!=null) begin
          if(!in_reset && changed_request(item)) item.malformed=1;
          if(in_reset) begin item.status=2; item.aborted_by_reset=1; complete=1; end
          else if(bus.monitor_cb.psel!==1 || bus.monitor_cb.penable!==1) begin
            item.status=3; item.malformed=1; complete=1;
          end else if(bus.monitor_cb.pready===1) begin
            item.read_user=bus.monitor_cb.pruser; item.response_user=bus.monitor_cb.pbuser;
            item.read_data=bus.monitor_cb.prdata; item.status=bus.monitor_cb.pslverr===0?0:1; complete=1;
          end else begin
            item.wait_cycles++;
            if(decode_limit && item.wait_cycles>=decode_limit) begin
              item.status=4; item.malformed=1; complete=1;
            end
          end
          if(complete) begin
            if(!in_reset && $isunknown(bus.monitor_cb.pslverr) && bus.monitor_cb.pready===1)
              item.malformed=1;
            if(item.malformed && item.status inside {0,1}) item.status=3;
            item.finished=$time; outstanding=0; observed.write(item); outstanding_ap.write(0);
            item=null; phase.drop_objection(this);
          end
        end
        if(!in_reset && item==null && bus.monitor_cb.psel===1 && bus.monitor_cb.penable===0) begin
          phase.raise_objection(this);
          item=item_t::type_id::create("access"); item.started=$time;
          item.address=bus.monitor_cb.paddr; item.data=bus.monitor_cb.pwdata;
          item.write=bus.monitor_cb.pwrite; item.strobes=bus.monitor_cb.pstrb;
          item.protection={bus.monitor_cb.pnse,bus.monitor_cb.pprot};
          item.request_user=bus.monitor_cb.pauser; item.write_user=bus.monitor_cb.pwuser;
          item.malformed=$isunknown({bus.monitor_cb.pwrite,item.address,item.protection,item.strobes}) ||
                         (!item.write && item.strobes!='0);
          item.wakeup=bus.monitor_cb.pwakeup; outstanding=1; outstanding_ap.write(1);
        end
      end
    endtask
  endclass

class apb_transfer_coverage #(int AW=32,DW=32,UW=8) extends uvm_subscriber #(transfer_item #(AW,DW,UW));
  typedef apb_transfer_coverage #(AW,DW,UW) self_t;
  `uvm_component_param_utils(self_t)
  typedef transfer_item #(AW,DW,UW) item_t;
  // COV-APB-OUTCOME
  covergroup outcomes with function sample(bit aborted,bit malformed);
    option.per_instance=1;
    reset_abort: coverpoint aborted;
    invalid_frame: coverpoint malformed;
  endgroup
  // COV-APB-MODES
  covergroup modes with function sample(item_t x,int unsigned n);
    option.per_instance=1;
    span: coverpoint n {
      bins zero={0}; bins single={1}; bins short_block={[2:4]};
      bins medium_block={[5:16]}; bins long_block={[17:$]};
    }
    cp_write: coverpoint x.write { option.auto_bin_max=16; }
    cp_protection: coverpoint x.protection { option.auto_bin_max=16; }
    cp_wakeup: coverpoint x.wakeup { option.auto_bin_max=16; }
    cp_status: coverpoint x.status{ bins ok={0}; bins slave_error={1}; }
    cp_wait_cycles: coverpoint x.wait_cycles{ bins none_seen={0}; bins one={1}; bins multiple={[2:$]}; }
    by_length: cross cp_write,span;
    by_protection: cross cp_write,cp_protection;
    by_wakeup: cross cp_write,cp_wakeup;
    by_status: cross cp_write,cp_status;
    by_wait_cycles: cross cp_write,cp_wait_cycles;
  endgroup
  function new(string name,uvm_component parent);
    super.new(name,parent);
    outcomes=new();
    modes=new();
  endfunction
  virtual function void write(item_t t);
    outcomes.sample(t.aborted_by_reset,t.malformed);
    if(t.aborted_by_reset || t.malformed) return;
    modes.sample(t,t.wait_cycles+1);
  endfunction
endclass

  class source_agent #(int AW=32,DW=32,UW=8) extends uvm_agent;
    typedef source_agent #(AW,DW,UW) self_t;
    `uvm_component_param_utils(self_t)
    typedef uvm_sequencer #(transfer_item #(AW,DW,UW)) sequencer_t;
    typedef source_driver #(AW,DW,UW) driver_t;
    sequencer_t sequencer;
    driver_t driver;
    typedef transfer_monitor #(AW,DW,UW) monitor_t;
    monitor_t monitor;
    typedef apb_transfer_coverage #(AW,DW,UW) coverage_t;
    coverage_t coverage;
    bit en_cov=1;
    function new(string name,uvm_component parent);
      super.new(name,parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      monitor=monitor_t::type_id::create("monitor",this);
      void'(uvm_config_db #(bit)::get(this,"","en_cov",en_cov));
      if(en_cov) coverage=coverage_t::type_id::create("coverage",this);
      if(get_is_active()==UVM_ACTIVE) begin
        sequencer=sequencer_t::type_id::create("sequencer",this);
        driver=driver_t::type_id::create("driver",this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if(coverage!=null) monitor.observed.connect(coverage.analysis_export);
      if(driver!=null) driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass

  class access_seq #(int AW=32,DW=32,UW=8) extends uvm_sequence #(transfer_item #(AW,DW,UW));
    typedef access_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    typedef transfer_item #(AW,DW,UW) item_t;
    rand item_t access_item;
    item_t last_item;
    bit prepared;
    constraint aligned { access_item.address%(DW/8)==0; }
    function new(string name="access_seq");
      super.new(name);
      access_item=item_t::type_id::create("access_item");
    endfunction
    function void post_randomize();
      prepared=1;
    endfunction
    virtual task body();
      if(!prepared) begin
        if(!this.randomize()) `uvm_fatal("APB_SEQ","Inconsistent access constraints")
      end
      prepared=0;
      last_item=item_t::type_id::create("access");
      start_item(last_item);
      last_item.copy(access_item);
      finish_item(last_item);
    endtask
  endclass

  class read_seq #(int AW=32,DW=32,UW=8) extends access_seq #(AW,DW,UW);
    typedef read_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { !access_item.write; }
    function new(string name="read_seq");
      super.new(name);
    endfunction
  endclass

  class write_seq #(int AW=32,DW=32,UW=8) extends access_seq #(AW,DW,UW);
    typedef write_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.write; }
    function new(string name="write_seq");
      super.new(name);
    endfunction
  endclass

  class full_write_seq #(int AW=32,DW=32,UW=8) extends access_seq #(AW,DW,UW);
    typedef full_write_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.write; access_item.strobes=='1; }
    function new(string name="full_write_seq");
      super.new(name);
    endfunction
  endclass

  class one_lane_seq #(int AW=32,DW=32,UW=8) extends access_seq #(AW,DW,UW);
    typedef one_lane_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.write; $onehot(access_item.strobes); }
    function new(string name="one_lane_seq");
      super.new(name);
    endfunction
  endclass

  class boundary_seq #(int AW=32,DW=32,UW=8) extends access_seq #(AW,DW,UW);
    typedef boundary_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.address inside {0,{AW{1'b1}}-(DW/8-1)}; }
    function new(string name="boundary_seq");
      super.new(name);
    endfunction
  endclass

  class privileged_seq #(int AW=32,DW=32,UW=8) extends access_seq #(AW,DW,UW);
    typedef privileged_seq #(AW,DW,UW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.protection[0]; }
    function new(string name="privileged_seq");
      super.new(name);
    endfunction
  endclass

  // A byte range is one sequencer reservation. Each APB access has independent
  // response sidebands and is also visible through the passive monitor.
  class byte_span_seq #(int AW=32,DW=32,UW=8) extends uvm_sequence #(transfer_item #(AW,DW,UW));
    typedef byte_span_seq #(AW,DW,UW) self_t;
    typedef transfer_item #(AW,DW,UW) item_t;
    `uvm_object_param_utils(self_t)
    bit write_en;
    longint unsigned start_addr;
    logic [7:0] bytes[$];
    logic [3:0] protection='0;
    logic [UW-1:0] request_user='0,write_user='0;
    item_t accesses[$];
    int unsigned completed,status;
    function new(string name="byte_span_seq");
      super.new(name);
    endfunction
    virtual task body();
      longint unsigned cursor,limit;
      int lane,n;
      item_t q;
      accesses.delete(); completed=0; status=3;
      cursor=start_addr; limit=64'h1<<AW;
      if(!bytes.size() || cursor>=limit || bytes.size()>limit-cursor) return;
      lock();
      while(completed<bytes.size()) begin
        lane=cursor%(DW/8);
        n=DW/8-lane;
        if(n>bytes.size()-completed) n=bytes.size()-completed;
        q=item_t::type_id::create("byte_access");
        start_item(q);
        q.address=cursor-lane; q.write=write_en; q.protection=protection;
        q.request_user=request_user; q.write_user=write_user;
        q.data='0; q.strobes='0;
        if(write_en) for(int i=0;i<n;i++) begin
          q.data[8*(lane+i)+:8]=bytes[completed+i]; q.strobes[lane+i]=1;
        end
        finish_item(q);
        accesses.push_back(q); status=q.status;
        if(status) break;
        if(!write_en) for(int i=0;i<n;i++) bytes[completed+i]=q.read_data[8*(lane+i)+:8];
        completed+=n; cursor+=n;
      end
      unlock();
    endtask
  endclass
endpackage
