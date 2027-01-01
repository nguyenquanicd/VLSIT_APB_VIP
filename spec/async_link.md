# APB5 across independent PCLK domains

Instantiate `apb5_async_link` between two `apb5_link_if` instances with matching address, data and independent USER widths. Each interface keeps its own PCLK and reset. The bridge accepts one transfer at a time. It captures the upstream SETUP payload and issues a local SETUP followed by ACCESS on the downstream clock. It holds upstream PREADY low until the downstream response crosses back. Back-to-back requests still have a separate SETUP on each bus.

~~~systemverilog
apb5_link_if #(24,32,8,12,4,0,9) host(host_clk,host_reset_n);
apb5_link_if #(24,32,8,12,4,0,9) leaf(leaf_clk,leaf_reset_n);
wire clock_wake;

apb5_async_link #(.AW(24),.DW(32),.AUW(12),.WUW(4),.RUW(0),.BUW(9),
                 .ROUTE_PARITY(1)) crossing(host,leaf,clock_wake);
~~~

The bridge uses a toggle handshake in each direction. The request bundle preserves address, write data, strobes, PPROT, PNSE and the request USER fields until the response acknowledges the transfer. The response bundle holds PRDATA, PSLVERR and the response USER fields for upstream ACCESS completion. This is a simulation interconnect model. Physical CDC implementation and signoff remain separate.

## Wake-up

`wake_request` is registered on upstream PCLK. It indicates an upstream wake request, SETUP or a transfer in progress, even when downstream PCLK is stopped. Use it as a request input to the downstream clock-control fixture. When the destination starts clocking, the bridge synchronizes that indication to PWAKEUP. For a pending request, the destination also asserts PWAKEUP for a local clock cycle before SETUP and holds it through completion. The upstream PREADY wait includes clock startup and any destination wait states.

## Parity and reset

Set `ROUTE_PARITY=1` when the bench wires the externally received request and response CHK fields. The bridge carries request address, control, data, strobe and USER checks with the payload. It returns read data, error and USER checks and the completion PREADY check from the destination. PSEL, PENABLE and PWAKEUP checks reflect the locally generated levels. During upstream wait states or a local error, the bridge generates local response checks. Zero-width USER fields use zero placeholders. Check timing and parity on each leg independently.

Asserting either reset clears the mailboxes and cancels in-flight state. In release, each PCLK domain restarts through its own two-clock reset release. An upstream ACCESS left without an accepted request completes with local PSLVERR while the upstream interface remains out of reset. If a downstream write completed before reset, its peripheral side effects remain committed. Reset or recovery does not trigger an automatic replay.

Size the upstream watchdog to cover both clock domains, the wake lead and completer waits. Runtime qualification remains NOT_RUN.

[Arm AMBA APB Protocol Specification, IHI 0024E, transfer phases, wake-up and USER signaling](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3#page=29)
