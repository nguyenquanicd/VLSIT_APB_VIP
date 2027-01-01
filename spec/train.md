# Back-to-back APB5 accesses

Use apb_profile_pkg::train_seq on the typed source sequencer. A single grant holds PSEL across all transfers to the same peripheral. PENABLE drops for exactly one setup cycle between completed accesses. Each request has its own protection, USER fields, write direction, data and strobes. Supply distinct non-null transfer_item objects. Set strobes to zero on reads.

~~~systemverilog
  import apb_profile_pkg::*;
  task automatic issue(uvm_sequencer #(transfer_item #(24,32,65)) sqr);
    train_seq #(24,32,65) seq=new();
    transfer_item #(24,32,65) wr=new("write"),rd=new("read");
    seq.train.lead_cycles=2; seq.train.tail_cycles=1;
    seq.train.continue_on_error=1;
    wr.address='h20; wr.write=1; wr.data='h12345678; wr.strobes=4'b0101;
    wr.protection=4'h1; wr.request_user=65'h1_00000000_00000000; wr.write_user=9;
    rd.address='h20; rd.write=0; rd.data=0; rd.strobes=0;
    rd.protection=4'h1; rd.request_user=2; rd.write_user=0;
    seq.train.beats.push_back(wr); seq.train.beats.push_back(rd);
    seq.start(sqr);
  endtask
~~~

## Wake and target timing

use_wakeup defaults to one. lead_cycles and tail_cycles count idle clocks with PWAKEUP high before setup and after the last access. Set both to zero when disabling wake. Configure startup_cycles on apb5_link_if before calling target(). The default of zero keeps the existing response timing.

The target counts consecutive rising edges with PWAKEUP or PSEL asserted. An idle sample with both low or reset clears the count. The first setup counts toward startup. With startup_cycles set to three, two lead cycles and setup satisfy startup before the first access. Without advance wake, two extra wait clocks are needed for an immediately queued reply in the default mode. If `require_wakeup` is enabled, only high PWAKEUP samples provide startup credit. Response waits and startup overlap. A continuous selection keeps the target awake. Supply one response per captured setup.

For decoded wake delivery, see [APB5 routed wake-up](wake_routing.md). The requester drives the first address and protection before the lead interval and retains the last destination through the tail interval.

## Results and recovery

* completed counts bus completions including error responses. Each beat returns status, wait_cycles, read_data, read_user and response_user. Consume read payload only on successful reads.
* Status 0 means success. Status 1 indicates a slave error. Set continue_on_error to keep issuing after that response. The aggregate retains the error.
* Reset returns 2. Invalid input or unknown PSLVERR at completion returns 3. Invalid trains are rejected before issue and leave their beat objects unchanged.
* The driver watchdog bounds consecutive unready samples per beat. Zero disables this limit for trains. Status 4 means the driver forced idle after timeout. Reset the bus and flush external reply producers before reuse after timeout. This recovery abandons an incomplete access.
* Status 5 marks unissued entries of a valid train. The aggregate wait_cycles sums unready samples across the train.
* The passive monitor infers adjacency from bus samples. back_to_back qualifies previous_write. Coverage crosses the previous and current direction with wake state, response and wait count.

Use a running PCLK and a testbench timeout. Runtime qualification is deferred.

## Multi-peripheral access

See [APB routing and register access](routing.md) for per-target selects, APB3 bridges and APB4/APB5 UVM register adapters.

## Optional APB5 fields

See [independent USER widths and peripheral adaptation](user_widths.md) for zero-width channels, packet packing and truncation policies.

## APB3 byte writes

See [legacy byte access](legacy_bytes.md) for explicit storage windows, strobe merging and wait-state handling.

## Byte span trains

See [Combine masked byte spans in one typed APB transfer train](span_train.md). Runtime qualification remains NOT_RUN.

## Strided spans

See [Plan signed row strides for masked APB access trains](strided_rows.md). Runtime qualification remains NOT_RUN.

## Register side effects

See [Model APB register field side effects at successful access completion](register_effects.md). Runtime qualification remains NOT_RUN.

## Received parity

See [Observe peer parity across APB5 setup wait and completion cycles](received_parity.md). Runtime qualification remains NOT_RUN.
