# Parameterized pin checks

Set the instance bit `strict_pins` before releasing reset. It defaults to zero. Reset or disabling checks aborts pending obligations.

```systemverilog
  logic clk,rst_n;
  apb5_link_if #(24,32,8,0,5,0,3) bus(clk,rst_n);
  initial bus.strict_pins=1;
```

The selected transfer must progress from setup into access, persist through waits and drop PENABLE after completion. Address attributes include PNSE. Read strobes must be zero. Successful reads require known data. Tie off unused controls and configure absent USER widths to zero. Global PENABLE may be high when this port is deselected.

| Assertion | Trigger cover |
| --- | --- |
| a_wide_control | c_wide_control |
| a_wide_request | c_wide_request |
| a_wide_access | c_wide_access |
| a_wide_ready | c_wide_ready |
| a_wide_response | c_wide_response |
| a_wide_exit | c_wide_exit |

Covers count antecedent occurrences only. Runtime verification status is NOT_RUN.

## Received parity

See [Observe peer parity across APB5 setup wait and completion cycles](received_parity.md). Runtime qualification remains NOT_RUN.
