// SPDX-License-Identifier: Apache-2.0
package apb_responder_pkg;
  timeunit 1ns; timeprecision 1ps;
  class packet;
    longint unsigned ticket;
    int unsigned epoch;
    bit needs_reply;
    bit [63:0] address;
    bit [31:0] id,meta,code;
    bit write;
    int unsigned delay_cycles,count;
    logic [31:0] data[$],mask[$],side[$];
    function logic [31:0] word(int unsigned i);
      return i<data.size()?data[i]:0;
    endfunction
    function logic [31:0] strobe(int unsigned i);
      return i<mask.size()?mask[i]:'1;
    endfunction
    function logic [31:0] aux(int unsigned i);
      return i<side.size()?side[i]:0;
    endfunction
  endclass
endpackage

interface apb_responder_if #(parameter int AW=32, DW=32, UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW) (
  input logic clk,rst_n,
  input logic psel,penable,pwrite,pwakeup,
  input logic [AW-1:0] paddr, input logic [DW-1:0] pwdata,
  input logic [DW/8-1:0] pstrb, input logic [2:0] pprot,
  input logic [(AUW>0?AUW:1)-1:0] pauser, input logic [(WUW>0?WUW:1)-1:0] pwuser,
  output logic pready,pslverr,output logic [DW-1:0] prdata,
  output logic [(RUW>0?RUW:1)-1:0] pruser, output logic [(BUW>0?BUW:1)-1:0] pbuser
);
  timeunit 1ns; timeprecision 1ps;
  import apb_responder_pkg::*;
  mailbox #(packet) requests=new();
  mailbox #(packet) replies=new();
  bit blocking_reply=0;
  bit running=0;
  bit require_wakeup=0;
  int unsigned startup_cycles=0;
  int unsigned awake_samples=0;
  wire startup_active=pwakeup===1 || (!require_wakeup && psel===1);
  wire startup_ready=awake_samples>=startup_cycles && (!require_wakeup || awake_samples!=0);
  always @(posedge clk or negedge rst_n) begin
    if(rst_n!==1 || !startup_active) awake_samples<=0;
    else if(!startup_ready) awake_samples<=awake_samples+1;
  end
  bit flush_on_reset=0;
  int unsigned reset_epoch=0;
  bit ticket_mode=0;
  event answer_available;
  packet issued[longint unsigned],answers[longint unsigned];
  task automatic next_reply(output packet p);
    if(blocking_reply) replies.get(p);
    else if(!replies.try_get(p)) p=new();
  endtask

  initial if(!(DW inside {8,16,32}) || AW<1 || AW>32 || UW<0 || AUW<0 || WUW<0 || RUW<0 || BUW<0) $fatal(1,"Invalid APB widths");

  task automatic idle();
    pready=0; pslverr=0; prdata=0; pruser=0; pbuser=0;
  endtask

  task automatic respond();
    packet q,r;
    do @(posedge clk); while(psel!==1 || penable!==0);
    q=new(); q.address=paddr; q.write=pwrite; q.meta={pwakeup,pprot};
    q.data.push_back(pwdata); q.mask.push_back(pstrb); 
    for(int j=0;j<AUW || j<WUW;j+=32) begin
      q.side.push_back(AUW?pauser>>j:0); q.side.push_back(WUW?pwuser>>j:0);
    end
    request_reply(q,r);
    repeat(r.delay_cycles) @(posedge clk);
    @(negedge clk);
    while(!startup_ready) @(negedge clk);
    pready=1; pslverr=r.code[0]; prdata=r.word(0);
    pruser=0; pbuser=0;
    for(int j=0;j<RUW || j<BUW;j+=32) begin
      if(RUW) pruser|=$bits(pruser)'(r.aux(2*(j/32)))<<j;
      if(BUW) pbuser|=$bits(pbuser)'(r.aux(2*(j/32)+1))<<j;
    end
    do @(posedge clk); while(!(psel && penable));
    @(negedge clk); idle();
  endtask

  task automatic serve();
    if(running) $fatal(1,"Responder already active");
    running=1;
    idle();
    forever begin
      wait(rst_n===1);
      fork
        begin forever respond(); end
        wait(rst_n!==1);
      join_any
      disable fork;
      idle();
      reset_epoch++;
      issued.delete(); answers.delete();
      if(flush_on_reset) discard_queued();
    end
  endtask

  longint unsigned last_ticket=0;
  task automatic notify_request(input packet q,input bit reactive=0);
    packet snapshot;
    last_ticket++;
    q.ticket=last_ticket; q.epoch=reset_epoch;
    q.needs_reply=reactive;
    snapshot=new q;
    if(reactive) issued[q.ticket]=snapshot;
    requests.put(snapshot);
  endtask
  function automatic void discard_queued();
    packet old;
    while(requests.try_get(old)) begin end
    while(replies.try_get(old)) begin end

  endfunction

  // Accept only the actual published handle from this interface and epoch.
  function automatic bit reply_to(input packet request,response);
    packet snapshot;
    longint unsigned key;
    if(request==null || response==null || rst_n!==1 || !ticket_mode) return 0;
    key=request.ticket;
    if(!request.needs_reply || request.epoch!=reset_epoch || !issued.exists(key) ||
       issued[key]!=request || answers.exists(key)) return 0;
    snapshot=new response;
    answers[key]=snapshot;
    issued.delete(key);
    ->answer_available;

    return 1;
  endfunction

  task automatic request_reply(input packet q,output packet r);
    notify_request(q,ticket_mode);
    if(!ticket_mode) begin next_reply(r); return; end
    while(!answers.exists(q.ticket)) @answer_available;
    r=answers[q.ticket];
    answers.delete(q.ticket);
  endtask
endinterface
