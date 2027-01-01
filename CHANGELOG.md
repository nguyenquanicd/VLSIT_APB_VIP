# Changelog of apb_vip

## 0.1.0 - 2026-12-30

- spec_rev: `ARM IHI 0024C (ID042910), APB v2.0`, profile `PROF-01`
- Generated from the VIP specification: 24 check(s), 67 self-test(s).
- Added, changed, and removed requirement IDs: **TODO** at release (VDOC-03).

## Unreleased

Added opt-in PWAKEUP qualification for PREADY on wide and compact APB5 completers.

Added registered address- and PAS-directed PWAKEUP routing, matched wake parity, and wake lead and tail timing for direct APB5 accesses. block API

APB4 access lists and packed byte transfers. Verification deferred.


## Responder extension

Parameterized APB target with APB5 wakeup, user fields, byte lanes and programmable wait/error responses. [Integration and limitations](spec/responder.md). Verification deferred.


## Unreleased extended profile

APB5 variable-width host, parity generation and byte packing. See [integration notes](spec/extensions.md).


## Parameterized APB5 UVM host

See the [profile API and configuration](spec/profiles.md). Runtime qualification is deferred.


## APB5 queued target and extended USER parity

See the [advanced mode API and configuration](spec/modes.md). Runtime qualification is deferred.


## APB5 wide USER with queued and legacy peers

See the [combined mode API](spec/combinations.md). Runtime qualification is deferred.


## APB5 active and passive UVM observation

See the [peer and monitor API](spec/peer_modes.md). Runtime qualification is deferred.


## APB5 setup through completion

See the [decoded transfer API](spec/monitor.md). Clone any published transaction before retaining or modifying it. Runtime qualification is deferred.


## Constrained stimulus and functional coverage

See [sequence classes and monitor coverage](spec/stimulus.md). Runtime qualification remains deferred.


## Sequenced operations

See [multi-step UVM operations](spec/services.md) for command fields and an example.


## APB5 access stability

The monitor compares address, direction, protection, request USER and strobes to setup throughout access and waits. Write data and write USER are compared only on writes. Unknown control, nonzero read strobes and unknown completion error are reported as malformed. Status 3 marks malformed completion. Reset and timeout retain their own status.

Runtime qualification remains deferred.


## Reactive access policy

The SETUP observation opens the ticket. Supply response data, user sidebands, delay and error before the initiator watchdog expires. The target holds PREADY low while awaiting the policy.

See [response policy and reset behavior](spec/responder.md).


## Parameterized UVM integration

AW, DW and UW match the responder interface. USER fields above 32 bits are packed in successive low-to-high pairs of side words. Address and write USER form request pairs. Read and response USER form reply pairs. The typed APB5 source remains in apb_profile_pkg.

See [interface types and example](spec/typed_uvm.md).

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](spec/train.md).

## Multi-peripheral access

See [APB routing and register access](spec/routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

Both register adapters translate UVM_WRITE and UVM_BURST_WRITE to writes. The register map supplies one bus operation at a time.

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](spec/user_widths.md) for zero-width channels, packet packing and truncation policies.

## APB3 byte writes

See [legacy byte access](spec/legacy_bytes.md) for explicit storage windows, strobe merging and wait-state handling.

## Parameterized pin checks

Added 6 optional [pin assertions and trigger covers](spec/wide_checks.md) for apb5_link_if. Runtime verification is deferred.

## Optional sparse storage

Enable the [sparse target](spec/sparse_target.md) for byte storage, protection checks and per-region wait cycles. The default reply API remains available.

## Byte span trains

See [Combine masked byte spans in one typed APB transfer train](spec/span_train.md). Runtime qualification remains NOT_RUN.

## Strided spans

See [Plan signed row strides for masked APB access trains](spec/strided_rows.md). Runtime qualification remains NOT_RUN.

## Register side effects

See [Model APB register field side effects at successful access completion](spec/register_effects.md). Runtime qualification remains NOT_RUN.

## Received parity

See [Observe peer parity across APB5 setup wait and completion cycles](spec/received_parity.md). Runtime qualification remains NOT_RUN.

## Parity across peripheral routing

See [Route APB5 check pins with peripheral selection](spec/parity_routing.md). Runtime qualification remains NOT_RUN.

## APB3 boundary parity

See [Generate APB5 check pins at legacy APB3 bridge boundaries](spec/legacy_parity.md). Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](spec/resize_parity.md). Runtime qualification remains NOT_RUN.

## Mixed sparse and external APB5 regions

See [Mixed sparse and external APB5 regions](spec/mixed_regions.md). Runtime qualification remains NOT_RUN.

## APB5 physical address space routing

Optional per-target PAS masks for overlapping address windows and local error completion on rejected routes. See [PAS routing](spec/pas_routing.md).
