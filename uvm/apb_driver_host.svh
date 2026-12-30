/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Host driver of the apb VIP. Starts transfers from sequence items.
 */

class apb_driver_host extends vlsit_vip_driver_base #(apb_item, apb_cfg);

  `uvm_component_utils(apb_driver_host)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Drives every signal of this role to its reset value (VDRV-03). Values: specification Section
  // 4.3.
  // Initial and asynchronous reset only (VIFC-04).
  virtual task reset_signals();
    cfg.vif.psel = '0;
    cfg.vif.penable = '0;
    cfg.vif.paddr = '0;
    cfg.vif.pwrite = '0;
    cfg.vif.pwdata = '0;
    cfg.vif.pstrb = '0;
    cfg.vif.pprot = '0;
  endtask

  // Marks the item in flight as aborted by reset (VDRV-03).
  virtual function void abort_item();
    if (req != null) begin
      req.status = VIP_STATUS_ABORTED_BY_RESET;
      req.end_time = $time;
    end
  endfunction

  // A response or reset closes the handshake. Timed drives use clocking blocks.
  protected logic [31:0] held_addr, held_data;
  protected logic [2:0] held_prot;
  protected logic held_dir;

  virtual task wait_reset_release();
    super.wait_reset_release();
    held_addr = '0;
    held_data = '0;
    held_prot = '0;
    held_dir = 0;
    @(cfg.vif.host_cb);
  endtask

  protected function logic [31:0] inactive(logic [31:0] prev);
    case (cfg.idle_value)
      VIP_IDLE_ZERO: return '0;
      VIP_IDLE_HOLD: return prev;
      VIP_IDLE_RANDOM: return $urandom();
      default: return 'x;
    endcase
  endfunction

  protected task idle(apb_inj_e fault = APB_INJ_NONE);
    logic [31:0] attr_idle;
    attr_idle = inactive({29'b0,held_prot});
    cfg.vif.host_cb.psel <= fault == PSEL_X ? 1'bx : 1'b0;
    cfg.vif.host_cb.penable <= fault == PENABLE_X ? 1'bx : 1'b0;
    cfg.vif.host_cb.pwrite <= held_dir;
    cfg.vif.host_cb.pstrb <= '0;
    cfg.vif.host_cb.paddr <= fault == PADDR_IDLE_HOLD ? held_addr ^ 32'd1 : inactive(held_addr);
    cfg.vif.host_cb.pwdata <= inactive(held_data);
    cfg.vif.host_cb.pprot <= attr_idle[2:0];
  endtask

  protected task drive_fields(bit access_phase);
    logic [31:0] a, d;
    logic [3:0] st;
    logic [2:0] pr;
    logic wr;
    a = req.addr;
    wr = req.write;
    st = wr ? req.strb : '0;
    d = req.wdata;
    pr = req.prot;
    if (!access_phase) begin
      case (req.inj)
        PWRITE_X: wr = 1'bx;
        PADDR_X: a[0] = 1'bx;
        PPROT_X: pr[0] = 1'bx;
        PSTRB_X: st[0] = 1'bx;
        PSTRB_READ_ZERO: st[0] = 1;
        default: ;
      endcase
    end else begin
      case (req.inj)
        PADDR_STABLE: a[0] = ~a[0];
        PWRITE_STABLE: wr = 1;
        PPROT_STABLE: pr[0] = ~pr[0];
        PSTRB_STABLE: st[0] = ~st[0];
        PWDATA_STABLE: d[0] = ~d[0];
        PWDATA_X: d[0] = 1'bx;
        default: ;
      endcase
    end
    cfg.vif.host_cb.psel <= 1;
    cfg.vif.host_cb.penable <= access_phase;
    cfg.vif.host_cb.pwrite <= wr;
    cfg.vif.host_cb.paddr <= a;
    cfg.vif.host_cb.pwdata <= (wr === 1'b1) ? d : inactive(held_data);
    cfg.vif.host_cb.pstrb <= st;
    cfg.vif.host_cb.pprot <= pr;
    if (access_phase) begin
      held_dir = wr;
      held_addr = a;
      if (wr) held_data = d;
      held_prot = pr;
    end
  endtask

  // item_done acknowledges terminal ACCESS or explicit abort, never SETUP.
  virtual task get_and_drive();
    int unsigned gaps;
    bit drop_wait;
    req = null;
    seq_item_port.try_next_item(req);
    if (req == null) begin
      idle();
      @(cfg.vif.host_cb);
      return;
    end
    item_in_flight = 1;
    pre_drive(req);
    if (req.inj inside {PREADY_X,PSLVERR_X,PRDATA_VALID,PSLVERR_QUIET,PREADY_LATENCY,APB_INJ_022})
      `uvm_fatal("APB_VIP_CFG", "Non-requester fault sent to host driver")
    if ((req.inj inside {PSTRB_READ_ZERO,PWRITE_STABLE}) && req.write)
      `uvm_fatal("APB_VIP_CFG", "Selected injection requires a read")
    if (req.inj inside {PSTRB_X,PSTRB_STABLE,PWDATA_STABLE,PWDATA_X} && !req.write)
      `uvm_fatal("APB_VIP_CFG", "Selected injection requires a write")
    if (req.inj inside {PWDATA_STABLE,PWDATA_X} && !req.strb[0])
      `uvm_fatal("APB_VIP_CFG", "Data injection requires lane zero")
    if (req.inj == PADDR_IDLE_HOLD && cfg.idle_value != VIP_IDLE_HOLD)
      `uvm_fatal("APB_VIP_CFG", "Idle-hold injection needs HOLD policy")
    gaps = cfg.zero_delays ? 0 : req.gap_cycles;
    repeat (gaps) begin
      idle();
      @(cfg.vif.host_cb);
    end
    if (req.inj inside {PSEL_X,PENABLE_X,PENABLE_ENTRY}) begin
      idle();
      @(cfg.vif.host_cb);
      if (req.inj != PENABLE_ENTRY) begin
        idle(req.inj);
        @(cfg.vif.host_cb);
      end
    end
    req.start_time = $time;
    req.wait_count = 0;
    req.malformed = 0;
    if (req.inj != PENABLE_ENTRY) begin
      drive_fields(0);
      @(cfg.vif.host_cb);
      if (req.inj == PENABLE_SETUP) @(cfg.vif.host_cb);
    end
    drive_fields(1);
    drop_wait = 0;
    forever begin
      @(cfg.vif.host_cb);
      if (cfg.vif.host_cb.pready === 1'b1) break;
      if (cfg.vif.host_cb.pready === 1'b0) begin
        req.wait_count++;
        if (req.inj == PSEL_WAIT) begin
          drop_wait = 1;
          break;
        end
      end
    end
    if (req.inj == PSEL_WAIT && !drop_wait)
      `uvm_error("APB_VIP_INJECTION", "Peer did not supply the required wait")
    req.end_time = $time;
    req.rdata = cfg.vif.host_cb.prdata;
    req.slverr = cfg.vif.host_cb.pslverr;
    req.status = (!drop_wait && req.slverr === 1'b0) ? VIP_STATUS_OK : VIP_STATUS_ERROR;
    if (drop_wait) begin
      req.malformed = 1;
      req.reason = "intentional wait abort";
      idle();
      @(cfg.vif.host_cb);
    end else if (req.inj == PENABLE_EXIT) begin
      @(cfg.vif.host_cb);
      idle();
      @(cfg.vif.host_cb);
    end else if (req.inj == PADDR_IDLE_HOLD) begin
      idle(PADDR_IDLE_HOLD);
      @(cfg.vif.host_cb);
    end
    post_drive(req);
    seq_item_port.item_done();
    item_in_flight = 0;
  endtask
endclass
