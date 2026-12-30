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
  function automatic logic [(UW+7)/8-1:0] parity(input logic [UW-1:0] v);
    logic [8*((UW+7)/8)-1:0] padded;
    padded=v;
    for(int i=0;i<(UW+7)/8;i++) parity[i]=~^padded[8*i+:8];
  endfunction
  logic [8*((AW+7)/8)-1:0] addr_pad;
  assign addr_pad=paddr;
  wire [(AW+7)/8-1:0] paddrchk;
  for(genvar k=0;k<(AW+7)/8;k++) assign paddrchk[k]=~^addr_pad[8*k+:8];
  wire pctrlchk=~^{pprot,pwrite,pnse};
  wire pselchk=!psel, penablechk=!penable, pwakeupchk=!pwakeup;
  wire [DW/8-1:0] pwdatachk,prdatachk;
  for(genvar k=0;k<DW/8;k++) begin
    assign pwdatachk[k]=~^pwdata[8*k+:8];
    assign prdatachk[k]=~^prdata[8*k+:8];
  end
  wire pstrbchk=~^pstrb, preadychk=!pready, pslverrchk=!pslverr;
  wire [(UW+7)/8-1:0] pauserchk=parity(pauser),pwuserchk=parity(pwuser);
  wire [(UW+7)/8-1:0] pruserchk=parity(pruser),pbuserchk=parity(pbuser);
  initial if(AW<1 || AW>32 || !(DW inside {8,16,32}) || UW<1)
    $fatal(1,"APB width");
  clocking monitor_cb @(posedge pclk);
    default input #1step;
    input presetn,psel,penable,pready,pwrite,paddr,pwdata,pstrb,pnse,pprot;
    input pauser,pwuser,pruser,pbuser,prdata,pslverr,pwakeup;
  endclocking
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
typedef struct packed {
    logic [AW-1:0] addr;
    logic [DW-1:0] data;
    logic [DW/8-1:0] mask;
    logic [UW-1:0] auser,wuser;
    logic [3:0] protection;
    logic wr;
  } request_t;
  typedef struct packed {
    logic [DW-1:0] data;
    logic [UW-1:0] ruser,buser;
    logic error;
    int unsigned waits;
  } response_t;
  mailbox #(request_t) captured=new();
  mailbox #(response_t) pending=new();
  // Optional clocked startup for target(). Either select or wake keeps
  // the target awake. Credits saturate, including while a reply is pending.
  int unsigned startup_cycles=0;
  int unsigned awake_samples=0;
  always @(posedge pclk or negedge presetn) begin
    if(presetn!==1 || (pwakeup!==1 && psel!==1)) awake_samples<=0;
    else if(awake_samples<startup_cycles) awake_samples<=awake_samples+1;
  end
  task automatic target();
    forever begin
      pready=0; pslverr=0; prdata=0; pruser=0; pbuser=0;
      wait(presetn===1);
      fork begin
        fork
          forever begin
            response_t r;
            request_t q;
            do @(posedge pclk); while(psel!==1 || penable!==0);
            q={paddr,pwdata,pstrb,pauser,pwuser,pnse,pprot,pwrite};
            captured.put(q); pending.get(r);
            @(negedge pclk);
            repeat(r.waits) @(negedge pclk);
            while(awake_samples<startup_cycles) @(negedge pclk);
            {prdata,pruser,pbuser,pslverr}={r.data,r.ruser,r.buser,r.error}; pready=1;
            do @(posedge pclk); while(psel!==1 || penable!==1);
            @(negedge pclk); pready=0; pslverr=0;
          end
          wait(presetn!==1);
        join_any
        disable fork;
      end join
      begin
        request_t q; response_t r;
        while(captured.try_get(q)) begin end
        while(pending.try_get(r)) begin end
      end
    end
  endtask
endinterface
