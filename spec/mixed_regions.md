# Mixed sparse and external APB5 regions

Use one apb5_link_if target with sparse_mode enabled. Register built-in regions with add_sparse_region and ticketed regions with add_external_region. Both APIs use disjoint inclusive address ranges, read and write permissions, a wait minimum and an optional protection filter over {PNSE, PPROT}. The aligned bus word must fit entirely in one region. Malformed, unmapped and forbidden requests complete with PSLVERR before a ticket is published.

```systemverilog
apb5_link_if #(32,32,8,3,0,5,4) link(clk,rst_n);
initial begin
  link.sparse_mode=1;
  link.add_sparse_region(32'h1000,32'h1fff,1,1);
  link.add_external_region(32'h2000,32'h2fff,1,0,2);
  link.target();
end
initial begin
  link.external_request_t req;
  link.response_t rsp;
  forever begin
    link.external_requests.get(req);
    rsp='0;
    rsp.data=32'h11223344;
    if(!link.reply_region(req.ticket,rsp) && rst_n)
      $error("APB5 response ticket is no longer active");
  end
end
```

The ticket includes the SETUP snapshot, including USER, protection and byte strobes. The target holds PREADY low until the ticket is answered and the region, response and wakeup wait conditions permit completion. reply_region rejects duplicate, stale, unknown and unissued tickets. Reset cancels the active ticket and clears unconsumed requests. Built-in register side effects apply only to successful local accesses. The original captured and pending FIFO API remains available when sparse_mode is disabled.

See [Arm AMBA APB, transfer wait states](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3#page=21) and [error responses](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3#page=25).

Runtime qualification remains NOT_RUN.
