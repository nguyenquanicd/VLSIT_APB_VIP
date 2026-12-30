/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Device driver of the apb VIP. Reactive: takes observed requests from req_fifo
 *                (filled by the monitor) and answers with the cfg response knobs (VDRV-04).
 */

class apb_driver_device extends vlsit_vip_driver_base #(apb_item, apb_cfg);

  `uvm_component_utils(apb_driver_device)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Drives every signal of this role to its reset value (VDRV-03). Values: specification Section
  // 4.3.
  // Initial and asynchronous reset only (VIFC-04).
  virtual task reset_signals();
    if (req_fifo != null) req_fifo.flush();
    cfg.request_waiting = 0;
    cfg.vif.pready = '0;
    cfg.vif.prdata = '0;
    cfg.vif.pslverr = '0;
  endtask

  // Marks the item in flight as aborted by reset (VDRV-03).
  virtual function void abort_item();
    if (req != null) begin
      req.status = VIP_STATUS_ABORTED_BY_RESET;
      req.end_time = $time;
    end
  endfunction

  // A response or reset closes the handshake. Timed drives use clocking blocks.
  protected logic [31:0] previous_read;

  protected function logic [31:0] inactive_read();
    case (cfg.idle_value)
      VIP_IDLE_ZERO: return '0;
      VIP_IDLE_HOLD: return previous_read;
      VIP_IDLE_RANDOM: return $urandom();
      default: return 'x;
    endcase
  endfunction

  protected task idle();
    cfg.vif.device_cb.pready <= 1;
    cfg.vif.device_cb.pslverr <= 0;
    cfg.vif.device_cb.prdata <= inactive_read();
  endtask

  virtual task wait_reset_release();
    super.wait_reset_release();
    previous_read = '0;
    @(cfg.vif.device_cb);
    if (!cfg.vif.device_cb.psel) idle();
  endtask

  // A reactive response is decided at SETUP. No wait for a completed item.
  virtual task get_and_drive();
    apb_item command;
    bit explicit_rsp, interrupted;
    int unsigned cycles;
    logic [31:0] data_out;
    req_fifo.get(command);
    cfg.request_waiting = 0;
    if (cfg.in_reset) return;
    req = null;
    seq_item_port.try_next_item(req);
    explicit_rsp = (req != null);
    item_in_flight = explicit_rsp;
    if (!explicit_rsp) begin
      req = apb_item::type_id::create("automatic_response");
      req.slverr = $urandom_range(99) < cfg.error_pct;
      req.wait_cycles = $urandom_range(cfg.wait_max);
      req.rdata = $urandom();
    end
    req.addr = command.addr;
    req.write = command.write;
    req.prot = command.prot;
    req.strb = command.strb;
    req.wdata = command.wdata;
    req.start_time = command.start_time;
    req.wait_count = 0;
    pre_drive(req);
    if (!(req.inj inside {APB_INJ_NONE,PREADY_X,PSLVERR_X,PRDATA_VALID,PSLVERR_QUIET,PREADY_LATENCY}))
      `uvm_fatal("APB_VIP_CFG", "Non-response fault sent to device driver")
    if (req.inj == PRDATA_VALID && command.write)
      `uvm_fatal("APB_VIP_CFG", "Read-data injection requires a selected read")
    cycles = cfg.zero_delays ? 0 : req.wait_cycles;
    if (req.inj == PREADY_LATENCY) begin
      if (cfg.max_wait_cycles == 0 || cfg.max_wait_cycles == '1)
        `uvm_fatal("APB_VIP_CFG", "Latency injection needs a finite enabled threshold")
      cycles = cfg.max_wait_cycles + 1;
    end
    if (req.inj == PSLVERR_QUIET) cycles = 1;
    if (req.inj == PREADY_X) cycles = 1;
    interrupted = 0;
    repeat (cycles) begin
      cfg.vif.device_cb.pready <= req.inj == PREADY_X ? 1'bx : 1'b0;
      cfg.vif.device_cb.pslverr <= req.inj == PSLVERR_QUIET;
      cfg.vif.device_cb.prdata <= inactive_read();
      @(cfg.vif.device_cb);
      if (cfg.vif.device_cb.psel !== 1'b1 || cfg.vif.device_cb.penable !== 1'b1) begin
        interrupted = 1;
        break;
      end
      if (req.inj != PREADY_X) req.wait_count++;
    end
    if (!interrupted) begin
      data_out = command.write ? inactive_read() : req.rdata;
      if (req.inj == PRDATA_VALID) begin
        req.slverr = 0;
        data_out[0] = 1'bx;
      end
      cfg.vif.device_cb.pready <= 1;
      cfg.vif.device_cb.prdata <= data_out;
      cfg.vif.device_cb.pslverr <= req.inj == PSLVERR_X ? 1'bx : req.slverr;
      @(cfg.vif.device_cb);
      interrupted = cfg.vif.device_cb.psel !== 1'b1 || cfg.vif.device_cb.penable !== 1'b1;
      if (!interrupted && !command.write) previous_read = data_out;
    end
    req.malformed = interrupted;
    req.status = interrupted || req.slverr ? VIP_STATUS_ERROR : VIP_STATUS_OK;
    req.end_time = $time;
    if (req_fifo.is_empty()) idle();
    post_drive(req);
    if (explicit_rsp) seq_item_port.item_done();
    item_in_flight = 0;
  endtask
endclass
