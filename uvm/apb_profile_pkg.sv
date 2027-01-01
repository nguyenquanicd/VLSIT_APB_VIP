// SPDX-License-Identifier: Apache-2.0
package apb_profile_pkg;
  timeunit 1ns; timeprecision 1ps;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class transfer_item #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_sequence_item;
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)

    rand bit write;
    rand logic [AW-1:0] address;
    rand logic [DW-1:0] data;
    rand logic [DW/8-1:0] strobes;
    rand logic [3:0] protection;
    rand logic [(AUW>0?AUW:1)-1:0] request_user;
    rand logic [(WUW>0?WUW:1)-1:0] write_user;
    logic [DW-1:0] read_data;
    logic [(RUW>0?RUW:1)-1:0] read_user;
    logic [(BUW>0?BUW:1)-1:0] response_user;
    constraint absent_user {
      if(AUW==0) request_user==0;
      if(WUW==0) write_user==0;
    }
    constraint read_mask { !write -> strobes==0; }

    int status;
    int unsigned wait_cycles;
    time started,finished;
    logic wakeup;
    bit back_to_back,previous_write;
    bit malformed,aborted_by_reset;
    bit [13:0] parity_faults;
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
      back_to_back=source.back_to_back; previous_write=source.previous_write;
      malformed=source.malformed;
      parity_faults=source.parity_faults;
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
      if(response_user!==other.response_user || parity_faults!==other.parity_faults) return 0;
      if(wakeup!==other.wakeup || back_to_back!=other.back_to_back ||
         (back_to_back && previous_write!=other.previous_write)) return 0;
      return 1;
    endfunction
    virtual function string convert2string();
      return $sformatf("write=%b address=%h data=%h read_data=%h strobes=%h waits=%0d status=%0d",write,address,data,read_data,strobes,wait_cycles,status);
    endfunction
    virtual function void do_record(uvm_recorder recorder);
      super.do_record(recorder);
      recorder.record_string("transaction",convert2string());
      recorder.record_field("parity_faults",parity_faults,14,UVM_HEX);
    endfunction
    function new(string name="transfer_item");
      super.new(name);
    endfunction
  endclass


  // One sequencer grant owns the complete same-peripheral transfer train.
  class train_item #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef train_item #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) item_t;
    `uvm_object_param_utils(self_t)
    item_t beats[$];
    int unsigned lead_cycles,tail_cycles,completed;
    bit use_wakeup=1,continue_on_error;
    function new(string name="train_item");
      super.new(name);
    endfunction
    virtual function void do_copy(uvm_object rhs);
      self_t src;
      item_t q;
      if(!$cast(src,rhs) || src==null) begin
        `uvm_fatal("TRAIN","Expected a train item")
        return;
      end
      if(src==this) return;
      super.do_copy(rhs);
      lead_cycles=src.lead_cycles; tail_cycles=src.tail_cycles;
      completed=src.completed; use_wakeup=src.use_wakeup;
      continue_on_error=src.continue_on_error;
      beats.delete();
      foreach(src.beats[i]) begin
        q=null;
        if(src.beats[i]!=null) begin
          q=new("beat"); q.copy(src.beats[i]);
        end
        beats.push_back(q);
      end
    endfunction
    virtual function bit do_compare(uvm_object rhs,uvm_comparer comparer);
      self_t other;
      if(!$cast(other,rhs) || other==null) return 0;
      if(lead_cycles!=other.lead_cycles || tail_cycles!=other.tail_cycles ||
         completed!=other.completed || use_wakeup!=other.use_wakeup ||
         continue_on_error!=other.continue_on_error || status!=other.status ||
         beats.size()!=other.beats.size()) return 0;
      foreach(beats[i]) begin
        if(beats[i]==null || other.beats[i]==null) begin
          if(beats[i]!=other.beats[i]) return 0;
        end else if(!beats[i].compare(other.beats[i],comparer) ||
          beats[i].status!=other.beats[i].status ||
          beats[i].wait_cycles!=other.beats[i].wait_cycles) return 0;
      end
      return 1;
    endfunction
  endclass

  class train_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_sequence #(transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW));
    typedef train_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    train_item #(AW,DW,UW,AUW,WUW,RUW,BUW) train;
    function new(string name="train_seq");
      super.new(name); train=new();
    endfunction
    virtual task body();
      start_item(train); finish_item(train);
    endtask
  endclass

  class source_driver #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_driver #(transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW));
    typedef source_driver #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_component_param_utils(self_t)
    typedef virtual apb5_link_if #(AW,DW,UW,AUW,WUW,RUW,BUW) vif_t;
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

    typedef train_item #(AW,DW,UW,AUW,WUW,RUW,BUW) train_t;
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) beat_t;
    task drive_train(train_t tr);
      beat_t active_beat;
      train_t nested;
      bit seen[beat_t];
      tr.completed=0; tr.wait_cycles=0; tr.status=3;
      tr.aborted_by_reset=0; tr.wakeup=tr.use_wakeup;
      if(!tr.beats.size() || (!tr.use_wakeup && (tr.lead_cycles || tr.tail_cycles))) return;
      foreach(tr.beats[i]) begin
        beat_t q=tr.beats[i];
        if(q==null || $cast(nested,q)) return;
        if(seen.exists(q) || (!q.write && q.strobes!=='0)) return;
        seen[q]=1;
      end
      foreach(tr.beats[i]) begin
        beat_t q=tr.beats[i];
        q.status=5; q.started=0; q.finished=0; q.wait_cycles=0;
        q.aborted_by_reset=0; q.malformed=0;
        q.read_data='x; q.read_user='x; q.response_user='x;
      end
      tr.status=0;
      fork
        begin
          @(negedge bus.pclk);
          bus.paddr=tr.beats[0].address;
          {bus.pnse,bus.pprot}=tr.beats[0].protection;
          bus.pwakeup=tr.use_wakeup;
          repeat(tr.lead_cycles) @(negedge bus.pclk);
          foreach(tr.beats[i]) begin
            active_beat=tr.beats[i];
            active_beat.started=$time; active_beat.wakeup=tr.use_wakeup;
            active_beat.back_to_back=i!=0;
            active_beat.previous_write=i?tr.beats[i-1].write:0;
            bus.psel=1; bus.penable=0;
            bus.paddr=active_beat.address; bus.pwrite=active_beat.write;
            bus.pwdata=active_beat.data; bus.pstrb=active_beat.strobes;
            bus.pauser=AUW?active_beat.request_user:'0; bus.pwuser=WUW?active_beat.write_user:'0;
            {bus.pnse,bus.pprot}=active_beat.protection;
            @(negedge bus.pclk);
            bus.penable=1;
            forever begin
              @(bus.monitor_cb);
              if(bus.monitor_cb.presetn!==1) begin tr.status=2; break; end
              if(bus.monitor_cb.pready===1) begin
                active_beat.read_data=bus.monitor_cb.prdata;
                active_beat.read_user=RUW?bus.monitor_cb.pruser:'0;
                active_beat.response_user=BUW?bus.monitor_cb.pbuser:'0;
                active_beat.status=bus.monitor_cb.pslverr===0?0:
                                   bus.monitor_cb.pslverr===1?1:3;
                active_beat.malformed=active_beat.status==3;
                if(active_beat.status) tr.status=active_beat.status;
                tr.completed++;
                break;
              end
              active_beat.wait_cycles++; tr.wait_cycles++;
              if(watchdog && active_beat.wait_cycles>=watchdog) begin
                tr.status=4; active_beat.status=4; break;
              end
            end
            if(tr.status==2) break;
            active_beat.finished=$time; active_beat=null;
            @(negedge bus.pclk);
            if(tr.status>=3 || (tr.status==1 && !tr.continue_on_error)) break;
          end
          bus.psel=0; bus.penable=0; bus.pstrb=0;
          if(tr.status<2) repeat(tr.tail_cycles) @(negedge bus.pclk);
        end
        begin
          wait(bus.presetn!==1);
          tr.status=2;
        end
      join_any
      disable fork;
      if(bus.presetn!==1) tr.status=2;
      tr.aborted_by_reset=tr.status==2;
      if(active_beat!=null) begin
        active_beat.status=tr.status; active_beat.aborted_by_reset=tr.aborted_by_reset;
        active_beat.finished=$time;
      end
      bus.idle();
    endtask

    task run_phase(uvm_phase phase);
      bit done;
      train_t batch;
      bus.idle();
      forever begin
        seq_item_port.get_next_item(req);
        req.started=$time;
        if($cast(batch,req)) begin
          drive_train(batch);
          req.finished=$time;
          seq_item_port.item_done();
          continue;
        end
        req.wait_cycles=0; req.wakeup=1;
        req.back_to_back=0; req.previous_write=0;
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

  class transfer_monitor #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_monitor;
    typedef transfer_monitor #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_component_param_utils(self_t)
    typedef virtual apb5_link_if #(AW,DW,UW,AUW,WUW,RUW,BUW) vif_t;
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) item_t;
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
         (AUW && bus.monitor_cb.pauser!==q.request_user) || bus.monitor_cb.pstrb!==q.strobes ||
         {bus.monitor_cb.pnse,bus.monitor_cb.pprot}!==q.protection) return 1;
      if(q.write && (bus.monitor_cb.pwdata!==q.data || (WUW && bus.monitor_cb.pwuser!==q.write_user))) return 1;
      return 0;
    endfunction
    task run_phase(uvm_phase phase);
      item_t item;
      bit last_completed,last_write;
      void'(uvm_config_db #(int unsigned)::get(this,"","drain_time_ns",drain_time_ns));
      void'(uvm_config_db #(int unsigned)::get(this,"","decode_limit",decode_limit));
      if(drain_time_ns) phase.phase_done.set_drain_time(this,drain_time_ns*1ns);
      forever begin
        bit complete,adjacent;
        @(bus.monitor_cb);
        in_reset=bus.monitor_cb.presetn!==1;
        complete=0;
        adjacent=last_completed; last_completed=0;
        if(item!=null) begin
          if(!in_reset) begin
            item.parity_faults|=bus.monitor_cb.parity_faults;
            if(changed_request(item) || item.parity_faults) item.malformed=1;
          end
          if(in_reset) begin item.status=2; item.aborted_by_reset=1; complete=1; end
          else if(bus.monitor_cb.psel!==1 || bus.monitor_cb.penable!==1) begin
            item.status=3; item.malformed=1; complete=1;
          end else if(bus.monitor_cb.pready===1) begin
            last_completed=1; last_write=item.write;
            item.read_user=RUW?bus.monitor_cb.pruser:'0; item.response_user=BUW?bus.monitor_cb.pbuser:'0;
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
          item.back_to_back=adjacent; item.previous_write=adjacent && last_write;
          item.address=bus.monitor_cb.paddr; item.data=bus.monitor_cb.pwdata;
          item.write=bus.monitor_cb.pwrite; item.strobes=bus.monitor_cb.pstrb;
          item.protection={bus.monitor_cb.pnse,bus.monitor_cb.pprot};
          item.request_user=AUW?bus.monitor_cb.pauser:'0; item.write_user=WUW?bus.monitor_cb.pwuser:'0;
          item.malformed=$isunknown({bus.monitor_cb.pwrite,item.address,item.protection,item.strobes}) ||
                         (!item.write && item.strobes!='0);
          item.parity_faults=bus.monitor_cb.parity_faults;
          if(item.parity_faults) item.malformed=1;
          item.wakeup=bus.monitor_cb.pwakeup; outstanding=1; outstanding_ap.write(1);
        end
      end
    endtask
  endclass

class apb_transfer_coverage #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_subscriber #(transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW));
  typedef apb_transfer_coverage #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
  `uvm_component_param_utils(self_t)
  typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) item_t;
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
    cp_previous: coverpoint x.previous_write iff (x.back_to_back);
    by_transition: cross cp_previous,cp_write,cp_status,cp_wait_cycles,cp_wakeup;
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

  class source_agent #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_agent;
    typedef source_agent #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_component_param_utils(self_t)
    typedef uvm_sequencer #(transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW)) sequencer_t;
    typedef source_driver #(AW,DW,UW,AUW,WUW,RUW,BUW) driver_t;
    sequencer_t sequencer;
    driver_t driver;
    typedef transfer_monitor #(AW,DW,UW,AUW,WUW,RUW,BUW) monitor_t;
    monitor_t monitor;
    typedef apb_transfer_coverage #(AW,DW,UW,AUW,WUW,RUW,BUW) coverage_t;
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

  class access_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_sequence #(transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW));
    typedef access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) item_t;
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

  class read_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef read_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { !access_item.write; }
    function new(string name="read_seq");
      super.new(name);
    endfunction
  endclass

  class write_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef write_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.write; }
    function new(string name="write_seq");
      super.new(name);
    endfunction
  endclass

  class full_write_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef full_write_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.write; access_item.strobes=='1; }
    function new(string name="full_write_seq");
      super.new(name);
    endfunction
  endclass

  class one_lane_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef one_lane_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.write; $onehot(access_item.strobes); }
    function new(string name="one_lane_seq");
      super.new(name);
    endfunction
  endclass

  class boundary_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef boundary_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.address inside {0,{AW{1'b1}}-(DW/8-1)}; }
    function new(string name="boundary_seq");
      super.new(name);
    endfunction
  endclass

  class privileged_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends access_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef privileged_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    `uvm_object_param_utils(self_t)
    constraint variant { access_item.protection[0]; }
    function new(string name="privileged_seq");
      super.new(name);
    endfunction
  endclass

  // A byte range is one sequencer reservation. Each APB access has independent
  // response sidebands and is also visible through the passive monitor.
  class byte_span_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_sequence #(transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW));
    typedef byte_span_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) item_t;
    `uvm_object_param_utils(self_t)
    bit write_en;
    longint unsigned start_addr;
    logic [7:0] bytes[$];
    logic [3:0] protection='0;
    logic [(AUW>0?AUW:1)-1:0] request_user='0;
    logic [(WUW>0?WUW:1)-1:0] write_user='0;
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

  // Flatten disjoint byte ranges into one back-to-back APB train.
  class span_train_seq #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW)
      extends train_seq #(AW,DW,UW,AUW,WUW,RUW,BUW);
    typedef span_train_seq #(AW,DW,UW,AUW,WUW,RUW,BUW) self_t;
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) beat_t;
    `uvm_object_param_utils(self_t)
    logic [7:0] bytes[$];
    int unsigned offsets[$],codes[$],completed[$];
    protected int lane_of[$],beat_of[$];
    protected bit invalid_plan;
    function new(string name="span_train_seq");
      super.new(name);
      offsets.push_back(0);
    endfunction

    function bit append_rows(input bit wr,input longint unsigned address,
        input longint signed stride,input int unsigned row_bytes,
        input logic [7:0] payload[$],input bit enabled[$],
        input logic [3:0] protection='0,
        input logic [(AUW>0?AUW:1)-1:0] request_user='0,
        input logic [(WUW>0?WUW:1)-1:0] write_user='0);
      bit signed [96:0] cursor,delta;
      if(invalid_plan || !row_bytes || !payload.size() || payload.size()%row_bytes ||
         (enabled.size() && (!wr || enabled.size()!=payload.size())) ||
         64'(bytes.size())+payload.size()>=32'h7fffffff) begin
        invalid_plan=1; return 0;
      end
      cursor=address; delta=stride;
      for(int i=0;i<payload.size();i+=row_bytes) begin
        if(cursor<0 || cursor+97'(row_bytes)>(97'd1<<AW)) begin
          invalid_plan=1; return 0;
        end
        cursor+=delta;
      end
      cursor=address;
      for(int i=0;i<payload.size();i+=row_bytes) begin
        bit mask[$];
        if(enabled.size()) mask=enabled[i:i+row_bytes-1];
        if(!append_span(wr,cursor[63:0],payload[i:i+row_bytes-1],mask,
                        protection,request_user,write_user)) return 0;
        cursor+=delta;
      end
      return 1;
    endfunction

    function bit append_span(input bit wr,input longint unsigned address,
        input logic [7:0] payload[$],input bit enabled[$],
        input logic [3:0] protection='0,
        input logic [(AUW>0?AUW:1)-1:0] request_user='0,
        input logic [(WUW>0?WUW:1)-1:0] write_user='0);
      longint unsigned limit,cursor;
      int i;
      limit=64'h1<<AW;
      if(invalid_plan || !payload.size() || address>=limit || payload.size()>limit-address ||
         64'(bytes.size())+payload.size()>=32'h7fffffff ||
         (enabled.size() && (!wr || enabled.size()!=payload.size()))) begin
        invalid_plan=1; return 0;
      end
      cursor=address; i=0;
      while(i<payload.size()) begin
        beat_t q;
        int lane,n;
        lane=cursor%(DW/8); n=DW/8-lane;
        if(n>payload.size()-i) n=payload.size()-i;
        q=beat_t::type_id::create("span_access");
        q.address=cursor-lane; q.write=wr; q.protection=protection;
        q.request_user=request_user; q.write_user=wr?write_user:'0;
        q.strobes='0; q.data='0;
        for(int j=0;j<n;j++) begin
          bit use_byte;
          use_byte=!enabled.size() || enabled[i+j];
          bytes.push_back(payload[i+j]); lane_of.push_back(lane+j);
          if(use_byte) beat_of.push_back(train.beats.size());
          else beat_of.push_back(-1);
          if(wr && use_byte) begin
            q.strobes[lane+j]=1;
            q.data[8*(lane+j)+:8]=payload[i+j];
          end
        end
        if(!wr || |q.strobes) train.beats.push_back(q);
        i+=n; cursor+=n;
      end
      offsets.push_back(bytes.size());
      return 1;
    endfunction

    virtual task body();
      int span;
      completed.delete(); codes.delete(); span=0;
      repeat(offsets.size()-1) completed.push_back(0);
      foreach(beat_of[i]) codes.push_back(beat_of[i]<0?6:5);
      train.completed=0; train.status=3;
      if(invalid_plan || !bytes.size() ||
         (!train.use_wakeup && (train.lead_cycles || train.tail_cycles))) return;
      if(!train.beats.size()) begin train.status=0; return; end
      super.body();
      foreach(beat_of[i]) begin
        beat_t q;
        if(i==offsets[span+1]) span++;
        if(beat_of[i]<0) continue;
        q=train.beats[beat_of[i]];
        codes[i]=q.status;
        if(!q.status && beat_of[i]<train.completed) begin
          completed[span]++;
          if(!q.write) bytes[i]=q.read_data[8*lane_of[i]+:8];
        end
      end
    endtask
  endclass

  // The driver completes the original request in place.
  class apb5_reg_adapter #(int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) extends uvm_reg_adapter;
    `uvm_object_param_utils(apb5_reg_adapter #(AW,DW,UW,AUW,WUW,RUW,BUW))
    typedef transfer_item #(AW,DW,UW,AUW,WUW,RUW,BUW) item_t;
    bit [3:0] protection;
    bit [(AUW>0?AUW:1)-1:0] request_user;
    bit [(WUW>0?WUW:1)-1:0] write_user;
    function new(string name="apb5_reg_adapter");
      super.new(name);
      supports_byte_enable=1;
      provides_responses=0;
    endfunction
    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
      item_t q;
      q=item_t::type_id::create("reg_access");
      if((rw.addr >> $bits(q.address))!=0 || rw.n_bits>$bits(q.data)) begin
        `uvm_fatal("APB_RAL","Register map operation exceeds APB geometry")
        return null;
      end
      q.address=rw.addr; q.write=rw.kind inside {UVM_WRITE,UVM_BURST_WRITE};
      q.data=q.write?rw.data:'0;
      q.strobes=q.write?rw.byte_en:'0;
      q.protection=protection;
      q.request_user=request_user; q.write_user=write_user;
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
      rw.addr=q.address; rw.data=q.write?q.data:q.read_data;
      rw.n_bits=$bits(q.data);
      rw.byte_en='0;
      for(int i=0;i<$bits(q.strobes);i++) rw.byte_en[i]=q.write?q.strobes[i]:1'b1;
      if(q.malformed || q.status!=0 || q.aborted_by_reset || $isunknown({q.write,q.address,q.strobes})) return;
      rw.status=UVM_IS_OK;
      for(int i=0;i<$bits(q.strobes);i++)
        if(rw.byte_en[i] && $isunknown(q.write?q.data[8*i+:8]:q.read_data[8*i+:8]))
          rw.status=UVM_HAS_X;
    endfunction
  endclass
endpackage
