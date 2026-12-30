# APB4 · APB5 variable-width host, parity generation and byte packing

## API

Instantiate apb5_link_if #(AW,DW,UW). Call idle before access or access_bytes. The latter aligns each request, steers PSTRB and extracts byte lanes on reads. Status 1 indicates PSLVERR, 2 reset and 3 an address overflow. The check outputs use odd parity per octet or control group, including PNSE and user fields. Only consume checks when the corresponding signals are valid.

## Integration limits

AW and UW are 1–32, DW is 8/16/32. Keep the original APB4 agent for existing A32/D32 sequences.

Use the updated sim/apb_vip.f from the repository root with UVM compiled first. Additional standalone interfaces and modules require explicit instantiation. The default UVM agent does not automatically enable them. Run standalone tasks only while their pins have no other active driver. Provide external reset and timeout handling.

## Source map

- [hdl/apb_advanced.sv](../hdl/apb_advanced.sv)
- [hdl/apb_responder_if.sv](../hdl/apb_responder_if.sv)
- [hdl/apb_if.sv](../hdl/apb_if.sv)

## Reference and evidence

Design reference — Arm IHI 0024E, chapter 5. Development source only. Simulation, conformance, coverage, mutation and independent RTL qualification are NOT_RUN. Never substitute these stimulus utilities for a separately sourced RTL DUT.


## Parameterized APB5 UVM host

See the [profile API and configuration](profiles.md). Runtime qualification is deferred.
