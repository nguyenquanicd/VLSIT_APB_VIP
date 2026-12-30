/*
 * Project      : VLSIT_OPEN_VIP_CORE
 * Author       : Nguyen Quan (user)
 * AI Flow      : VLSIT ASIC VIP Design AI Flow
 * Date         : 2026-12-30
 * spec_rev     : ARM IHI 0024C (ID042910), APB v2.0
 * Description  : Includes every sequence of the apb VIP (included inside the package).
 */

`include "apb_base_seq.svh"
`include "apb_error_seq.svh"
`include "apb_read_seq.svh"
`include "apb_write_seq.svh"
`include "apb_wait_seq.svh"
`include "apb_pair_seq.svh"
`include "apb_response_error_seq.svh"
`include "apb_no_error_seq.svh"
`include "apb_prot_seq.svh"
`include "apb_passive_seq.svh"
`include "apb_reset_seq.svh"
`include "apb_return_data_seq.svh"
`include "apb_idle_seq.svh"
`include "apb_device_error_seq.svh"
`include "apb_pending_seq.svh"
