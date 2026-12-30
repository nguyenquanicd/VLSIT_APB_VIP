// SPDX-License-Identifier: Apache-2.0

// Use one parity interface per bus segment. Sideband bits are grouped in bytes.
interface apb5_link_if #(parameter int AW=32,DW=32,UW=8)(input logic pclk,presetn);
  timeunit 1ns; timeprecision 1ps;
  logic [AW-1:0] paddr;
  logic [DW-1:0] pwdata,prdata;
  logic [DW/8-1:0] pstrb;
  logic [UW-1:0] pauser,pwuser,pruser,pbuser;
  logic psel,penable,pwrite,pready,pslverr,pwakeup,pnse;
  logic [2:0] pprot;
  function automatic logic [3:0] parity(input logic [31:0] v);
    for(int i=0;i<4;i++) parity[i]=~^v[8*i+:8];
  endfunction
  wire [(AW+7)/8-1:0] paddrchk=parity(paddr);
  wire pctrlchk=~^{pprot,pwrite,pnse};
  wire pselchk=!psel, penablechk=!penable, pwakeupchk=!pwakeup;
  wire [DW/8-1:0] pwdatachk=parity(pwdata),prdatachk=parity(prdata);
  wire pstrbchk=~^pstrb, preadychk=!pready, pslverrchk=!pslverr;
  wire [(UW+7)/8-1:0] pauserchk=parity(pauser),pwuserchk=parity(pwuser);
  wire [(UW+7)/8-1:0] pruserchk=parity(pruser),pbuserchk=parity(pbuser);
  initial if(AW<1 || AW>32 || !(DW inside {8,16,32}) || UW<1 || UW>32)
    $fatal(1,"APB width");
  task automatic idle();
    psel=0; penable=0; pwakeup=0; pstrb=0; pwrite=0; paddr=0;
    pwdata=0; pauser=0; pwuser=0; pprot=0; pnse=0;
  endtask
  task automatic access(input bit wr,input logic [AW-1:0] address,
    input logic [DW-1:0] payload,input logic [DW/8-1:0] strobes,
    input logic [3:0] protection,input logic [UW-1:0] request_user,write_user,
    output logic [DW-1:0] value,output logic [UW-1:0] read_user,resp_user,
    output int status);
    status=2;
    @(negedge pclk); if(!presetn) begin idle(); return; end
    pwakeup=1; paddr=address; pwrite=wr; pwdata=payload; pstrb=wr?strobes:0;
    {pnse,pprot}=protection; pauser=request_user; pwuser=write_user; psel=1; penable=0;
    @(negedge pclk); if(!presetn) begin idle(); return; end
    penable=1;
    do @(posedge pclk); while(presetn===1 && pready!==1);
    if(presetn===1) begin
      status=pslverr===0?0:1; value=prdata; read_user=pruser; resp_user=pbuser;
    end
    @(negedge pclk); idle();
  endtask
  task automatic access_bytes(input bit wr,input longint unsigned address,
      inout logic [7:0] bytes[$],output int status);
    int i,n,lane; logic [DW-1:0] d,v; logic [DW/8-1:0] m;
    logic [UW-1:0] u,b;
    status=0; i=0;
    if(address>=(64'h1<<AW) || bytes.size()>(64'h1<<AW)-address) begin status=3; return; end
    while(i<bytes.size()) begin
      lane=(address+i)%(DW/8); d=0; m=0;
      for(n=0;n+lane<DW/8 && i+n<bytes.size();n++) begin
        d[8*(n+lane)+:8]=bytes[i+n]; m[n+lane]=1;
      end
      access(wr,address+i-lane,d,m,0,0,0,v,u,b,status);
      if(status) return;
      if(!wr) for(int j=0;j<n;j++) bytes[i+j]=v[8*(j+lane)+:8];
      i+=n;
    end
  endtask
endinterface
