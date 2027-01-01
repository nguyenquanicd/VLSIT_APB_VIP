# APB4 · APB5 wide USER with queued and legacy peers

## Usage

Match the four USER widths on directly connected interfaces. Each 32-bit slice adds a pair of packet.side entries, address then write USER on requests, read then response USER on replies. Least significant pairs come first. Keep zero padding in the final pair. Existing 1–32 bit packet layouts are unchanged.

## Integration

AW 1–32, data 8/16/32, independent nonnegative USER widths. APB4 sequences keep their original ABI.

Use sim/apb_vip.f from the VIP root with the UVM library available. Instantiate optional interfaces explicitly. Assign one owner per driven signal and provide reset and a testbench timeout.

## Implementation

- [hdl/apb_responder_if.sv](../hdl/apb_responder_if.sv)

See [advanced modes](modes.md), [profile API](profiles.md), [earlier extensions](extensions.md), [responder](responder.md) and [transfer tasks](block_api.md).

## Status

Design reference — Arm IHI 0024E, chapter 5. Runtime qualification is NOT_RUN. Stimulus policies cannot serve as independent RTL DUTs.


## APB5 active and passive UVM observation

See the [peer and monitor API](peer_modes.md). Runtime qualification is deferred.

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](train.md).

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.

## APB3 byte writes

See [legacy byte access](legacy_bytes.md) for explicit storage windows, strobe merging and wait-state handling.

## Byte span trains

See [Combine masked byte spans in one typed APB transfer train](span_train.md). Runtime qualification remains NOT_RUN.

## Strided spans

See [Plan signed row strides for masked APB access trains](strided_rows.md). Runtime qualification remains NOT_RUN.

## Register side effects

See [Model APB register field side effects at successful access completion](register_effects.md). Runtime qualification remains NOT_RUN.

## Received parity

See [Observe peer parity across APB5 setup wait and completion cycles](received_parity.md). Runtime qualification remains NOT_RUN.

## Parity across peripheral routing

See [Route APB5 check pins with peripheral selection](parity_routing.md). Runtime qualification remains NOT_RUN.

## APB3 boundary parity

See [Generate APB5 check pins at legacy APB3 bridge boundaries](legacy_parity.md). Runtime qualification remains NOT_RUN.

## Parity across USER width adaptation

See [Carry APB5 check pins through independent USER width adapters](resize_parity.md). Runtime qualification remains NOT_RUN.

## Mixed sparse and external APB5 regions

See [Mixed sparse and external APB5 regions](mixed_regions.md). Runtime qualification remains NOT_RUN.
