// SPDX-License-Identifier: Apache-2.0

// Use one parity interface per bus segment. Sideband bits are grouped in bytes.
interface apb5_link_if #(parameter int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW)(input logic pclk,presetn);
  timeunit 1ns; timeprecision 1ps;
  logic [AW-1:0] paddr;
  logic [DW-1:0] pwdata,prdata;
  logic [DW/8-1:0] pstrb;
  logic [(AUW>0?AUW:1)-1:0] pauser;
  logic [(WUW>0?WUW:1)-1:0] pwuser;
  logic [(RUW>0?RUW:1)-1:0] pruser;
  logic [(BUW>0?BUW:1)-1:0] pbuser;
  logic psel,penable,pwrite,pready,pslverr,pwakeup,pnse;
  logic [2:0] pprot;
  // Compatibility helper for callers using the original uniform UW.
  localparam int LEGACY_W=UW>0?UW:1;
  function automatic logic [(LEGACY_W+7)/8-1:0] parity(input logic [LEGACY_W-1:0] v);
    logic [8*((LEGACY_W+7)/8)-1:0] padded;
    padded=v;
    for(int i=0;i<(LEGACY_W+7)/8;i++) parity[i]=UW?~^padded[8*i+:8]:1'b0;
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
  wire [(((AUW>0?AUW:1)+7)/8)-1:0] pauserchk;
  wire [8*(((AUW>0?AUW:1)+7)/8)-1:0] pauser_pad=AUW?pauser:'0;
  for(genvar i=0;i<(((AUW>0?AUW:1)+7)/8);i++)
    assign pauserchk[i]=AUW?~^pauser_pad[8*i+:8]:1'b0;
  wire [(((WUW>0?WUW:1)+7)/8)-1:0] pwuserchk;
  wire [8*(((WUW>0?WUW:1)+7)/8)-1:0] pwuser_pad=WUW?pwuser:'0;
  for(genvar i=0;i<(((WUW>0?WUW:1)+7)/8);i++)
    assign pwuserchk[i]=WUW?~^pwuser_pad[8*i+:8]:1'b0;
  wire [(((RUW>0?RUW:1)+7)/8)-1:0] pruserchk;
  wire [8*(((RUW>0?RUW:1)+7)/8)-1:0] pruser_pad=RUW?pruser:'0;
  for(genvar i=0;i<(((RUW>0?RUW:1)+7)/8);i++)
    assign pruserchk[i]=RUW?~^pruser_pad[8*i+:8]:1'b0;
  wire [(((BUW>0?BUW:1)+7)/8)-1:0] pbuserchk;
  wire [8*(((BUW>0?BUW:1)+7)/8)-1:0] pbuser_pad=BUW?pbuser:'0;
  for(genvar i=0;i<(((BUW>0?BUW:1)+7)/8);i++)
    assign pbuserchk[i]=BUW?~^pbuser_pad[8*i+:8]:1'b0;
  // Compare independently received CHK pins with local recomputation.
  // Each enable selects the corresponding fault bit below.
  bit [13:0] parity_check_enable='0;
  wire [((AW+7)/8>0?((AW+7)/8):1)-1:0] rx_paddrchk;
  wire rx_pctrlchk;
  wire rx_pselchk;
  wire rx_penablechk;
  wire [(DW/8>0?(DW/8):1)-1:0] rx_pwdatachk;
  wire rx_pstrbchk;
  wire rx_pwakeupchk;
  wire [((AUW+7)/8>0?((AUW+7)/8):1)-1:0] rx_pauserchk;
  wire [((WUW+7)/8>0?((WUW+7)/8):1)-1:0] rx_pwuserchk;
  wire rx_preadychk;
  wire [(DW/8>0?(DW/8):1)-1:0] rx_prdatachk;
  wire rx_pslverrchk;
  wire [((RUW+7)/8>0?((RUW+7)/8):1)-1:0] rx_pruserchk;
  wire [((BUW+7)/8>0?((BUW+7)/8):1)-1:0] rx_pbuserchk;
  bit [13:0] parity_faults;
  always_comb begin
    parity_faults[0]=presetn===1 && parity_check_enable[0] && (psel===1) &&
      ($isunknown(rx_paddrchk) || rx_paddrchk!==paddrchk);
    parity_faults[1]=presetn===1 && parity_check_enable[1] && (psel===1) &&
      ($isunknown(rx_pctrlchk) || rx_pctrlchk!==pctrlchk);
    parity_faults[2]=presetn===1 && parity_check_enable[2] && (1) &&
      ($isunknown(rx_pselchk) || rx_pselchk!==pselchk);
    parity_faults[3]=presetn===1 && parity_check_enable[3] && (psel===1) &&
      ($isunknown(rx_penablechk) || rx_penablechk!==penablechk);
    parity_faults[4]=presetn===1 && parity_check_enable[4] && (psel===1 && pwrite===1) &&
      ($isunknown(rx_pwdatachk) || rx_pwdatachk!==pwdatachk);
    parity_faults[5]=presetn===1 && parity_check_enable[5] && (psel===1 && pwrite===1) &&
      ($isunknown(rx_pstrbchk) || rx_pstrbchk!==pstrbchk);
    parity_faults[6]=presetn===1 && parity_check_enable[6] && (1) &&
      ($isunknown(rx_pwakeupchk) || rx_pwakeupchk!==pwakeupchk);
    parity_faults[7]=presetn===1 && parity_check_enable[7] && (AUW>0 && psel===1) &&
      ($isunknown(rx_pauserchk) || rx_pauserchk!==pauserchk);
    parity_faults[8]=presetn===1 && parity_check_enable[8] && (WUW>0 && psel===1 && pwrite===1) &&
      ($isunknown(rx_pwuserchk) || rx_pwuserchk!==pwuserchk);
    parity_faults[9]=presetn===1 && parity_check_enable[9] && (psel===1 && penable===1) &&
      ($isunknown(rx_preadychk) || rx_preadychk!==preadychk);
    parity_faults[10]=presetn===1 && parity_check_enable[10] && (psel===1 && penable===1 && pready===1 && pwrite===0) &&
      ($isunknown(rx_prdatachk) || rx_prdatachk!==prdatachk);
    parity_faults[11]=presetn===1 && parity_check_enable[11] && (psel===1 && penable===1 && pready===1) &&
      ($isunknown(rx_pslverrchk) || rx_pslverrchk!==pslverrchk);
    parity_faults[12]=presetn===1 && parity_check_enable[12] && (RUW>0 && psel===1 && penable===1 && pready===1 && pwrite===0) &&
      ($isunknown(rx_pruserchk) || rx_pruserchk!==pruserchk);
    parity_faults[13]=presetn===1 && parity_check_enable[13] && (BUW>0 && psel===1 && penable===1 && pready===1) &&
      ($isunknown(rx_pbuserchk) || rx_pbuserchk!==pbuserchk);
  end

  initial if(AW<1 || AW>32 || !(DW inside {8,16,32}) || UW<0 || AUW<0 || WUW<0 || RUW<0 || BUW<0)
    $fatal(1,"APB width");
  clocking monitor_cb @(posedge pclk);
    default input #1step;
    input presetn,psel,penable,pready,pwrite,paddr,pwdata,pstrb,pnse,pprot;
    input pauser,pwuser,pruser,pbuser,prdata,pslverr,pwakeup;
    input parity_faults;
  endclocking
  task automatic idle();
    psel=0; penable=0; pwakeup=0; pstrb=0; pwrite=0; paddr=0;
    pwdata=0; pauser=0; pwuser=0; pprot=0; pnse=0;
  endtask
  int unsigned wake_lead_cycles=0,wake_tail_cycles=0;

  task automatic access(input bit wr,input logic [AW-1:0] address,
    input logic [DW-1:0] payload,input logic [DW/8-1:0] strobes,
    input logic [3:0] protection,input logic [(AUW>0?AUW:1)-1:0] request_user, input logic [(WUW>0?WUW:1)-1:0] write_user,
    output logic [DW-1:0] value,output logic [(RUW>0?RUW:1)-1:0] read_user, output logic [(BUW>0?BUW:1)-1:0] resp_user,
    output int status);
    status=2;
    @(negedge pclk); if(presetn!==1) begin idle(); return; end
    paddr=address; {pnse,pprot}=protection; pwakeup=1;
    psel=0; penable=0;
    repeat(wake_lead_cycles) begin
      @(negedge pclk); if(presetn!==1) begin idle(); return; end
    end
    pwrite=wr; pwdata=payload; pstrb=wr?strobes:0;
    pauser=AUW?request_user:'0; pwuser=WUW?write_user:'0; psel=1;
    @(negedge pclk); if(presetn!==1) begin idle(); return; end
    penable=1;
    do @(posedge pclk); while(presetn===1 && pready!==1);
    if(presetn===1) begin
      status=pslverr===0?0:1; value=prdata; read_user=RUW?pruser:'0; resp_user=BUW?pbuser:'0;
    end
    @(negedge pclk);
    psel=0; penable=0; pstrb=0;
    if(status!=2 && presetn===1) repeat(wake_tail_cycles) begin
      @(negedge pclk);
      if(presetn!==1) begin status=2; break; end
    end
    idle();
  endtask
  task automatic access_bytes(input bit wr,input longint unsigned address,
      inout logic [7:0] bytes[$],output int status);
    int i,n,lane; logic [DW-1:0] d,v; logic [DW/8-1:0] m;
    logic [(RUW>0?RUW:1)-1:0] u; logic [(BUW>0?BUW:1)-1:0] b;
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
    logic [(AUW>0?AUW:1)-1:0] auser; logic [(WUW>0?WUW:1)-1:0] wuser;
    logic [3:0] protection;
    logic wr;
  } request_t;
  typedef struct packed {
    logic [DW-1:0] data;
    logic [(RUW>0?RUW:1)-1:0] ruser; logic [(BUW>0?BUW:1)-1:0] buser;
    logic error;
    int unsigned waits;
  } response_t;
  mailbox #(request_t) captured=new();
  mailbox #(response_t) pending=new();

  typedef struct packed {
    longint unsigned ticket;
    request_t request;
  } external_request_t;
  mailbox #(external_request_t) external_requests=new();
  longint unsigned next_external_ticket=1,active_external_ticket=0;
  bit external_reply_valid=0;
  response_t external_response;

  function automatic bit reply_region(input longint unsigned ticket,input response_t response);
    if(presetn!==1 || $isunknown(ticket) || ticket==0 ||
       ticket!==active_external_ticket || external_reply_valid) return 0;
    external_response=response;
    external_reply_valid=1;
    return 1;
  endfunction
  // Wake qualification runs in parallel with the response policy.
  bit require_wakeup=0;
  int unsigned startup_cycles=0;
  int unsigned awake_samples=0;
  wire startup_active=pwakeup===1 || (!require_wakeup && psel===1);
  wire startup_ready=awake_samples>=startup_cycles && (!require_wakeup || awake_samples!=0);
  always @(posedge pclk or negedge presetn) begin
    if(presetn!==1 || !startup_active) awake_samples<=0;
    else if(!startup_ready) awake_samples<=awake_samples+1;
  end
  bit target_running=0;
  logic [(RUW>0?RUW:1)-1:0] sparse_ruser='0;
  logic [(BUW>0?BUW:1)-1:0] sparse_buser='0;
  // Optional little-endian byte store. Regions are inclusive.
  typedef bit [AW-1:0] sparse_addr_t;
  typedef struct {
    sparse_addr_t low,high;
    bit readable,writable;
    int unsigned waits;
    bit [3:0] prot_mask,prot_value;
    bit external_reply;
  } sparse_region_t;
  sparse_region_t sparse_regions[$];
  logic [7:0] sparse_bytes[sparse_addr_t];
  logic [7:0] sparse_fill='0;
  bit sparse_mode=0,sparse_clear_on_reset=0;
  longint unsigned sparse_reads=0,sparse_writes=0,sparse_errors=0;

  function automatic void add_sparse_region(input sparse_addr_t low,high,
      input bit readable,writable,input int unsigned waits=0,
      input bit [3:0] prot_mask=0,prot_value=0,input bit external_reply=0);
    sparse_region_t region;
    if(target_running || low>high) $fatal(1,"Invalid or late sparse region");
    foreach(sparse_regions[i])
      if(low<=sparse_regions[i].high && high>=sparse_regions[i].low)
        $fatal(1,"Overlapping sparse regions");
    region='{low,high,readable,writable,waits,prot_mask,prot_value,external_reply};
    sparse_regions.push_back(region);
  endfunction

  function automatic void add_external_region(input sparse_addr_t low,high,
      input bit readable=1,writable=1,input int unsigned waits=0,
      input bit [3:0] prot_mask=0,prot_value=0);
    add_sparse_region(low,high,readable,writable,waits,prot_mask,prot_value,1);
  endfunction

  function automatic bit sparse_allowed(input sparse_addr_t addr,input int unsigned n,
      input logic wr,input logic [3:0] prot,output int unsigned waits,output bit external_reply);
    logic [AW:0] last_byte;
    waits=0; external_reply=0;
    if(!n || n-1>{AW{1'b1}}) return 0;
    last_byte={1'b0,addr}+(n-1);
    if(last_byte[AW]) return 0;
    if(!sparse_regions.size()) return 1;
    foreach(sparse_regions[i]) begin
      if(addr<sparse_regions[i].low || last_byte>sparse_regions[i].high) continue;
      waits=sparse_regions[i].waits; external_reply=sparse_regions[i].external_reply;
      return (wr?sparse_regions[i].writable:sparse_regions[i].readable) &&
             (((prot^sparse_regions[i].prot_value)&sparse_regions[i].prot_mask)===0);
    end
    return 0;
  endfunction

  function automatic logic [7:0] sparse_read(input sparse_addr_t addr);
    return sparse_bytes.exists(addr)?sparse_bytes[addr]:sparse_fill;
  endfunction

  typedef struct packed {
    bit [DW-1:0] initial_value,rw,w1c,w1s,w1t,rc,rs,visible;
    bit reset_on_bus;
  } sparse_register_t;
  sparse_register_t sparse_registers[sparse_addr_t];

  function automatic void init_sparse_word(input sparse_addr_t addr,input bit [DW-1:0] value);
    for(int k=0;k<DW/8;k++) sparse_bytes[addr+k]=value[8*k+:8];
  endfunction

  function automatic void add_sparse_register(input sparse_addr_t addr,
      input bit [DW-1:0] initial_value,rw='0,w1c='0,w1s='0,w1t='0,rc='0,rs='0,visible='1,
      input bit reset_on_bus=1);
    sparse_register_t policy;
    if(target_running || addr%(DW/8) || 64'(addr)+DW/8>(64'd1<<AW) ||
       sparse_registers.exists(addr) || |(rw & (w1c|w1s|w1t)) ||
       |(w1c & (w1s|w1t)) || |(w1s & w1t) || |(rc & rs))
      $fatal(1,"Invalid APB register policy or address");
    policy='{initial_value,rw,w1c,w1s,w1t,rc,rs,visible,reset_on_bus};
    sparse_registers[addr]=policy;
    init_sparse_word(addr,initial_value);
  endfunction

  function automatic void sparse_commit(input request_t q);
    sparse_register_t policy;
    logic [7:0] value,data_byte;
    if(!sparse_registers.exists(q.addr)) begin
      if(q.wr) for(int k=0;k<DW/8;k++)
        if(q.mask[k]) sparse_bytes[q.addr+k]=q.data[8*k+:8];
      return;
    end
    policy=sparse_registers[q.addr];
    for(int k=0;k<DW/8;k++) begin
      if(q.wr && !q.mask[k]) continue;
      value=sparse_read(q.addr+k);
      if(q.wr) begin
        data_byte=q.data[8*k+:8];
        value=(value & ~policy.rw[8*k+:8]) | (data_byte & policy.rw[8*k+:8]);
        value &= ~(data_byte & policy.w1c[8*k+:8]);
        value |= data_byte & policy.w1s[8*k+:8];
        value ^= data_byte & policy.w1t[8*k+:8];
      end else begin
        value &= ~policy.rc[8*k+:8];
        value |= policy.rs[8*k+:8];
      end
      sparse_bytes[q.addr+k]=value;
    end
  endfunction

  function automatic response_t sparse_response(input request_t q,output bit external_reply);
    response_t r;
    int unsigned waits;
    r='0; r.ruser=sparse_ruser; r.buser=sparse_buser; external_reply=0;
    if($isunknown({q.addr,q.wr,q.mask}) || q.addr%(DW/8)) r.error=1;
    else begin
      r.error=!sparse_allowed(q.addr,DW/8,q.wr,q.protection,waits,external_reply);
      r.waits=waits;
      if(q.wr) r.error|=!selected_bytes_known(q.data,q.mask);
      else if(q.mask!=0) r.error=1;
      if(!q.wr && !r.error && !external_reply) begin
        for(int k=0;k<DW/8;k++) r.data[8*k+:8]=sparse_read(q.addr+k);
        if(sparse_registers.exists(q.addr)) r.data &= sparse_registers[q.addr].visible;
      end
    end
    if(r.error) external_reply=0;
    return r;
  endfunction

  task automatic region_response(input request_t q,ref response_t r);
    int unsigned region_waits;
    region_waits=r.waits;
    active_external_ticket=next_external_ticket++;
    external_reply_valid=0;
    external_requests.put({active_external_ticket,q});
    wait(external_reply_valid);
    r=external_response;
    active_external_ticket=0; external_reply_valid=0;
    if(r.waits<region_waits) r.waits=region_waits;
  endtask

  task automatic target();
    bit local_store;
    if(target_running) $fatal(1,"APB target already active");
    target_running=1;
    forever begin
      pready=0; pslverr=0; prdata=0; pruser=0; pbuser=0;
      local_store=sparse_mode;
      if(local_store && presetn!==1) begin
        if(sparse_clear_on_reset) sparse_bytes.delete();
        foreach(sparse_registers[a])
          if(sparse_clear_on_reset || sparse_registers[a].reset_on_bus)
            init_sparse_word(a,sparse_registers[a].initial_value);
      end
      wait(presetn===1);
      fork begin
        fork
          forever begin
            response_t r;
            request_t q;
            bit external_reply;
            do @(posedge pclk); while(psel!==1 || penable!==0);
            q={paddr,pwdata,pstrb,(AUW?pauser:'0),(WUW?pwuser:'0),pnse,pprot,pwrite};
            if(local_store) begin
              r=sparse_response(q,external_reply);
              if(external_reply) region_response(q,r);
            end else begin captured.put(q); pending.get(r); end
            @(negedge pclk);
            repeat(r.waits) @(negedge pclk);
            while(!startup_ready) @(negedge pclk);
            {prdata,pruser,pbuser,pslverr}={r.data,(RUW?r.ruser:'0),(BUW?r.buser:'0),r.error}; pready=1;
            do @(posedge pclk); while(psel!==1 || penable!==1);
            if(local_store && !external_reply && presetn===1) begin
              if(r.error) sparse_errors++;
              else begin
                sparse_commit(q);
                if(q.wr) sparse_writes++;
                else sparse_reads++;
              end
            end
            @(negedge pclk); pready=0; pslverr=0;
          end
          wait(presetn!==1);
        join_any
        disable fork;
      end join
      begin
        request_t q; response_t r;
        external_request_t external_q;
        active_external_ticket=0; external_reply_valid=0;
        while(external_requests.try_get(external_q)) begin end
        while(captured.try_get(q)) begin end
        while(pending.try_get(r)) begin end
      end
    end
  endtask

  // Opt-in checks use the actual instance widths.
  bit strict_pins=0;
  function automatic bit selected_bytes_known(input logic [DW-1:0] value,
                                               input logic [DW/8-1:0] lanes);
    for(int k=0;k<DW/8;k++)
      if(lanes[k] && $isunknown(value[k*8+:8])) return 0;
    return 1;
  endfunction
  a_wide_control: assert property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (1'b1) |-> (!$isunknown({psel,penable})));
  c_wide_control: cover property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (1'b1));
  a_wide_request: assert property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel) |-> (!$isunknown({paddr,pwrite,pprot,pnse,pstrb,(AUW>0 ? pauser : 1'b0)}) && (pwrite ? (selected_bytes_known(pwdata,pstrb) && !$isunknown({(WUW>0 ? pwuser : 1'b0)})) : pstrb=='0)));
  c_wide_request: cover property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel));
  a_wide_access: assert property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && (!penable || !pready)) |=> (psel && penable && $stable({paddr,pwrite,pprot,pnse,pstrb,(AUW>0 ? pauser : 1'b0)}) && (!pwrite || $stable({pwdata,(WUW>0 ? pwuser : 1'b0)}))));
  c_wide_access: cover property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && (!penable || !pready)));
  a_wide_ready: assert property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && penable) |-> (!$isunknown({pready})));
  c_wide_ready: cover property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && penable));
  a_wide_response: assert property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && penable && pready) |-> (!$isunknown({pslverr,(BUW>0 ? pbuser : 1'b0)}) && (pwrite || pslverr || !$isunknown({prdata,(RUW>0 ? pruser : 1'b0)}))));
  c_wide_response: cover property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && penable && pready));
  a_wide_exit: assert property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && penable && pready) |=> (!penable));
  c_wide_exit: cover property (@(posedge pclk) disable iff (presetn!==1'b1 || !strict_pins)
    (psel && penable && pready));
endinterface

// Disjoint inclusive address windows. Forward global addresses unchanged.
// A missing or ambiguous match completes locally without selecting a target.
module apb_select #(
  parameter int N=1, AW=32, DW=32, UW=8,
  parameter logic [AW-1:0] LOW[N]='{default:'0},
  parameter logic [AW-1:0] HIGH[N]='{default:'1},
  parameter int AUW=UW,WUW=UW,RUW=UW,BUW=UW,
  parameter bit ROUTE_PARITY=0,
  parameter bit PAS_ROUTING=0,
  parameter bit [3:0] PAS_MASK[N]='{default:4'b1111},
  parameter bit ROUTE_WAKEUP=0
)(apb5_link_if upstream, apb5_link_if downstream[N],
  output logic [N-1:0] selected, output logic decode_error);
  timeunit 1ns; timeprecision 1ps;
  wire [N-1:0] hit,ready,err;
  wire [1:0] pas={upstream.pnse,upstream.pprot[1]};
  wire unique_hit=(!PAS_ROUTING || !$isunknown(pas)) &&
                  !$isunknown(hit) && $onehot(hit);
  wire [N-1:0] wakeup_to_target,wakeup_check_to_target;

  if(ROUTE_WAKEUP) begin : route_wakeup
    logic [N-1:0] awake='0;
    logic wakeup_check=1;
    always @(posedge upstream.pclk or negedge upstream.presetn) begin
      if(upstream.presetn!==1) begin
        awake<='0; wakeup_check<=1;
      end else begin
        awake<=(upstream.pwakeup===1 && unique_hit)?hit:'0;
        wakeup_check<=upstream.rx_pwakeupchk;
      end
    end
    assign wakeup_to_target=awake;
    for(genvar k=0;k<N;k++) begin : wakeup_parity
      assign wakeup_check_to_target[k]=awake[k]?wakeup_check:1'b1;
    end
  end else begin : broadcast_wakeup
    assign wakeup_to_target={N{upstream.pwakeup}};
    assign wakeup_check_to_target={N{upstream.rx_pwakeupchk}};
  end
  wire [DW-1:0] data[N];
  wire [(RUW>0?RUW:1)-1:0] ruser[N];
  wire [(BUW>0?BUW:1)-1:0] buser[N];

  for(genvar i=0;i<N;i++) begin : route
    initial begin
      if(LOW[i]>HIGH[i]) $fatal(1,"Reversed APB address range %0d",i);
      if($bits(downstream[i].paddr)!=AW || $bits(downstream[i].prdata)!=DW ||
         downstream[i].AUW!=AUW ||
         downstream[i].WUW!=WUW ||
         downstream[i].RUW!=RUW ||
         downstream[i].BUW!=BUW) $fatal(1,"APB target widths disagree");
    end
    assign hit[i]=(upstream.paddr>=LOW[i] && upstream.paddr<=HIGH[i]) &&
                  (!PAS_ROUTING || PAS_MASK[i][pas]);
    assign downstream[i].psel=selected[i];
    assign downstream[i].penable=upstream.penable;
    assign downstream[i].pwakeup=wakeup_to_target[i];
    assign downstream[i].paddr=upstream.paddr;
    assign downstream[i].pwrite=upstream.pwrite;
    assign downstream[i].pprot=upstream.pprot;
    assign downstream[i].pnse=upstream.pnse;
    assign downstream[i].pstrb=upstream.pstrb;
    assign downstream[i].pwdata=upstream.pwdata;
    assign downstream[i].pauser=AUW?upstream.pauser:'0;
    assign downstream[i].pwuser=WUW?upstream.pwuser:'0;
    assign ready[i]=downstream[i].pready;
    assign err[i]=downstream[i].pslverr;
    assign data[i]=downstream[i].prdata;
    assign ruser[i]=RUW?downstream[i].pruser:'0;
    assign buser[i]=BUW?downstream[i].pbuser:'0;
  end
  initial if(N<1 || $bits(upstream.paddr)!=AW || $bits(upstream.prdata)!=DW ||
             upstream.AUW!=AUW ||
         upstream.WUW!=WUW ||
         upstream.RUW!=RUW ||
         upstream.BUW!=BUW) $fatal(1,"APB select geometry mismatch");
  always_comb begin
    selected='0; decode_error=0;
    if(upstream.presetn===1 && upstream.psel===1) begin
      if(unique_hit) selected=hit;
      else decode_error=1;
    end
    upstream.pready=decode_error && upstream.penable;
    upstream.pslverr=decode_error && upstream.penable;
    upstream.prdata='0; upstream.pruser='0; upstream.pbuser='0;
    for(int j=0;j<N;j++) if(selected[j]) begin
      upstream.pready=ready[j]; upstream.pslverr=err[j];
      upstream.prdata=data[j]; upstream.pruser=ruser[j]; upstream.pbuser=buser[j];
    end
  end
  if(ROUTE_PARITY) begin : route_parity
    localparam int RCHK=(RUW>0?(RUW+7)/8:1),BCHK=(BUW>0?(BUW+7)/8:1);
    typedef struct packed {
      logic ready,error;
      logic [DW/8-1:0] data;
      logic [RCHK-1:0] ruser_bits;
      logic [BCHK-1:0] buser_bits;
    } response_checks_t;
    wire response_checks_t from_target[N];
    response_checks_t to_requester;

    for(genvar i=0;i<N;i++) begin : leaf
      assign downstream[i].rx_paddrchk=upstream.rx_paddrchk;
      assign downstream[i].rx_pctrlchk=upstream.rx_pctrlchk;
      assign downstream[i].rx_penablechk=upstream.rx_penablechk;
      assign downstream[i].rx_pwdatachk=upstream.rx_pwdatachk;
      assign downstream[i].rx_pstrbchk=upstream.rx_pstrbchk;
      assign downstream[i].rx_pwakeupchk=wakeup_check_to_target[i];
      assign downstream[i].rx_pauserchk=AUW?upstream.rx_pauserchk:'0;
      assign downstream[i].rx_pwuserchk=WUW?upstream.rx_pwuserchk:'0;
      // PSEL is a new signal on each leg, unlike the shared controls.
      assign downstream[i].rx_pselchk=downstream[i].pselchk;
      assign from_target[i]={downstream[i].rx_preadychk,downstream[i].rx_pslverrchk,
                             downstream[i].rx_prdatachk,downstream[i].rx_pruserchk,
                             downstream[i].rx_pbuserchk};
    end
    always_comb begin
      // Locally generated responses have their own parity.
      to_requester='{upstream.preadychk,upstream.pslverrchk,upstream.prdatachk,
                     upstream.pruserchk,upstream.pbuserchk};
      for(int i=0;i<N;i++) if(selected[i]) to_requester=from_target[i];
    end
    assign upstream.rx_preadychk=to_requester.ready;
    assign upstream.rx_pslverrchk=to_requester.error;
    assign upstream.rx_prdatachk=to_requester.data;
    assign upstream.rx_pruserchk=RUW?to_requester.ruser_bits:'0;
    assign upstream.rx_pbuserchk=BUW?to_requester.buser_bits:'0;
  end

endmodule

// One outstanding APB transfer using a bundled-data mailbox in each direction.
module apb5_async_link #(
    parameter int AW=32,DW=32,UW=8,AUW=UW,WUW=UW,RUW=UW,BUW=UW,
    parameter bit ROUTE_PARITY=0
)(apb5_link_if upstream,apb5_link_if downstream,output logic wake_request);
  timeunit 1ns; timeprecision 1ps;
  localparam int A_BITS=AUW>0?AUW:1,W_BITS=WUW>0?WUW:1;
  localparam int R_BITS=RUW>0?RUW:1,B_BITS=BUW>0?BUW:1;
  typedef struct packed {
    logic [AW-1:0] addr;
    logic [DW-1:0] data;
    logic [DW/8-1:0] strb;
    logic write_en,nse;
    logic [2:0] prot;
    logic [A_BITS-1:0] auser;
    logic [W_BITS-1:0] wuser;
  } request_t;
  typedef struct packed {
    logic error;
    logic [DW-1:0] data;
    logic [R_BITS-1:0] ruser;
    logic [B_BITS-1:0] buser;
  } response_t;
  typedef struct packed {
    logic [(AW+7)/8-1:0] addr;
    logic ctrl;
    logic [DW/8-1:0] data;
    logic strb;
    logic [(A_BITS+7)/8-1:0] auser;
    logic [(W_BITS+7)/8-1:0] wuser;
  } request_checks_t;
  typedef struct packed {
    logic ready,error;
    logic [DW/8-1:0] data;
    logic [(R_BITS+7)/8-1:0] ruser;
    logic [(B_BITS+7)/8-1:0] buser;
  } response_checks_t;
  typedef enum logic [1:0] {IDLE,WAKE,SETUP,ACCESS} phase_t;
  phase_t phase;
  request_t request_hold,request_local;
  response_t response_hold;
  request_checks_t request_checks_hold,request_checks_local;
  response_checks_t response_checks_hold;
  logic request_token,response_token,pending;
  logic [1:0] src_up,dst_up,request_sync,response_sync,wake_sync;

  wire link_resetn=upstream.presetn===1'b1 && downstream.presetn===1'b1;
  wire src_access=upstream.presetn===1'b1 && upstream.psel===1'b1 && upstream.penable===1'b1;
  wire src_setup=upstream.psel===1'b1 && upstream.penable===1'b0;
  wire answered=link_resetn && src_up[1] && pending && response_sync[1]==request_token;
  wire orphan_access=src_access && (!link_resetn || !src_up[1] || !pending);

  initial begin
    if(AW<1 || !(DW inside {8,16,32}) || AUW<0 || WUW<0 || RUW<0 || BUW<0 ||
       $bits(upstream.paddr)!=AW || $bits(downstream.paddr)!=AW ||
       $bits(upstream.pwdata)!=DW || $bits(downstream.pwdata)!=DW ||
       upstream.AUW!=AUW || downstream.AUW!=AUW || upstream.WUW!=WUW || downstream.WUW!=WUW ||
       upstream.RUW!=RUW || downstream.RUW!=RUW || upstream.BUW!=BUW || downstream.BUW!=BUW)
      $fatal(1,"APB5 asynchronous link geometry mismatch");
  end

  // The clock-control indication must remain available while destination PCLK is stopped.
  always_ff @(posedge upstream.pclk or negedge upstream.presetn) begin
    if(upstream.presetn!==1'b1) wake_request<=0;
    else wake_request<=upstream.pwakeup===1'b1 || src_setup || pending===1'b1;
  end

  always_ff @(posedge upstream.pclk or negedge link_resetn) begin
    if(!link_resetn) begin
      src_up<=0; response_sync<=0;
      request_token<=0; pending<=0;
      request_hold<='0; request_checks_hold<='0;
    end else begin
      src_up<={src_up[0],1'b1};
      response_sync<={response_sync[0],response_token};
      if(src_up[1] && !pending && src_setup) begin
        request_hold<='{upstream.paddr,upstream.pwdata,upstream.pstrb,
                       upstream.pwrite,upstream.pnse,upstream.pprot,
                       (AUW?upstream.pauser:'0),(WUW?upstream.pwuser:'0)};
        if(ROUTE_PARITY)
          request_checks_hold<='{upstream.rx_paddrchk,upstream.rx_pctrlchk,
                                 upstream.rx_pwdatachk,upstream.rx_pstrbchk,
                                 (AUW?upstream.rx_pauserchk:'0),(WUW?upstream.rx_pwuserchk:'0)};
        request_token<=!request_token;
        pending<=1;
      end else if(src_access && answered) pending<=0;
    end
  end

  always_ff @(posedge downstream.pclk or negedge link_resetn) begin
    if(!link_resetn) begin
      dst_up<=0; request_sync<=0; wake_sync<=0;
      phase<=IDLE; response_token<=0;
      request_local<='0; request_checks_local<='0;
      response_hold<='0; response_checks_hold<='0;
    end else begin
      dst_up<={dst_up[0],1'b1};
      request_sync<={request_sync[0],request_token};
      wake_sync<={wake_sync[0],wake_request};
      case(phase)
        IDLE: if(dst_up[1] && request_sync[1]!=response_token) begin
          request_local<=request_hold;
          request_checks_local<=request_checks_hold;
          phase<=WAKE;
        end
        WAKE: phase<=SETUP;
        SETUP: phase<=ACCESS;
        ACCESS: if(downstream.pready===1'b1) begin
          response_hold<='{downstream.pslverr,downstream.prdata,
                            (RUW?downstream.pruser:'0),(BUW?downstream.pbuser:'0)};
          if(ROUTE_PARITY)
            response_checks_hold<='{downstream.rx_preadychk,downstream.rx_pslverrchk,
                                    downstream.rx_prdatachk,(RUW?downstream.rx_pruserchk:'0),
                                    (BUW?downstream.rx_pbuserchk:'0)};
          response_token<=request_sync[1];
          phase<=IDLE;
        end
        default: phase<=IDLE;
      endcase
    end
  end

  assign downstream.psel=link_resetn && (phase inside {SETUP,ACCESS});
  assign downstream.penable=link_resetn && phase==ACCESS;
  assign downstream.pwakeup=link_resetn && (wake_sync[1] || phase!=IDLE);
  assign {downstream.paddr,downstream.pwdata,downstream.pstrb,downstream.pwrite,
          downstream.pnse,downstream.pprot,downstream.pauser,downstream.pwuser}=request_local;
  assign upstream.pready=src_access && (orphan_access || answered);
  assign upstream.pslverr=orphan_access || (src_access && answered && response_hold.error);
  assign {upstream.prdata,upstream.pruser,upstream.pbuser}=
    src_access && answered ? {response_hold.data,response_hold.ruser,response_hold.buser} : '0;

  if(ROUTE_PARITY) begin : route_parity
    assign downstream.rx_paddrchk=request_checks_local.addr;
    assign downstream.rx_pctrlchk=request_checks_local.ctrl;
    assign downstream.rx_pwdatachk=request_checks_local.data;
    assign downstream.rx_pstrbchk=request_checks_local.strb;
    assign downstream.rx_pauserchk=request_checks_local.auser;
    assign downstream.rx_pwuserchk=request_checks_local.wuser;
    assign downstream.rx_pselchk=downstream.pselchk;
    assign downstream.rx_penablechk=downstream.penablechk;
    assign downstream.rx_pwakeupchk=downstream.pwakeupchk;
    assign {upstream.rx_preadychk,upstream.rx_pslverrchk,upstream.rx_prdatachk,
            upstream.rx_pruserchk,upstream.rx_pbuserchk}=src_access && answered ? response_checks_hold :
      {upstream.preadychk,upstream.pslverrchk,upstream.prdatachk,upstream.pruserchk,upstream.pbuserchk};
  end
endmodule

// Generate response check pins at the APB5 side of a legacy leaf.
module apb_legacy_response_checks(apb5_link_if bus);
  timeunit 1ns; timeprecision 1ps;
  assign bus.rx_preadychk=bus.preadychk;
  assign bus.rx_pslverrchk=bus.pslverrchk;
  assign bus.rx_prdatachk=bus.prdatachk;
  assign bus.rx_pruserchk=bus.pruserchk;
  assign bus.rx_pbuserchk=bus.pbuserchk;
endmodule

// Connect a legacy peripheral. Never widen a sparse write to a full word.
module apb3_peripheral #(parameter int AW=32,DW=32,parameter bit EMIT_CHECKS=0)(
  apb5_link_if bus, output wire psel,penable,pwrite,
  output wire [AW-1:0] paddr,output wire [DW-1:0] pwdata,
  input wire pready,pslverr,input wire [DW-1:0] prdata);
  timeunit 1ns; timeprecision 1ps;
  initial if($bits(bus.paddr)!=AW || $bits(bus.pwdata)!=DW) $fatal(1,"APB3 width mismatch");
  wire reject_write=bus.pwrite!==0 && (bus.pwrite!==1 || bus.pstrb!=='1);
  assign psel=bus.psel && !reject_write;
  assign penable=bus.penable;
  assign pwrite=bus.pwrite;
  assign paddr=bus.paddr;
  assign pwdata=bus.pwdata;
  assign bus.pready=reject_write ? bus.psel && bus.penable : pready;
  assign bus.pslverr=reject_write ? bus.psel && bus.penable : pslverr;
  assign bus.prdata=reject_write ? '0 : prdata;
  assign bus.pruser='0;
  assign bus.pbuser='0;
  if(EMIT_CHECKS) begin : gen_response_checks
    apb_legacy_response_checks checks(bus);
  end
endmodule

// Opt-in APB5 to APB3 byte writes for ordinary storage. Never use
// read-modify-write on read-sensitive or independently updated registers.
module apb3_rmw_peripheral #(parameter int AW=32,DW=32,WINDOWS=1,
    parameter logic [AW:0] FIRST[WINDOWS]='{default:'0},
    parameter logic [AW:0] LIMIT[WINDOWS]='{default:'0},
    parameter bit EMIT_CHECKS=0)(
  apb5_link_if bus, output logic psel,penable,pwrite,
  output logic [AW-1:0] paddr,output logic [DW-1:0] pwdata,
  input wire pready,pslverr,input wire [DW-1:0] prdata);
  timeunit 1ns; timeprecision 1ps;
  localparam int LANES=DW/8;
  typedef enum logic [2:0] {IDLE,SETUP,ACCESS,LOCAL_ERR,LOCAL_OK} phase_t;
  phase_t phase;
  logic [LANES-1:0] strobe;
  logic [DW-1:0] merged;
  bit merge_read,known_merge;
  initial begin
    if($bits(bus.paddr)!=AW || $bits(bus.pwdata)!=DW ||
       !(DW inside {8,16,32}) || AW<1 || AW>32 || WINDOWS<1)
      $fatal(1,"APB3 RMW geometry");
    for(int i=0;i<WINDOWS;i++)
      if($isunknown({FIRST[i],LIMIT[i]}) || FIRST[i]>LIMIT[i] ||
         LIMIT[i]>(33'd1<<AW)) $fatal(1,"APB3 RMW window %0d",i);
  end
  function automatic bit permitted(input logic [AW-1:0] address);
    if(address%LANES) return 0;
    for(int i=0;i<WINDOWS;i++)
      if({1'b0,address}>=FIRST[i] && 33'(address)+LANES<=LIMIT[i]) return 1;
    return 0;
  endfunction

  assign bus.pruser='0;
  assign bus.pbuser='0;
  if(EMIT_CHECKS) begin : gen_response_checks
    apb_legacy_response_checks checks(bus);
  end
  always_comb begin
    merged=pwdata;
    for(int i=0;i<LANES;i++) if(!strobe[i]) merged[8*i+:8]=prdata[8*i+:8];
    known_merge=!$isunknown(merged);
    psel=bus.presetn===1 && (phase inside {SETUP,ACCESS});
    penable=psel && phase==ACCESS;
    bus.pready=0; bus.pslverr=0; bus.prdata='0;
    if(bus.presetn===1 && bus.psel===1 && bus.penable===1) begin
      case(phase)
        LOCAL_OK: bus.pready=1;
        LOCAL_ERR: begin bus.pready=1; bus.pslverr=1; end
        ACCESS: if(pready===1 && (!merge_read || pslverr!==0 || !known_merge)) begin
          bus.pready=1;
          bus.pslverr=pslverr!==0 || (merge_read && !known_merge);
          if(!pwrite && !merge_read) bus.prdata=prdata;
        end
        default: begin end
      endcase
    end
  end
  always_ff @(posedge bus.pclk or negedge bus.presetn) begin
    if(!bus.presetn) begin
      phase<=IDLE; strobe<=0; merge_read<=0;
      paddr<=0; pwrite<=0; pwdata<=0;
    end else case(phase)
      IDLE: if(bus.psel===1 && bus.penable===0) begin
        paddr<=bus.paddr; pwdata<=bus.pwdata; strobe<=bus.pstrb;
        pwrite<=bus.pwrite; merge_read<=0;
        if($isunknown({bus.paddr,bus.pwrite,bus.pstrb}) ||
           (!bus.pwrite && bus.pstrb!='0)) phase<=LOCAL_ERR;
        else if(!bus.pwrite || bus.pstrb=='1) phase<=SETUP;
        else if(!permitted(bus.paddr)) phase<=LOCAL_ERR;
        else if(bus.pstrb=='0) phase<=LOCAL_OK;
        else begin phase<=SETUP; pwrite<=0; merge_read<=1; end
      end
      SETUP: phase<=ACCESS;
      ACCESS: if(pready===1) begin
        if(merge_read && pslverr===0 && known_merge &&
           bus.psel===1 && bus.penable===1) begin
          pwdata<=merged; pwrite<=1; merge_read<=0; phase<=SETUP;
        end else phase<=IDLE;
      end
      default: phase<=IDLE;
    endcase
  end
endmodule

// Present an external APB3 requester to the queued target or select fabric.
module apb3_requester #(parameter int AW=32,DW=32,parameter bit [3:0] PROTECTION=0,
    parameter bit EMIT_CHECKS=0)(
  apb5_link_if bus,input wire psel,penable,pwrite,
  input wire [AW-1:0] paddr,input wire [DW-1:0] pwdata,
  output wire pready,pslverr,output wire [DW-1:0] prdata);
  timeunit 1ns; timeprecision 1ps;
  initial if($bits(bus.paddr)!=AW || $bits(bus.pwdata)!=DW) $fatal(1,"APB3 width mismatch");
  assign bus.psel=psel;
  assign bus.penable=penable;
  assign bus.pwrite=pwrite;
  assign bus.paddr=paddr;
  assign bus.pwdata=pwdata;
  assign bus.pstrb=pwrite?'1:'0;
  assign {bus.pnse,bus.pprot}=PROTECTION;
  assign bus.pwakeup=psel;
  assign bus.pauser='0;
  assign bus.pwuser='0;
  if(EMIT_CHECKS) begin : gen_request_checks
    assign bus.rx_paddrchk=bus.paddrchk;
    assign bus.rx_pctrlchk=bus.pctrlchk;
    assign bus.rx_pselchk=bus.pselchk;
    assign bus.rx_penablechk=bus.penablechk;
    assign bus.rx_pwdatachk=bus.pwdatachk;
    assign bus.rx_pstrbchk=bus.pstrbchk;
    assign bus.rx_pwakeupchk=bus.pwakeupchk;
    assign bus.rx_pauserchk=bus.pauserchk;
    assign bus.rx_pwuserchk=bus.pwuserchk;
  end
  assign pready=bus.pready;
  assign pslverr=bus.pslverr;
  assign prdata=bus.prdata;
endmodule

// Insert at a leaf of apb_select to adapt independent USER widths.
// No clock crossing. A rejected request never selects the peripheral.
module apb_user_resize #(parameter bit REJECT_REQUEST_LOSS=1,ERROR_RESPONSE_LOSS=1,
    parameter bit ROUTE_PARITY=0)(
  apb5_link_if upstream, apb5_link_if downstream,
  output logic request_loss,response_loss
);
  timeunit 1ns; timeprecision 1ps;
  initial if(upstream.AW!=downstream.AW || upstream.DW!=downstream.DW)
    $fatal(1,"APB USER adapter requires matching address and data widths");
  always_comb begin
    request_loss=0;
    response_loss=0;
    if(upstream.presetn===1 && upstream.psel===1) begin
      if(upstream.AUW>downstream.AUW && (upstream.pauser>>downstream.AUW)!=='0)
        request_loss=1;
      if(upstream.pwrite===1 && upstream.WUW>downstream.WUW &&
         (upstream.pwuser>>downstream.WUW)!=='0) request_loss=1;
    end
    downstream.psel=upstream.psel && !(request_loss && REJECT_REQUEST_LOSS);
    downstream.penable=upstream.penable && !(request_loss && REJECT_REQUEST_LOSS);
    downstream.paddr=upstream.paddr; downstream.pwrite=upstream.pwrite;
    downstream.pprot=upstream.pprot; downstream.pnse=upstream.pnse;
    downstream.pwakeup=upstream.pwakeup;
    downstream.pwdata=upstream.pwdata; downstream.pstrb=upstream.pstrb;
    downstream.pauser=(upstream.AUW && downstream.AUW)?upstream.pauser:'0;
    downstream.pwuser=(upstream.WUW && downstream.WUW)?upstream.pwuser:'0;
    upstream.pready=downstream.pready; upstream.pslverr=downstream.pslverr;
    upstream.prdata=downstream.prdata;
    upstream.pruser=(upstream.RUW && downstream.RUW)?downstream.pruser:'0;
    upstream.pbuser=(upstream.BUW && downstream.BUW)?downstream.pbuser:'0;
    if(request_loss && REJECT_REQUEST_LOSS) begin
      upstream.pready=upstream.penable; upstream.pslverr=upstream.penable;
      upstream.prdata='0; upstream.pruser='0; upstream.pbuser='0;
    end else if(upstream.presetn===1 && upstream.psel===1 &&
                upstream.penable===1 && downstream.pready===1) begin
      if(downstream.BUW>upstream.BUW && (downstream.pbuser>>upstream.BUW)!=='0)
        response_loss=1;
      if(upstream.pwrite===0 && downstream.pslverr===0 && downstream.RUW>upstream.RUW &&
         (downstream.pruser>>upstream.RUW)!=='0) response_loss=1;
      if(response_loss && ERROR_RESPONSE_LOSS) upstream.pslverr=1;
    end
  end
  if(ROUTE_PARITY) begin : gen_parity
    wire rejected=request_loss && REJECT_REQUEST_LOSS;
    wire response_error=response_loss && ERROR_RESPONSE_LOSS;

    assign downstream.rx_paddrchk=upstream.rx_paddrchk;
    assign downstream.rx_pctrlchk=upstream.rx_pctrlchk;
    assign downstream.rx_pwdatachk=upstream.rx_pwdatachk;
    assign downstream.rx_pstrbchk=upstream.rx_pstrbchk;
    assign downstream.rx_pwakeupchk=upstream.rx_pwakeupchk;
    assign downstream.rx_pselchk=rejected ? downstream.pselchk : upstream.rx_pselchk;
    assign downstream.rx_penablechk=rejected ? downstream.penablechk : upstream.rx_penablechk;
    if(upstream.AUW==downstream.AUW) begin : gen_address_user_passthrough
      assign downstream.rx_pauserchk=upstream.rx_pauserchk;
    end else begin : gen_address_user_check
      assign downstream.rx_pauserchk=downstream.pauserchk;
    end
    if(upstream.WUW==downstream.WUW) begin : gen_write_user_passthrough
      assign downstream.rx_pwuserchk=upstream.rx_pwuserchk;
    end else begin : gen_write_user_check
      assign downstream.rx_pwuserchk=downstream.pwuserchk;
    end

    assign upstream.rx_preadychk=rejected ? upstream.preadychk : downstream.rx_preadychk;
    assign upstream.rx_prdatachk=rejected ? upstream.prdatachk : downstream.rx_prdatachk;
    assign upstream.rx_pslverrchk=(rejected || response_error) ?
                                  upstream.pslverrchk : downstream.rx_pslverrchk;
    if(upstream.RUW==downstream.RUW) begin : gen_read_user_passthrough
      assign upstream.rx_pruserchk=rejected ? upstream.pruserchk : downstream.rx_pruserchk;
    end else begin : gen_read_user_check
      assign upstream.rx_pruserchk=upstream.pruserchk;
    end
    if(upstream.BUW==downstream.BUW) begin : gen_response_user_passthrough
      assign upstream.rx_pbuserchk=rejected ? upstream.pbuserchk : downstream.rx_pbuserchk;
    end else begin : gen_response_user_check
      assign upstream.rx_pbuserchk=upstream.pbuserchk;
    end
  end
endmodule
