# Register behavior on the APB sparse responder

Use add_sparse_register before target startup to assign an aligned word to a field policy. The call preloads initial_value. The word must fit the address space and remain subject to [region permissions and waits](sparse_target.md). Other words retain ordinary storage behavior. This policy provides stimulus only.

| Mask | Effect on a successful access |
|---|---|
| rw | Replace selected bits with write data |
| w1c, w1s, w1t | Clear, set or toggle on a written one |
| rc, rs | Clear or set after returning the read value |
| visible | Return only these bits on reads, default all |

All masks except visible default to zero. Write masks are mutually exclusive. Bits without a write policy ignore writes. PSTRB gates every write action by byte. Read actions may overlap write fields but rc and rs must be disjoint. Visibility only affects data returned to the bus. Read actions apply to the whole accessed word even for hidden bits. Avoid read-modify-write adapters on registers with side effects.

Reads snapshot the value at setup. The side effect occurs once at completion after any waits. A rejected access has no storage effect. Bus reset restores registered words by default. Pass reset_on_bus equal to zero to retain one word unless sparse_clear_on_reset is set, in which case all registers reload their initial values after clearing the store.

~~~systemverilog
  task automatic configure(virtual apb5_link_if #(32,32,8,3,0,5,4) link);
    link.sparse_mode=1;
    link.add_sparse_region(0,4095,1,1,2);
    link.add_sparse_register('h100,32'h8000_00ff,
        .rw('h0000_ff00),.w1c('h0000_000f),.w1s('h0000_00f0),
        .w1t('h000f_0000),.rc('h8000_0000),.reset_on_bus(1));
  endtask
~~~


Runtime qualification remains NOT_RUN.
