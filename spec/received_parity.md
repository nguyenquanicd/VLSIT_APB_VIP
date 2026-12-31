# Observe APB5 parity at the receiver

Wire each rx_ check signal to the CHK pin received at the point being observed. The existing CHK outputs generate local odd parity and can drive the other side. Connect the receive inputs independently when checking a transported link. Enable only the groups actually connected by setting parity_check_enable. The default mask is zero.

The live parity_faults mask compares received pins with the parity computed from the observed data and controls. An unknown or mismatched CHK bit raises its enabled group. Check timing follows [Arm IHI 0024E Table 5-1](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3%3Ftoken%3D#page=40). All PWDATA check lanes participate on a selected write regardless of PSTRB. Read data and read USER are checked at a completed read. Zero-width USER fields do not participate.

| Bit | Received check signal |
|---|---|
| 0–3 | PADDRCHK, PCTRLCHK, PSELCHK, PENABLECHK |
| 4–6 | PWDATACHK, PSTRBCHK, PWAKEUPCHK |
| 7–8 | PAUSERCHK, PWUSERCHK |
| 9–11 | PREADYCHK, PRDATACHK, PSLVERRCHK |
| 12–13 | PRUSERCHK, PBUSERCHK |

The typed transfer monitor ORs these bits from setup through completion, including wait cycles. It publishes the mask on the observed item, marks the item malformed and reports status 3 on a completed transfer with a parity fault. Use the live mask to observe PSEL or PWAKEUP parity outside a decoded transfer. This diagnostic changes the published observation only. It neither drives an error response nor changes the request or response data.

The example enables the three response groups present when USER fields are omitted. Connect its peer checks to the actual responder outputs. PWDATACHK illustrates an outgoing parity connection.

~~~systemverilog
  logic pclk,presetn;
  wire [3:0] peer_prdatachk,local_pwdatachk;
  wire peer_preadychk,peer_pslverrchk;
  apb5_link_if #(32,32,0) bus(pclk,presetn);
  assign local_pwdatachk=bus.pwdatachk;
  assign bus.rx_prdatachk=peer_prdatachk;
  assign bus.rx_preadychk=peer_preadychk;
  assign bus.rx_pslverrchk=peer_pslverrchk;
  initial bus.parity_check_enable=14'h0e00;
~~~


Runtime qualification remains NOT_RUN.

## Parity across peripheral routing

See [Route APB5 check pins with peripheral selection](parity_routing.md). Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](resize_parity.md). Runtime qualification remains NOT_RUN.
