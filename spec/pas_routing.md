# APB5 physical address space routing

Enable `PAS_ROUTING` on `apb_select` to match a target by both its inclusive address range and its physical address space (PAS). Set `PAS_MASK` per port. Bit positions follow the index `{PNSE, PPROT[1]}`.

| Mask bit | PNSE | PPROT[1] | Physical address space |
| --- | --- | --- | --- |
| 0 | 0 | 0 | Secure |
| 1 | 0 | 1 | Non-secure |
| 2 | 1 | 0 | Root |
| 3 | 1 | 1 | Realm |

For example, set `PAS_MASK('{4'b0001, 4'b1000})` to place Secure and Realm peripherals at the same address range. A port can accept several spaces. A zero mask disables selection for that port. The default mask allows all four spaces. With `PAS_ROUTING=0` (the default), the address-only decode applies.

The routing decision is made in SETUP from the requester's pins, which must remain stable through ACCESS and any wait cycles. With PAS routing enabled, an unknown PAS, an unmapped address-space pair or multiple eligible targets leaves all downstream selects low and completes ACCESS locally with PSLVERR. Request and response USER fields, waits and error responses follow the selected leg. With `ROUTE_PARITY` also enabled, the router forwards received PCTRLCHK along with the unmodified PNSE and PPROT. Local rejection uses the router's own response check bits.

For a requester without RME, supply PNSE low at the boundary. An APB3 peripheral has no PAS pins. Set the mask on its route to the spaces the integration permits before bridging to that peripheral. This decode is a VIP stimulus and routing option. System permission policy is supplied by the integration.

[Arm AMBA APB Protocol Specification IHI 0024E, §3.6](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3#page=28)
