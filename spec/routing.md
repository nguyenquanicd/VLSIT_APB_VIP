# APB selection, APB3 connections and register access

These optional extensions are separate from the original APB4 qualification configuration. They use the existing file list. Gate review and functional qualification remain pending.

## Connecting multiple peripherals

Instantiate apb_select with an array of N apb5_link_if instances on the same PCLK and reset. LOW and HIGH are inclusive byte addresses in port order. Configure both arrays when N exceeds one. Address translation is left to the peripheral. Use the same AW, DW and UW on every port.

Each SETUP selects one target. Keep the address stable through ACCESS and every wait cycle. A train can keep upstream PSEL asserted while switching targets in consecutive SETUP cycles. PENABLE, wake, address and payload are shared. Only the selected port supplies return data, USER fields, ready and error. Unmapped, ambiguous or unknown addresses select no port and generate a local error completion. A reversed range is a configuration error.

Connect port zero in this example to a native target, for example by running ports[0].target() with a reply producer. Attach the APB3 peripheral pins to port one and drive the upstream interface from a typed agent. Supply clock and reset externally.

~~~systemverilog
  import apb_profile_pkg::*;
  logic clk,rst_n;
  apb5_link_if #(24,32,65) bus(clk,rst_n), ports[2](clk,rst_n);
  wire [1:0] selected;
  wire decode_error;
  apb_select #(.N(2),.AW(24),.DW(32),.UW(65),
               .LOW('{0,4096}),.HIGH('{4095,8191}))
    fabric(bus,ports,selected,decode_error);
  wire psel,penable,pwrite,pready,pslverr;
  wire [23:0] paddr;
  wire [31:0] pwdata,prdata;
  apb3_peripheral #(24,32) leaf(ports[1],psel,penable,pwrite,paddr,pwdata,pready,pslverr,prdata);

  function automatic void bind_map(uvm_reg_map map_handle,source_agent #(24,32,65) agent);
    apb5_reg_adapter #(24,32,65) adapter=new();
    adapter.protection=1;
    map_handle.set_sequencer(agent.sequencer,adapter);
    map_handle.set_auto_predict(1);
  endfunction
  function automatic void bind_legacy(uvm_reg_map map_handle,apb_vip_pkg::apb_sequencer sqr);
    apb_vip_pkg::apb_reg_adapter adapter=new();
    map_handle.set_sequencer(sqr,adapter);
  endfunction
~~~

See [physical address space routing](pas_routing.md) to qualify target selection by PNSE and PPROT[1].

## APB3 pin mapping

apb3_peripheral exposes the legacy pins to an external peripheral. A partial write completes locally with PSLVERR and leaves the external peripheral deselected. This protects inactive bytes and avoids implicit reads of registers with side effects. For peripherals without waits or errors tie PREADY high or PSLVERR low as appropriate. Response USER fields are zero.

For the reverse direction use apb3_requester on an external requester's bus. This module drives the typed link with full write strobes, zero read strobes, zero request USER, configurable PROTECTION and wake equal to select. The link can terminate at a queued target or feed apb_select. Do not enable another requester on that link.

## UVM register integration

Match the register map bus width to DW/8 and use byte addressing. The fixed APB4 adapter uses apb_item and the parameterized APB5 adapter uses transfer_item. The drivers complete the original object. Both adapters map register byte enables onto write strobes. Read strobes are zero and the returning read covers all lanes. Use full-word writes on apb3_peripheral routes. The optional apb3_rmw_peripheral accepts byte strobes for declared storage windows. The typed adapter also carries the configured protection, request_user and write_user.

Out-of-range addresses or oversized bus operations are fatal configuration errors. Failed transfers, malformed items, timeout and reset return UVM_NOT_OK. Unknown data in an enabled lane returns UVM_HAS_X on an otherwise successful completion. For explicit prediction disable automatic prediction and connect the typed monitor's observed port to a uvm_reg_predictor specialized on the same transfer_item type. Use a single upstream monitor for the global map to avoid duplicate predictions.

Both register adapters translate UVM_WRITE and UVM_BURST_WRITE to writes. The register map supplies one bus operation at a time.

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.

## APB3 byte writes

See [legacy byte access](legacy_bytes.md) for explicit storage windows, strobe merging and wait-state handling.

## Parity across peripheral routing

See [Route APB5 check pins with peripheral selection](parity_routing.md). Runtime qualification remains NOT_RUN.

## APB3 boundary parity

See [Generate APB5 check pins at legacy APB3 bridge boundaries](legacy_parity.md). Runtime qualification remains NOT_RUN.
