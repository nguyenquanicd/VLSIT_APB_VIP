// SPDX-License-Identifier: Apache-2.0
class apb_access_list_seq extends uvm_sequence #(apb_item);
  `uvm_object_utils(apb_access_list_seq)
  apb_item accesses[$];
  apb_item completed[$];
  bit stop_on_error=1;

  function new(string name="apb_access_list_seq");
    super.new(name);
  endfunction

  function void append(input logic [31:0] address, input bit is_write,
                       input logic [31:0] value=0, input bit [3:0] lanes=15,
                       input bit [2:0] protection=0, input int unsigned gap=0);
    apb_item tr=apb_item::type_id::create("access");
    tr.addr=address; tr.write=is_write; tr.strb=is_write?lanes:0;
    tr.prot=protection; tr.wdata=value; tr.gap_cycles=gap;
    tr.inj=APB_INJ_NONE; tr.wait_cycles=0;
    accesses.push_back(tr);
  endfunction

  function void append_bytes(input logic [31:0] address, input bit is_write,
                             input byte unsigned bytes[],input bit [2:0] protection=0);
    int i,lane;
    bit [3:0] strobe;
    logic [31:0] value,aligned;
    if(64'(address)+bytes.size()>64'h100000000)
      `uvm_fatal("APB_RANGE","Byte access crosses address space")
    i=0;
    while(i<bytes.size()) begin
      aligned=(address+i)&32'hfffffffc;
      lane=(address+i)%4; strobe=0; value=0;
      while(i<bytes.size() && lane<4) begin
        value[lane*8+:8]=bytes[i]; strobe[lane]=1;
        i++; lane++;
      end
      append(aligned,is_write,value,strobe,protection);
    end
  endfunction

  task body();
    apb_item tr;
    completed.delete();
    while(accesses.size()) begin
      tr=accesses.pop_front();
      start_item(tr); finish_item(tr);
      completed.push_back(tr);
      if(stop_on_error && tr.status!=VIP_STATUS_OK) break;
    end
  endtask
endclass
