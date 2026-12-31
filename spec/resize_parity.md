# Parity across USER width adaptation

Set `ROUTE_PARITY=1` on `apb_user_resize` when the adapter owns the check wiring between two APB5 links. Use it with or without the parity-enabled selection fabric. Address and data widths must still match between the two links. The adapter routes check bits for unchanged request and response fields. USER fields keep their received checks when their widths match and generate new checks from their outgoing values when their widths differ. This includes padding, truncation and absent fields.

A locally rejected request uses the computed PSELCHK and PENABLECHK for its inactive downstream leg. The adapter generates checks for its local ready, error, data and USER responses. If response truncation changes PSLVERR, the adapter recomputes that check bit. The existing loss indications and rejection policy remain available.

Enable checking at both sides as appropriate. A mismatch on an incoming transformed field is observable at its receiving interface before the field is resized. The new check bits cover the outgoing field. Leave the option disabled when the harness owns the corresponding received check wires.

The example connects a router leaf with nonuniform USER widths to a peripheral link with both absent and wider fields.


~~~systemverilog

  logic clk,rst_n;
  wire request_loss,response_loss,decode_error;
  wire [1:0] selected;
  apb5_link_if #(24,32,0,13,8,5,0) source(clk,rst_n),leaves[2](clk,rst_n);
  apb5_link_if #(24,32,0,8,0,12,9) native_port(clk,rst_n);
  apb_select #(.N(2),.AW(24),.DW(32),.UW(0),.AUW(13),.WUW(8),.RUW(5),.BUW(0),
    .LOW('{0,4096}),.HIGH('{4095,8191}),.ROUTE_PARITY(1))
    fabric(source,leaves,selected,decode_error);
  apb_user_resize #(.ROUTE_PARITY(1)) resize
    (leaves[0],native_port,request_loss,response_loss);

~~~


Runtime qualification remains NOT_RUN.
