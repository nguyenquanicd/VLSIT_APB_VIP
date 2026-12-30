// Run the simulator from the VIP root directory; paths are relative to it.
// Compile order: VPKG-01. Every simulator option lives outside the VIP source (VPKG-04).

+incdir+base
+incdir+hdl

// Interface and checker only: no UVM needed (VIFC-06).
hdl/apb_chk_pkg.sv
hdl/apb_checker.sv
hdl/apb_if.sv
hdl/apb_responder_if.sv
hdl/apb_advanced.sv
