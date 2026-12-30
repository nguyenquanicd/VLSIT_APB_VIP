# APB4 access lists

Create apb_access_list_seq on the host sequencer. Use append(address, is_write, value, lanes, protection, gap) per access. Use append_bytes(address, is_write, bytes, protection) for contiguous byte arrays on little-endian targets. The sequence groups bytes into aligned A32/D32 transfers. Writes set PSTRB for each affected lane. Reads issue full aligned words with zero PSTRB. Avoid packed reads of side-effect registers.

After start returns, completed contains issued items with data, status, waits and error information. An error stops the queue by default and preserves unissued accesses. Disable stop_on_error to continue. Do not resubmit an accessed item by reference.

The approved APB4 width profile is unchanged. This extension is outside the signed baseline and has no verification results.


## Updated scope

APB4 access list plus parameterized APB4/5 target. Use a separate responder instance in place of the existing device driver. AW selects 1–32 address bits, DW selects 8, 16 or 32 data bits. UW controls user width.

AW 1–32, data 8/16/32, independent nonnegative USER widths. APB4 sequences keep their original ABI. See [responder usage](responder.md).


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

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.
