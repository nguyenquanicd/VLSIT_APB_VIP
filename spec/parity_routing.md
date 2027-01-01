# APB5 parity across peripheral routing

Set ROUTE_PARITY on apb_select to connect CHK input paths. Leave it at the default zero if the harness owns those paths. Use matching link widths and one driver for each check input. The fabric forwards request checks from upstream.rx fields to the downstream.rx fields for signals it passes unchanged. It generates a separate PSELCHK from the routed PSEL of every leg, including inactive legs.

The fabric selects PREADYCHK, PSLVERRCHK, PRDATACHK, PRUSERCHK and PBUSERCHK from the same target that supplies the response. Wire each target's actual response checks to its downstream.rx fields. The fabric supplies locally generated parity for the unmapped or ambiguous response. Zero-width USER checks retain zero placeholders.

Enable the relevant request groups on each target and the relevant response groups upstream. Check upstream PSEL parity on the upstream interface. The decoded transfer monitor reports parity as described in [received parity](received_parity.md). The fabric routes data and checks independently and uses address decoding to select the target.

The example shows a 24-bit address, 32-bit data and independent USER widths. It injects an address check mismatch before the router and locally loops back the illustrated response pins. Connect actual peripheral checks in an integration harness and enable only wired groups.

~~~systemverilog
  logic clk,rst_n,flip_address;
  wire [1:0] selected;
  wire decode_error;
  apb5_link_if #(24,32,8,12,4,0,9) upstream(clk,rst_n),ports[2](clk,rst_n);
  apb_select #(.N(2),.AW(24),.DW(32),.AUW(12),.WUW(4),.RUW(0),.BUW(9),
    .LOW('{0,4096}),.HIGH('{4095,8191}),.ROUTE_PARITY(1))
    router(upstream,ports,selected,decode_error);
  assign upstream.rx_paddrchk=upstream.paddrchk ^ {2'b0,flip_address};
  assign upstream.rx_pselchk=upstream.pselchk;
  for(genvar i=0;i<2;i++) begin : checks
    assign ports[i].rx_preadychk=ports[i].preadychk;
    assign ports[i].rx_pslverrchk=ports[i].pslverrchk;
    initial ports[i].parity_check_enable=14'h005;
  end
  initial upstream.parity_check_enable=14'h0a05;
~~~


Runtime qualification remains NOT_RUN.

With `ROUTE_WAKEUP` enabled, [routed wake-up](wake_routing.md) samples PWAKEUPCHK along with the selected wake signal. Inactive legs get locally generated PWAKEUPCHK.

## APB3 boundary parity

See [Generate APB5 check pins at legacy APB3 bridge boundaries](legacy_parity.md). Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](resize_parity.md). Runtime qualification remains NOT_RUN.
