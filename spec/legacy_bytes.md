# APB5 byte writes to APB3 storage

Use apb3_rmw_peripheral at a legacy leaf of [apb_select](routing.md) for ordinary readable and writable storage with exclusive ownership. The port order matches apb3_peripheral. The original bridge retains its combinational full-word policy. Both modules are in hdl/apb_advanced.sv.

## Choosing address windows

Each FIRST and LIMIT pair describes a half-open byte interval in the address space seen at the selected leaf. The arrays contain WINDOWS entries of AW+1 bits so the limit can equal the size of the address space. The default empty interval permits no implicit reads. A partial write must be naturally aligned and its entire bus word must fit a single permitted interval. Use disjoint decode windows at the fabric. Keep each permitted interval within the corresponding peripheral.

Do not include write-only registers, FIFOs, read-to-clear or write-one-to-clear fields, hardware-updated counters or storage shared with another writer. The bridge has no atomic lock. Both read and write permission must already be established for any enabled interval. APB3 has no downstream USER or protection fields. Enforce access policy upstream. Read and response USER outputs are zero.

## Timing and failure handling

The bridge registers the upstream SETUP on PCLK. An ordinary read or full write incurs one downstream SETUP followed by ACCESS and any wait states. A sparse write keeps upstream PREADY low through the downstream read, merges enabled bytes from PWDATA into PRDATA and starts a new write SETUP. Each strobe bit i selects byte i counting from the least significant byte. PSEL stays high between the read and write while PENABLE returns low for SETUP.

| Input or result | Behavior |
|---|---|
| Zero write strobes inside a permitted word | Local success without selecting the APB3 device |
| Partial or zero strobes outside a permitted word | Local PSLVERR without downstream selection |
| Unknown address, direction or strobes, or nonzero read strobes | Local PSLVERR |
| Read error or unknown bit in the merged word | PSLVERR and no follow-up write |
| Successful merge | Complete upstream when the APB3 write finishes and propagate its error |

An unknown bit from PRDATA in a byte being replaced has no effect. The bridge waits for a definite PREADY. Keep upstream signals stable through completion and share reset with the target. Reset cancels bridge state. It cannot undo completed peripheral accesses. Budget both transfers and all waits in the requester watchdog. A multiword byte interval can partially complete. Use the upstream monitor for RAL prediction so the internal read does not appear as another requester operation.

## Example

Supply the clock, reset and an APB3 target. With the first permitted region below, update_bytes generates masked writes to 1000h and 1004h. The first changes the upper two bytes and the second changes the lower two. Each needs its own read and write. Run the example with one owner of the upstream link after initialization.

~~~systemverilog
  logic clk,rst_n;
  apb5_link_if #(24,32,8,12,16,0,4) bus(clk,rst_n);
  wire psel,penable,pwrite;
  logic pready,pslverr;
  wire [23:0] paddr;
  wire [31:0] pwdata;
  logic [31:0] prdata;
  apb3_rmw_peripheral #(.AW(24),.DW(32),.WINDOWS(2),
    .FIRST('{25'h1000,25'h4000}),.LIMIT('{25'h1800,25'h4100}))
    leaf(bus,psel,penable,pwrite,paddr,pwdata,pready,pslverr,prdata);
  task automatic update_bytes();
    logic [7:0] data_q[$];
    int status;
    data_q='{8'h11,8'h22,8'h33,8'h44};
    bus.access_bytes(1,24'h1002,data_q,status);
    if(status) $error("Byte write failed with status %0d",status);
  endtask
~~~

Source implementation only. Runtime qualification remains pending.

## APB3 boundary parity

See [Generate APB5 check pins at legacy APB3 bridge boundaries](legacy_parity.md). Runtime qualification remains NOT_RUN.
