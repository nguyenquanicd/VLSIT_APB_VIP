# APB parameterized UVM integration

AW, DW and UW match the responder interface. USER fields above 32 bits are packed in successive low-to-high pairs of side words. Address and write USER form request pairs. Read and response USER form reply pairs. The typed APB5 source remains in apb_profile_pkg.

Import uvm_pkg. Set the exact same parameter tuple on the interface, virtual interface and responder. Call connect_peer during build. The existing unparameterized responder class retains its factory name and default dimensions. The typed wrapper exposes the same observed and response policy methods.

## Integration example

~~~systemverilog
typedef apb_vip_pkg::apb_typed_responder #(24,16,65) peer_t;
typedef virtual apb_responder_if #(24,16,65) bus_t;
peer_t peer;
function void connect_peer(uvm_component env,bus_t bus);
  uvm_config_db #(bus_t)::set(env,"peer","vif",bus);
  peer=peer_t::type_id::create("peer",env);
endfunction
~~~

The example is a compilation reference. Runtime qualification is deferred.

## APB5 consecutive transfers

See [mixed reads and writes, wake timing and target startup](train.md).

## Multi-peripheral access

See [APB routing and register access](routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.

## Byte span trains

See [Combine masked byte spans in one typed APB transfer train](span_train.md). Runtime qualification remains NOT_RUN.
