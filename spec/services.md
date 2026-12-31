# APB sequenced operations

Use the same parameters as the APB5 agent. The sequence locks the sequencer for the byte interval. It aligns each address and masks partial writes with PSTRB. Reads return the selected lanes in bytes and may touch adjacent bytes. Protection and USER settings apply to each access. Inspect accesses, completed and status. Invalid or empty intervals return 3 before driving pins. A failing access is recorded but excluded from completed. The watchdog applies per access.

## Example inside a UVM task

```systemverilog
apb_profile_pkg::byte_span_seq #(32,32,8) s = new();
s.start_addr=3;
s.bytes='{1,2,3};
s.write_en=1;
s.start(agent.sequencer);
```

[APB5 implementation](../uvm/apb_profile_pkg.sv)

Runtime qualification remains deferred.

## Multi-peripheral access

See [APB routing and register access](routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

## APB3 byte writes

See [legacy byte access](legacy_bytes.md) for explicit storage windows, strobe merging and wait-state handling.

## Parameterized pin checks

Added 6 optional [pin assertions and trigger covers](wide_checks.md) for apb5_link_if. Runtime verification is deferred.

## Optional sparse storage

Enable the [sparse target](sparse_target.md) for byte storage, protection checks and per-region wait cycles. The default reply API remains available.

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
