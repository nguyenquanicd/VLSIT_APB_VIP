| Req ID | Check ID | Cov ID | Sequence / injection | Test pos | Test neg | Status |
|---|---|---|---|---|---|---|
| VREQ-APB-0001 | APB_ERRM_PSEL_X | COV_APB_0001 | apb_error_seq; INJ-001 | st_apb_errm_psel_x_pos | st_apb_errm_psel_x_neg | reviewed |
| VREQ-APB-0002 | APB_ERRM_PENABLE_X | COV_APB_0002 | apb_error_seq; INJ-002 | st_apb_errm_penable_x_pos | st_apb_errm_penable_x_neg | reviewed |
| VREQ-APB-0003 | APB_ERRM_PWRITE_X | COV_APB_0003 | apb_error_seq; INJ-003 | st_apb_errm_pwrite_x_pos | st_apb_errm_pwrite_x_neg | reviewed |
| VREQ-APB-0004 | APB_ERRM_PADDR_X | COV_APB_0004 | apb_error_seq; INJ-004 | st_apb_errm_paddr_x_pos | st_apb_errm_paddr_x_neg | reviewed |
| VREQ-APB-0005 | APB_ERRM_PPROT_X | COV_APB_0005 | apb_error_seq; INJ-005 | st_apb_errm_pprot_x_pos | st_apb_errm_pprot_x_neg | reviewed |
| VREQ-APB-0006 | APB_ERRM_PSTRB_X | COV_APB_0006 | apb_error_seq; INJ-006 | st_apb_errm_pstrb_x_pos | st_apb_errm_pstrb_x_neg | reviewed |
| VREQ-APB-0007 | APB_ERRS_PREADY_X | COV_APB_0007 | apb_device_error_seq; INJ-007 | st_apb_errs_pready_x_pos | st_apb_errs_pready_x_neg | reviewed |
| VREQ-APB-0008 | APB_ERRS_PSLVERR_X | COV_APB_0008 | apb_device_error_seq; INJ-008 | st_apb_errs_pslverr_x_pos | st_apb_errs_pslverr_x_neg | reviewed |
| VREQ-APB-0009 | APB_ERRM_PWDATA_X | COV_APB_0009 | apb_write_seq;apb_error_seq; INJ-009 | st_apb_errm_pwdata_x_pos | st_apb_errm_pwdata_x_neg | reviewed |
| VREQ-APB-0010 | APB_ERRS_PRDATA_VALID | COV_APB_0010 | apb_read_seq;apb_return_data_seq;apb_device_error_seq; INJ-010 | st_apb_errs_prdata_valid_pos | st_apb_errs_prdata_valid_neg | reviewed |
| VREQ-APB-0011 | APB_ERRM_PSTRB_READ_ZERO | COV_APB_0011 | apb_read_seq;apb_error_seq; INJ-011 | st_apb_errm_pstrb_read_zero_pos | st_apb_errm_pstrb_read_zero_neg | reviewed |
| VREQ-APB-0012 | APB_ERRM_PADDR_STABLE | COV_APB_0012 | apb_error_seq; INJ-012 | st_apb_errm_paddr_stable_pos | st_apb_errm_paddr_stable_neg | reviewed |
| VREQ-APB-0013 | APB_ERRM_PWRITE_STABLE | COV_APB_0013 | apb_error_seq; INJ-013 | st_apb_errm_pwrite_stable_pos | st_apb_errm_pwrite_stable_neg | reviewed |
| VREQ-APB-0014 | APB_ERRM_PPROT_STABLE | COV_APB_0014 | apb_prot_seq;apb_error_seq; INJ-014 | st_apb_errm_pprot_stable_pos | st_apb_errm_pprot_stable_neg | reviewed |
| VREQ-APB-0015 | APB_ERRM_PSTRB_STABLE | COV_APB_0015 | apb_write_seq;apb_error_seq; INJ-015 | st_apb_errm_pstrb_stable_pos | st_apb_errm_pstrb_stable_neg | reviewed |
| VREQ-APB-0016 | APB_ERRM_PWDATA_STABLE | COV_APB_0016 | apb_write_seq;apb_error_seq; INJ-016 | st_apb_errm_pwdata_stable_pos | st_apb_errm_pwdata_stable_neg | reviewed |
| VREQ-APB-0017 | APB_RECS_PSLVERR_QUIET | COV_APB_0017 | apb_response_error_seq;apb_device_error_seq; INJ-017 | st_apb_recs_pslverr_quiet_pos | st_apb_recs_pslverr_quiet_neg | reviewed |
| VREQ-APB-0018 | APB_ERRM_PENABLE_ENTRY | COV_APB_0018 | apb_error_seq; INJ-018 | st_apb_errm_penable_entry_pos | st_apb_errm_penable_entry_neg | reviewed |
| VREQ-APB-0019 | APB_ERRM_PENABLE_SETUP | COV_APB_0019 | apb_error_seq; INJ-019 | st_apb_errm_penable_setup_pos | st_apb_errm_penable_setup_neg | reviewed |
| VREQ-APB-0020 | APB_ERRM_PSEL_WAIT | COV_APB_0020 | apb_wait_seq;apb_error_seq; INJ-020 | st_apb_errm_psel_wait_pos | st_apb_errm_psel_wait_neg | reviewed |
| VREQ-APB-0021 | APB_ERRM_PENABLE_EXIT | COV_APB_0021 | apb_pair_seq;apb_error_seq; INJ-021 | st_apb_errm_penable_exit_pos | st_apb_errm_penable_exit_neg | reviewed |
| VREQ-APB-0022 | APB_ERRB_PENDING_AT_EOT | COV_APB_0022 | apb_passive_seq;apb_pending_seq; INJ-022 | st_apb_errb_pending_at_eot_pos | st_apb_errb_pending_at_eot_neg | reviewed |
| VREQ-APB-0023 | APB_RECM_PADDR_IDLE_HOLD | COV_APB_0023 | apb_idle_seq;apb_error_seq; INJ-023 | st_apb_recm_paddr_idle_hold_pos | st_apb_recm_paddr_idle_hold_neg | reviewed |
| VREQ-APB-0024 | APB_RECS_PREADY_LATENCY | COV_APB_0024 | apb_wait_seq;apb_device_error_seq; INJ-024 | st_apb_recs_pready_latency_pos | st_apb_recs_pready_latency_neg | reviewed |
| VREQ-APB-0025 | - | COV_APB_0025 | apb_read_seq | st_cap_001_cap | - | reviewed |
| VREQ-APB-0026 | - | COV_APB_0026 | apb_write_seq | st_cap_002_cap | - | reviewed |
| VREQ-APB-0027 | - | COV_APB_0027 | apb_wait_seq | st_cap_003_cap | - | reviewed |
| VREQ-APB-0028 | - | COV_APB_0028 | apb_pair_seq | st_cap_004_cap | - | reviewed |
| VREQ-APB-0029 | - | COV_APB_0029 | apb_response_error_seq | st_cap_005_cap | - | reviewed |
| VREQ-APB-0030 | - | COV_APB_0030 | apb_no_error_seq | st_cap_006_cap | - | reviewed |
| VREQ-APB-0031 | - | COV_APB_0031 | apb_prot_seq | st_cap_007_cap | - | reviewed |
| VREQ-APB-0032 | - | - | apb_prot_seq | st_cap_007_cap | - | reviewed |
| VREQ-APB-0033 | - | COV_APB_0033 | apb_wait_seq | st_cap_003_cap | - | reviewed |
| VREQ-APB-0034 | - | COV_APB_0034 | apb_passive_seq | st_cap_008_cap | - | reviewed |
| VREQ-APB-0035 | - | COV_APB_0035 | apb_reset_seq | st_cap_009_cap | - | reviewed |
| VREQ-APB-0036 | - | - | - | - | - | reviewed |
| VREQ-APB-0037 | - | COV_APB_0037 | apb_return_data_seq | st_cap_010_cap | - | reviewed |
| VREQ-APB-0038 | - | COV_APB_0038 | apb_idle_seq | st_cap_011_cap | - | reviewed |
