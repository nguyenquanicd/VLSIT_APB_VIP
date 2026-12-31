# APB4 responder

Parameterized APB target with APB5 wakeup, user fields, byte lanes and programmable wait/error responses.

## Connection

Compile sim/apb_vip.f with UVM. Use apb_responder_if on the peer side and connect external pins by name. clk is the reference clock and rst_n is asynchronous active low. The apb_responder component in apb_vip_pkg is a separate active component. Do not attach another active driver to its outputs. For non-default widths see the parameterized UVM integration guide.

~~~systemverilog
// In the build phase of an environment that owns a virtual interface named bus
uvm_config_db #(virtual apb_responder_if)::set(this,"peer","vif",bus);
peer = apb_vip_pkg::apb_responder::type_id::create("peer",this);
~~~

Declare peer as apb_vip_pkg::apb_responder. The enclosing test owns phase objections. In UVM, subscribe to peer.observed. In direct mode, fork bus.serve() once and consume bus.requests directly. Do not use both consumers concurrently.

## Response policy

Use apb_responder_pkg::packet for exchanges. The fields data, mask and side are 32-bit queues. Transfer ownership after posting. The default next_reply policy consumes a preloaded bus.replies entry or returns an empty zero-delay packet. Set blocking_reply only when a policy is ready to supply packets before their deadline. Missing data reads as zero. A reset cancels the in-flight task. Legacy queue contents persist by default. Set flush_on_reset to discard stale policy entries.

Tie omitted optional inputs low. Drive user response fields through side[0:1]. The first wait cycle is counted from SETUP. Preload a reply for a zero-wait access.

## Limits

AW 1–32, data 8/16/32, independent nonnegative USER widths. APB4 sequences keep their original ABI. See [extension API](extensions.md) for details. No qualification results.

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


## Reactive access policy

The SETUP observation opens the ticket. Supply response data, user sidebands, delay and error before the initiator watchdog expires. The target holds PREADY low while awaiting the policy.

Set bus.ticket_mode before starting serve. The default is FIFO. When ticket mode is enabled, respond once to each published packet whose needs_reply flag is set. Use the original handle delivered through peer.observed or bus.requests. Keep all published packets read-only. A missing reply waits until reset. A response submitted with post cannot resolve a ticket.

~~~systemverilog
// In a subscriber with access to peer and the observed request q
apb_responder_pkg::packet r = new();
r.data.push_back(32'h12);
if (q.needs_reply && !peer.reply_to(q,r))
  $warning("Stale or duplicate request");
~~~

reply_to returns zero for a foreign, duplicate, stale or unissued handle. It copies an accepted response before returning. Reset revokes outstanding tickets and their answers even when legacy queues persist. Direct interfaces provide the same reply_to function.

### Reset and ownership

Each observation is a packet snapshot with a monotonically increasing ticket and the current reset epoch. The UVM post method copies its argument. Configure flush_on_reset before service to discard pending requests and queued responses at an asserted reset during service. This includes any keyed policies, AXI read replies, UART mirror or USB endpoint queues present in this interface. Configuration tables and mapped storage remain separate. The default retains queued traffic. Direct users can call discard_queued while service is quiescent. Runtime qualification remains deferred.


## Parameterized UVM integration

AW, DW and UW match the responder interface. USER fields above 32 bits are packed in successive low-to-high pairs of side words. Address and write USER form request pairs. Read and response USER form reply pairs. The typed APB5 source remains in apb_profile_pkg.

See [interface types and example](typed_uvm.md).

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](train.md).

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.

## Optional sparse storage

Enable the [sparse target](sparse_target.md) for byte storage, protection checks and per-region wait cycles. The default reply API remains available.
