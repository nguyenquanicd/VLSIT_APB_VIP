# Optional sparse target

Use apb5_link_if.target() with sparse_mode set before startup. Keep the default mode for application-driven captured and pending mailboxes. In sparse mode the interface builds the response from the setup sample and commits selected PSTRB bytes only on a successful selected access edge. The aligned bus word must fit one region even for a partial write. Reads require zero strobes. Unknown selected data, unknown address or strobes, bad alignment and permission failures produce PSLVERR.

The protection key is {PNSE,PPROT}. The example permits writes to the first region only when PPROT[1] is clear. Set sparse_ruser and sparse_buser to supply response metadata. Absent USER fields are driven to zero. Region waits and startup_cycles can overlap. Both conditions must expire before PREADY.

```systemverilog
  logic clk,rst_n;
  apb5_link_if #(32,32,8,3,0,5,4) link(clk,rst_n);
  initial begin
    link.sparse_mode=1;
    link.startup_cycles=3;
    link.add_sparse_region(0,4095,1,1,2,4'b0010,0);
    link.add_sparse_region(4096,8191,1,0,0);
    link.sparse_bytes[4096]=8'h42;
    link.sparse_ruser=5'h1f;
    link.target();
  end
```

## Region and reset policy

Call add_sparse_region before starting the target. Arguments are inclusive low and high addresses, read and write permissions, extra wait cycles, optional protection mask and expected value. Only masked bits must match. Regions must be disjoint. A transfer outside the configured regions fails. With no regions the full address range permits reads and writes with zero extra waits.

Preload sparse_bytes by byte address. Unwritten locations read sparse_fill, initially zero. Reset aborts pending work. Storage persists unless sparse_clear_on_reset is enabled, which clears preloads too when starting under reset. Cumulative sparse_reads, sparse_writes and sparse_errors count completed operations.

This optional storage policy supplies stimulus. Runtime verification with independent RTL remains NOT_RUN.

## Register side effects

See [Model APB register field side effects at successful access completion](register_effects.md). Runtime qualification remains NOT_RUN.

## Mixed sparse and external APB5 regions

See [Mixed sparse and external APB5 regions](mixed_regions.md). Runtime qualification remains NOT_RUN.
