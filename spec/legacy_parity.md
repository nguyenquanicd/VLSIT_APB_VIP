# APB3 boundary parity

Enable `EMIT_CHECKS` on an APB3 bridge that connects to an APB5 parity link. The APB3 requester adapter generates the request checks after mapping the legacy signals. The ordinary and read-modify-write peripheral adapters generate the response checks from the actual APB5-side ready, error, data and USER values they produce. This covers normal responses, locally rejected operations and completed read-modify-write accesses.

Connect `apb_select` with `ROUTE_PARITY=1` when the fabric owns the check wiring between links. With check emission enabled, keep the bridge as the sole driver of its applicable check inputs. Leave the option disabled when the harness already drives those pins.

Parity generated at a bridge boundary covers the APB5 path from that boundary onward in the direction of travel. APB3 wires carry no check bits. Enable checking at the APB5 receivers to observe mismatches. The legacy address windows and storage requirements for read-modify-write still apply.

The example uses an APB3 requester and two legacy peripheral styles on the same APB5 parity fabric. Wire the APB3 inputs and outputs to the desired harness endpoints.


~~~systemverilog

  logic clk,rst_n,psel,penable,pwrite;
  logic [23:0] paddr;
  logic [31:0] pwdata;
  wire pready,pslverr;
  wire [31:0] prdata;
  wire [1:0] selected;
  wire decode_error;
  wire [1:0] legacy_ready,legacy_error,sel,en,wr;
  wire [1:0][23:0] addr;
  wire [1:0][31:0] wdata,rdata;
  apb5_link_if #(24,32,8,12,4,0,9) source(clk,rst_n),leaves[2](clk,rst_n);
  apb3_requester #(.AW(24),.DW(32),.EMIT_CHECKS(1)) legacy_source
    (source,psel,penable,pwrite,paddr,pwdata,pready,pslverr,prdata);
  apb_select #(.N(2),.AW(24),.DW(32),.AUW(12),.WUW(4),.RUW(0),.BUW(9),
    .LOW('{0,4096}),.HIGH('{4095,8191}),.ROUTE_PARITY(1))
    fabric(source,leaves,selected,decode_error);
  apb3_peripheral #(.AW(24),.DW(32),.EMIT_CHECKS(1)) plain
    (leaves[0],sel[0],en[0],wr[0],addr[0],wdata[0],legacy_ready[0],legacy_error[0],rdata[0]);
  apb3_rmw_peripheral #(.AW(24),.DW(32),.FIRST('{25'h1000}),
    .LIMIT('{25'h1800}),.EMIT_CHECKS(1)) rmw
    (leaves[1],sel[1],en[1],wr[1],addr[1],wdata[1],legacy_ready[1],legacy_error[1],rdata[1]);

~~~


Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](resize_parity.md). Runtime qualification remains NOT_RUN.
