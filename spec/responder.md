# APB4 responder

Parameterized APB target with APB5 wakeup, user fields, byte lanes and programmable wait/error responses.

## Connection

Compile sim/apb_vip.f with UVM. Use apb_responder_if on the peer side and connect external pins by name. clk is the reference clock and rst_n is asynchronous active low. The apb_responder component in apb_vip_pkg is a separate active component. Do not attach another active driver to its outputs. For non-default interface parameters, call serve directly from the testbench instead of using the default-width component.

~~~systemverilog
// In the build phase of an environment that owns a virtual interface named bus
uvm_config_db #(virtual apb_responder_if)::set(this,"peer","vif",bus);
peer = apb_vip_pkg::apb_responder::type_id::create("peer",this);
~~~

Declare peer as apb_vip_pkg::apb_responder. The enclosing test owns phase objections. In UVM, subscribe to peer.observed. In direct mode, fork bus.serve() once and consume bus.requests directly. Do not use both consumers concurrently.

## Response policy

Use apb_responder_pkg::packet for exchanges. The fields data, mask and side are 32-bit queues. Transfer ownership after posting. The default next_reply policy consumes a preloaded bus.replies entry or returns an empty zero-delay packet. Set blocking_reply only when a policy is ready to supply packets before their deadline. Missing data reads as zero. A reset cancels the in-flight task. Queue contents persist across reset so the testbench must remove stale policy entries before deassertion.

Tie omitted optional inputs low. Drive user response fields through side[0:1]. The first wait cycle is counted from SETUP. Preload a reply for a zero-wait access.

## Limits

AW 1–32, data 8/16/32, positive USER width. APB4 sequences keep their original ABI. See [extension API](extensions.md) for details. No qualification results.

## Companion API

Use a separate responder instance in place of the existing device driver. AW selects 1–32 address bits, DW selects 8, 16 or 32 data bits. UW controls user width.

Use standalone interface tasks only with the corresponding driver quiescent, reset released and an external timeout. Do not run a second service loop on the same pins.


## Extended profile

[APB5 variable-width host, parity generation and byte packing](extensions.md). The extended profile documents optional modes beyond the baseline above. Verification is deferred.


## Parameterized APB5 UVM host

See the [profile API and configuration](profiles.md). Runtime qualification is deferred.


## APB5 queued target and extended USER parity

See the [advanced mode API and configuration](modes.md). Runtime qualification is deferred.


## APB5 wide USER with queued and legacy peers

See the [combined mode API](combinations.md). Runtime qualification is deferred.


## APB5 active and passive UVM observation

See the [peer and monitor API](peer_modes.md). Runtime qualification is deferred.
