# Strided APB spans

Call append_rows on a span_train_seq with direction, first row address, signed byte stride between row starts, bytes per row, flattened payload and optional mask (pass an empty queue to enable all bytes). Protection, request USER and write USER follow append_span. Each row becomes an independent [span](span_train.md) with its own offset and completion entry. Read placeholders determine the size. Use a whole number of nonempty rows and a byte mask only for writes.

A negative stride descends in address while preserving ascending byte order within each row. Zero repeats the access at one address. Rows may overlap. Invalid arguments or address overflow invalidate the train before issue. A fully disabled row adds a result range but no APB access. The example writes two descending rows, then reads them in reverse row order.

~~~systemverilog
  import apb_profile_pkg::*;
  task automatic example(uvm_sequencer #(transfer_item #(24,32,8,12,4,0,8)) sqr);
    span_train_seq #(24,32,8,12,4,0,8) s=new();
    if(!s.append_rows(1,'h121,-16,3,'{1,2,3,4,5,6},'{1,0,1,1,1,1},1,'habc,3)) return;
    if(!s.append_rows(0,'h111,16,3,'{0,0,0,0,0,0},{},1,'h123,0)) return;
    s.start(sqr);
  endtask
~~~


Runtime qualification remains NOT_RUN.
