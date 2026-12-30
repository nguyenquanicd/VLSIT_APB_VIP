// Run the simulator from the VIP root directory; paths are relative to it.
// Compile order: VPKG-01. Every simulator option lives outside the VIP source (VPKG-04).

+incdir+base
+incdir+hdl
+incdir+uvm
+incdir+uvm/seq
+incdir+examples/quickstart

// Define VLSIT_VIP_UVM so the checker reports through UVM.
+define+VLSIT_VIP_UVM

base/vlsit_vip_base_pkg.sv
hdl/apb_chk_pkg.sv
hdl/apb_checker.sv
hdl/apb_if.sv
hdl/apb_responder_if.sv
hdl/apb_advanced.sv
uvm/apb_vip_pkg.sv
uvm/apb_profile_pkg.sv

// quickstart
examples/quickstart/apb_quickstart_pkg.sv
examples/quickstart/apb_quickstart_top.sv
