# APB5 routed wake-up

Set `ROUTE_WAKEUP=1` on `apb_select` to deliver PWAKEUP to the unique target matching the upstream address and, if enabled, the Physical Address Space. The default broadcasts the upstream wake signal. Routed wake works before PSEL, during setup and access, and after completion while the requester holds the address and protection. An unmapped, unknown or ambiguous decode wakes no target.

The router samples the wake request on the rising edge of upstream PCLK. Downstream PWAKEUP changes after that edge, so a same-clock completer samples it on the following rising edge. Include that cycle when budgeting advance wake. PSEL routing and the response multiplexer retain their existing timing. Use the same PCLK for the requester and router. A downstream clock controller or independently gated completer needs sufficient lead time to observe setup after its clock becomes active.

For standalone requester transfers, set `wake_lead_cycles` and `wake_tail_cycles` on `apb5_link_if`. These settings also apply to typed single accesses and byte-span accesses that use the same task. Typed trains use their own `lead_cycles` and `tail_cycles`. The requester presents the first address and protection with the leading wake and retains the final destination during the tail. It holds wake through setup, wait cycles and completion. Size the transaction watchdog to include both idle intervals.

With `ROUTE_PARITY=1`, the active leg receives the upstream PWAKEUPCHK sampled with its wake request. Legs with PWAKEUP low receive locally generated check bits. Sampled corruption on an active wake reaches the destination. For faults on suppressed or inactive upstream wake, check parity on the upstream interface.

[Arm AMBA APB Protocol Specification, IHI 0024E §3.7](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3%3Ftoken%3D#page=29)

Runtime qualification remains NOT_RUN.
