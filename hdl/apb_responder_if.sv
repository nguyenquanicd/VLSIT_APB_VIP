// SPDX-License-Identifier: Apache-2.0
package apb_responder_pkg;
  timeunit 1ns; timeprecision 1ps;
  class packet;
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

interface apb_responder_if #(parameter int AW=32, DW=32, UW=8) (
  input logic clk,rst_n,
  input logic psel,penable,pwrite,pwakeup,
  input logic [AW-1:0] paddr, input logic [DW-1:0] pwdata,
  input logic [DW/8-1:0] pstrb, input logic [2:0] pprot,
  input logic [UW-1:0] pauser,pwuser,
  output logic pready,pslverr,output logic [DW-1:0] prdata,
  output logic [UW-1:0] pruser,pbuser
);
  timeunit 1ns; timeprecision 1ps;
  import apb_responder_pkg::*;
  mailbox #(packet) requests=new();
  mailbox #(packet) replies=new();
  bit blocking_reply=0;
  bit running=0;
  int unsigned reset_epoch=0;
  task automatic next_reply(output packet p);
    if(blocking_reply) replies.get(p);
    else if(!replies.try_get(p)) p=new();
  endtask

  initial if(!(DW inside {8,16,32}) || AW<1 || AW>32 || UW<1) $fatal(1,"Invalid APB widths");

  task automatic idle();
    pready=0; pslverr=0; prdata=0; pruser=0; pbuser=0;
  endtask

  task automatic respond();
    packet q,r;
    do @(posedge clk); while(psel!==1 || penable!==0);
    q=new(); q.address=paddr; q.write=pwrite; q.meta={pwakeup,pprot};
    q.data.push_back(pwdata); q.mask.push_back(pstrb); 
    for(int j=0;j<UW;j+=32) begin
      q.side.push_back(pauser>>j); q.side.push_back(pwuser>>j);
    end
    requests.put(q); next_reply(r);
    repeat(r.delay_cycles) @(posedge clk);
    @(negedge clk); pready=1; pslverr=r.code[0]; prdata=r.word(0);
    pruser=0; pbuser=0;
    for(int j=0;j<UW;j+=32) begin
      pruser|=UW'(r.aux(2*(j/32)))<<j;
      pbuser|=UW'(r.aux(2*(j/32)+1))<<j;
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
    end
  endtask
endinterface
