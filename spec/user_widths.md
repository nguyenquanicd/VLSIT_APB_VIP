# Optional APB5 USER fields

The link, typed packet responder and apb_profile_pkg classes take AW, DW, UW followed by AUW, WUW, RUW and BUW. Each added parameter defaults to UW. Existing three-argument specializations retain their widths. Use the same type arguments for the driver, sequencer, monitor, RAL adapter and virtual interface. On apb_select set the new widths by name after the existing range parameters.

| Width | Signal | Transaction field |
| --- | --- | --- |
| AUW | PAUSER | request_user |
| WUW | PWUSER | write_user |
| RUW | PRUSER | read_user |
| BUW | PBUSER | response_user |

Set UW to zero to omit all fields by default. A zero width reserves a one-bit SystemVerilog placeholder. Leave the placeholder off the DUT connection and tie unused inputs low. The link drives or normalizes absent fields to zero on completed transfers. Its associated parity placeholder is zero. Present fields generate one odd parity bit per low-first byte, zero padding the last group. The legacy parity function still operates on UW.

The packet responder interleaves address and write words in request.side. A reply interleaves read and response words in reply.side. Use ceil(max(AUW,WUW)/32) request pairs and ceil(max(RUW,BUW)/32) reply pairs. An absent half of a pair occupies a zero word. If both halves are absent the queue is empty. Direct target() uses separately sized packed fields.

## Mixed peripheral example

~~~systemverilog
  import apb_profile_pkg::*;
  logic clk,rst_n;
  apb5_link_if #(24,32,0,13,65,33,0) bus(clk,rst_n),ports[2](clk,rst_n);
  wire [1:0] selected;
  wire decode_error;
  apb_select #(.N(2),.AW(24),.DW(32),.UW(0),.AUW(13),.WUW(65),.RUW(33),.BUW(0),
               .LOW('{0,4096}),.HIGH('{4095,8191}))
    fabric(bus,ports,selected,decode_error);
  apb5_link_if #(16,8,0) no_user(clk,rst_n);
  apb5_link_if #(24,32,0,5,16,64,4) leaf(clk,rst_n);
  wire request_loss,response_loss;
  apb_user_resize adapter(ports[1],leaf,request_loss,response_loss);
  apb_responder_if #(24,32,0,5,16,64,4) peer(clk,rst_n,
    leaf.psel,leaf.penable,leaf.pwrite,leaf.pwakeup,leaf.paddr,leaf.pwdata,
    leaf.pstrb,leaf.pprot,leaf.pauser,leaf.pwuser,leaf.pready,leaf.pslverr,
    leaf.prdata,leaf.pruser,leaf.pbuser);
  source_agent #(24,32,0,13,65,33,0) agent;
  apb5_reg_adapter #(24,32,0,13,65,33,0) ral;
  task automatic send(uvm_sequencer #(transfer_item #(24,32,0,13,65,33,0)) sqr);
    train_seq #(24,32,0,13,65,33,0) seq=new();
    transfer_item #(24,32,0,13,65,33,0) q=new("write");
    q.write=1; q.address=0; q.data=32'h12345678; q.strobes='1;
    q.protection=0; q.request_user=13'h101; q.write_user=65'h1_00000000_00000003;
    seq.train.beats.push_back(q);
    seq.start(sqr);
  endtask
~~~

Drive clock and reset externally. Start a native target on port zero and peer.serve() on the narrower branch. The example write selects port zero. With address 4096 the same USER values would lose high bits at port one, so the adapter would reject that write by default. Use a shared clock and reset, identical address and data widths, and a single driver per signal. The pin responder exposes PPROT. Use the native target for PNSE capture.

## Width conversion

apb_user_resize retains low bits and zero extends wider destinations. It checks discarded bits for ones or unknown values. Request loss covers PAUSER and write-only PWUSER. REJECT_REQUEST_LOSS defaults to one. The adapter suppresses the downstream selection and returns a local error during ACCESS. Response loss covers PBUSER on completion and PRUSER on successful reads. ERROR_RESPONSE_LOSS defaults to one and raises upstream PSLVERR. The peripheral has already completed the transaction and side effects remain. Either policy can be cleared for intentional truncation. Observe request_loss through setup and access and response_loss at completion even when error conversion is disabled.

The example was compiled statically. Functional qualification remains pending.

## Received parity

See [Observe peer parity across APB5 setup wait and completion cycles](received_parity.md). Runtime qualification remains NOT_RUN.

## Parity across peripheral routing

See [Route APB5 check pins with peripheral selection](parity_routing.md). Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](resize_parity.md). Runtime qualification remains NOT_RUN.
