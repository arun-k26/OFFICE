CREATE OR REPLACE PROCEDURE msp_gbm_ppf_scheme_details (
    msg_out OUT VARCHAR2
) AS

    TYPE gpsd_ref_cur IS REF CURSOR;
    gpsd_cur          gpsd_ref_cur;
    l_batch_size      CONSTANT PLS_INTEGER := 500;
    TYPE gpsd_table_rec IS RECORD (
        aadhaar_mandatory_yesno       gbm_ppf_scheme_details.aadhaar_mandatory_yesno%TYPE,
        acct_wdl_after_year           gbm_ppf_scheme_details.acct_wdl_after_year%TYPE,
        acct_wdl_year_param1          gbm_ppf_scheme_details.acct_wdl_year_param1%TYPE,
        acct_wdl_year_param2          gbm_ppf_scheme_details.acct_wdl_year_param2%TYPE,
        amount_multiples_of           gbm_ppf_scheme_details.amount_multiples_of%TYPE,
        audit_cre_flg                 gbm_ppf_scheme_details.audit_cre_flg%TYPE,
        capture_aadhaar_yesno         gbm_ppf_scheme_details.capture_aadhaar_yesno%TYPE,
        created_by                    gbm_ppf_scheme_details.created_by%TYPE,
        created_date                  gbm_ppf_scheme_details.created_date%TYPE,
        dep_maturiy_period            gbm_ppf_scheme_details.dep_maturiy_period%TYPE,
        dep_penalty_amount            gbm_ppf_scheme_details.dep_penalty_amount%TYPE,
        eff_from_date                 gbm_ppf_scheme_details.eff_from_date%TYPE,
        eff_to_date                   gbm_ppf_scheme_details.eff_to_date%TYPE,
        exten_period                  gbm_ppf_scheme_details.exten_period%TYPE,
        ext_acct_wdl_percent          gbm_ppf_scheme_details.ext_acct_wdl_percent%TYPE,
        gst_tax_rate                  gbm_ppf_scheme_details.gst_tax_rate%TYPE,
        gst_tax_rounding_type         gbm_ppf_scheme_details.gst_tax_rounding_type%TYPE,
        id                            gbm_ppf_scheme_details.id%TYPE,
        init_deposit_amount           gbm_ppf_scheme_details.init_deposit_amount%TYPE,
        int_amt_rounding_type         gbm_ppf_scheme_details.int_amt_rounding_type%TYPE,
        int_calc_alternate_day        gbm_ppf_scheme_details.int_calc_alternate_day%TYPE,
        int_calc_batch_size           gbm_ppf_scheme_details.int_calc_batch_size%TYPE,
        int_calc_date                 gbm_ppf_scheme_details.int_calc_date%TYPE,
        int_calc_freq                 gbm_ppf_scheme_details.int_calc_freq%TYPE,
        int_calc_from_date            gbm_ppf_scheme_details.int_calc_from_date%TYPE,
        int_calc_to_date              gbm_ppf_scheme_details.int_calc_to_date%TYPE,
        is_active                     gbm_ppf_scheme_details.is_active%TYPE,
        is_contra_reqd_yesno          gbm_ppf_scheme_details.is_contra_reqd_yesno%TYPE,
        is_deleted                    gbm_ppf_scheme_details.is_deleted%TYPE,
        is_ppf_cash_acct_cent         gbm_ppf_scheme_details.is_ppf_cash_acct_cent%TYPE,
        is_ppf_clrg_susp_acct_cent    gbm_ppf_scheme_details.is_ppf_clrg_susp_acct_cent%TYPE,
        is_ppf_coll_acct_cent         gbm_ppf_scheme_details.is_ppf_coll_acct_cent%TYPE,
        is_ppf_cons_acct_cent         gbm_ppf_scheme_details.is_ppf_cons_acct_cent%TYPE,
        is_ppf_ddpo_acct_cent         gbm_ppf_scheme_details.is_ppf_ddpo_acct_cent%TYPE,
        is_ppf_income_acct_cent       gbm_ppf_scheme_details.is_ppf_income_acct_cent%TYPE,
        is_ppf_inetcoll_acct_cent     gbm_ppf_scheme_details.is_ppf_inetcoll_acct_cent%TYPE,
        is_ppf_neft_acct_cent         gbm_ppf_scheme_details.is_ppf_neft_acct_cent%TYPE,
        is_ppf_payable_acct_cent      gbm_ppf_scheme_details.is_ppf_payable_acct_cent%TYPE,
        is_ppf_receivable_acct_cent   gbm_ppf_scheme_details.is_ppf_receivable_acct_cent%TYPE,
        is_ppf_susp_acct_cent         gbm_ppf_scheme_details.is_ppf_susp_acct_cent%TYPE,
        is_preclose_allwd             gbm_ppf_scheme_details.is_preclose_allwd%TYPE,
        is_xfer_allwd                 gbm_ppf_scheme_details.is_xfer_allwd%TYPE,
        last_mod_by                   gbm_ppf_scheme_details.last_mod_by%TYPE,
        last_mod_date                 gbm_ppf_scheme_details.last_mod_date%TYPE,
        max_deposit_amount            gbm_ppf_scheme_details.max_deposit_amount%TYPE,
        min_deposit_amount            gbm_ppf_scheme_details.min_deposit_amount%TYPE,
        nor_acct_wdl_percent          gbm_ppf_scheme_details.nor_acct_wdl_percent%TYPE,
        no_of_wdl_in_year             gbm_ppf_scheme_details.no_of_wdl_in_year%TYPE,
        postmat_int_rate_code         gbm_ppf_scheme_details.postmat_int_rate_code%TYPE,
        ppf_cash_acct                 gbm_ppf_scheme_details.ppf_cash_acct%TYPE,
        ppf_clrg_susp_acct            gbm_ppf_scheme_details.ppf_clrg_susp_acct%TYPE,
        ppf_coll_acct_acct            gbm_ppf_scheme_details.ppf_coll_acct_acct%TYPE,
        ppf_consolidated_acct         gbm_ppf_scheme_details.ppf_consolidated_acct%TYPE,
        ppf_ddpo_acct                 gbm_ppf_scheme_details.ppf_ddpo_acct%TYPE,
        ppf_income_acct               gbm_ppf_scheme_details.ppf_income_acct%TYPE,
        ppf_inetcoll_acct_acct        gbm_ppf_scheme_details.ppf_inetcoll_acct_acct%TYPE,
        ppf_neft_acct                 gbm_ppf_scheme_details.ppf_neft_acct%TYPE,
        ppf_payable_acct              gbm_ppf_scheme_details.ppf_payable_acct%TYPE,
        ppf_receivable_acct           gbm_ppf_scheme_details.ppf_receivable_acct%TYPE,
        ppf_susp_acct                 gbm_ppf_scheme_details.ppf_susp_acct%TYPE,
        preclose_lockin_period        gbm_ppf_scheme_details.preclose_lockin_period%TYPE,
        premat_int_rate_code          gbm_ppf_scheme_details.premat_int_rate_code%TYPE,
        reg_int_rate_code             gbm_ppf_scheme_details.reg_int_rate_code%TYPE,
        remarks                       gbm_ppf_scheme_details.remarks%TYPE,
        sch_code                      gbm_ppf_scheme_details.sch_code%TYPE,
        show_aadhaar_yesno            gbm_ppf_scheme_details.show_aadhaar_yesno%TYPE,
        srl_num                       gbm_ppf_scheme_details.srl_num%TYPE,
        type_of_int_calc              gbm_ppf_scheme_details.type_of_int_calc%TYPE,
        verified_by                   gbm_ppf_scheme_details.verified_by%TYPE,
        verified_date                 gbm_ppf_scheme_details.verified_date%TYPE,
        verified_status               gbm_ppf_scheme_details.verified_status%TYPE,
        version_no                    gbm_ppf_scheme_details.version_no%TYPE,
        xfer_fee_amt                  gbm_ppf_scheme_details.xfer_fee_amt%TYPE
    );
    TYPE gpsd_table_tab IS
        TABLE OF gpsd_table_rec INDEX BY PLS_INTEGER;
    gpsd_table_data   gpsd_table_tab;
    v_batch_no        NUMBER := 0;
    v_records_count   NUMBER;
    v_idx             NUMBER;
    v_code            NUMBER;
    v_msg             VARCHAR2(2000);
BEGIN
    OPEN gpsd_cur FOR SELECT
                          'Y' aadhaar_mandatory_yesno,
                          withdrawal_start_year            acct_wdl_after_year,
                          withdrawal_yr_param1             acct_wdl_year_param1,
                          withdrawal_yr_param2             acct_wdl_year_param2,
                          multiples_of                     amount_multiples_of,
                          decode(verified_status, 'Y', '1', '0') audit_cre_flg,
                          'Y' capture_aadhaar_yesno,
                          substr(created_by, 1, 15),
                          to_date(created_date, 'dd/mm/rrrr'),
                          maturity_period                  dep_maturiy_period,
                          fine_amt                         dep_penalty_amount,
                          to_date(eff_from_date, 'dd/mm/rrrr'),
                          to_date(eff_to_date, 'dd/mm/rrrr'),
                          extension_period                 exten_period,
                          withdrawal_percentage_extn       ext_acct_wdl_percent,
                          0 gst_tax_rate,
                          'RF004' gst_tax_rounding_type,
                          NULL id,
                          initial_deposit_amt              init_deposit_amount,
                          'RF004' int_amt_rounding_type,
                          'AL001' int_calc_alternate_day,
                          1000 int_calc_batch_size,
                          '31/03' int_calc_date,
                          'PM003' int_calc_freq,
                          interest_interval1               int_calc_from_date,
                          interest_interval2               int_calc_to_date,
                          is_active,
                          'N' is_contra_reqd_yesno,
                          is_deleted,
                          'Y' is_ppf_cash_acct_cent,
                          'Y' is_ppf_clrg_susp_acct_cent,
                          'Y' is_ppf_coll_acct_cent,
                          'Y' is_ppf_cons_acct_cent,
                          'Y' is_ppf_ddpo_acct_cent,
                          'Y' is_ppf_income_acct_cent,
                          'Y' is_ppf_inetcoll_acct_cent,
                          'Y' is_ppf_neft_acct_cent,
                          NULL is_ppf_payable_acct_cent,
                          NULL is_ppf_receivable_acct_cent,
                          'Y' is_ppf_susp_acct_cent,
                          'Y' is_preclose_allwd,
                          'Y' is_xfer_allwd,
                          substr(last_mod_by, 1, 15),
                          to_date(last_mod_date, 'dd/mm/rrrr'),
                          max_dep_amt_per_yr               max_deposit_amount,
                          min_dep_amt_per_yr               min_deposit_amount,
                          withdrawal_percentage            nor_acct_wdl_percent,
                          1 no_of_wdl_in_year,
                          'PPFIN' postmat_int_rate_code,
                          '0110193562805002' ppf_cash_acct,
                          '0110193562805003' ppf_clrg_susp_acct,
                          '0110193562805004' ppf_coll_acct_acct,
                          '0110193562701101' ppf_consolidated_acct,
                          '0110193562805001' ppf_ddpo_acct,
                          '0110193562805006' ppf_income_acct,
                          '0110193562701101' ppf_inetcoll_acct_acct,
                          '0110193562701101' ppf_neft_acct,
                          NULL ppf_payable_acct,
                          NULL ppf_receivable_acct,
                          '0110193562805005' ppf_susp_acct,
                          min_lock_prematurity_clsre_prd   preclose_lockin_period,
                          premature_closure_penalty_rate   premat_int_rate_code,
                          'PPFIN' reg_int_rate_code,
                          NULL remarks,
                          '0900' sch_code,
                          'Y' show_aadhaar_yesno,
                          NULL srl_num,
                          'C' type_of_int_calc,
                          substr(last_mod_by, 1, 15) verified_by,
                          to_date(last_mod_date, 'dd/mm/rrrr') verified_date,
                          verified_status,
                          '00001' version_no,
                          service_charge                   xfer_fee_amt
                      FROM
                          mig_gbm_ppf_scheme_details;

   --mig_gbm_reversal_tran_details

    LOOP
        FETCH gpsd_cur BULK COLLECT INTO gpsd_table_data LIMIT l_batch_size;
        EXIT WHEN gpsd_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gpsd_table_data.count;
        FOR i IN 1..gpsd_table_data.count LOOP
            gpsd_table_data(i).id := seq_gbm_ppf_scheme_details.nextval;
            gpsd_table_data(i).srl_num := gpsd_table_data(i).id;
        END LOOP;

        BEGIN
            FORALL i IN 1..gpsd_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_scheme_details (
                    aadhaar_mandatory_yesno,
                    acct_wdl_after_year,
                    acct_wdl_year_param1,
                    acct_wdl_year_param2,
                    amount_multiples_of,
                    audit_cre_flg,
                    capture_aadhaar_yesno,
                    created_by,
                    created_date,
                    dep_maturiy_period,
                    dep_penalty_amount,
                    eff_from_date,
                    eff_to_date,
                    exten_period,
                    ext_acct_wdl_percent,
                    gst_tax_rate,
                    gst_tax_rounding_type,
                    id,
                    init_deposit_amount,
                    int_amt_rounding_type,
                    int_calc_alternate_day,
                    int_calc_batch_size,
                    int_calc_date,
                    int_calc_freq,
                    int_calc_from_date,
                    int_calc_to_date,
                    is_active,
                    is_contra_reqd_yesno,
                    is_deleted,
                    is_ppf_cash_acct_cent,
                    is_ppf_clrg_susp_acct_cent,
                    is_ppf_coll_acct_cent,
                    is_ppf_cons_acct_cent,
                    is_ppf_ddpo_acct_cent,
                    is_ppf_income_acct_cent,
                    is_ppf_inetcoll_acct_cent,
                    is_ppf_neft_acct_cent,
                    is_ppf_payable_acct_cent,
                    is_ppf_receivable_acct_cent,
                    is_ppf_susp_acct_cent,
                    is_preclose_allwd,
                    is_xfer_allwd,
                    last_mod_by,
                    last_mod_date,
                    max_deposit_amount,
                    min_deposit_amount,
                    nor_acct_wdl_percent,
                    no_of_wdl_in_year,
                    postmat_int_rate_code,
                    ppf_cash_acct,
                    ppf_clrg_susp_acct,
                    ppf_coll_acct_acct,
                    ppf_consolidated_acct,
                    ppf_ddpo_acct,
                    ppf_income_acct,
                    ppf_inetcoll_acct_acct,
                    ppf_neft_acct,
                    ppf_payable_acct,
                    ppf_receivable_acct,
                    ppf_susp_acct,
                    preclose_lockin_period,
                    premat_int_rate_code,
                    reg_int_rate_code,
                    remarks,
                    sch_code,
                    show_aadhaar_yesno,
                    srl_num,
                    type_of_int_calc,
                    verified_by,
                    verified_date,
                    verified_status,
                    version_no,
                    xfer_fee_amt
                ) VALUES (
                    gpsd_table_data(i).aadhaar_mandatory_yesno,
                    gpsd_table_data(i).acct_wdl_after_year,
                    gpsd_table_data(i).acct_wdl_year_param1,
                    gpsd_table_data(i).acct_wdl_year_param2,
                    gpsd_table_data(i).amount_multiples_of,
                    gpsd_table_data(i).audit_cre_flg,
                    gpsd_table_data(i).capture_aadhaar_yesno,
                    gpsd_table_data(i).created_by,
                    gpsd_table_data(i).created_date,
                    gpsd_table_data(i).dep_maturiy_period,
                    gpsd_table_data(i).dep_penalty_amount,
                    gpsd_table_data(i).eff_from_date,
                    gpsd_table_data(i).eff_to_date,
                    gpsd_table_data(i).exten_period,
                    gpsd_table_data(i).ext_acct_wdl_percent,
                    gpsd_table_data(i).gst_tax_rate,
                    gpsd_table_data(i).gst_tax_rounding_type,
                    gpsd_table_data(i).id,
                    gpsd_table_data(i).init_deposit_amount,
                    gpsd_table_data(i).int_amt_rounding_type,
                    gpsd_table_data(i).int_calc_alternate_day,
                    gpsd_table_data(i).int_calc_batch_size,
                    gpsd_table_data(i).int_calc_date,
                    gpsd_table_data(i).int_calc_freq,
                    gpsd_table_data(i).int_calc_from_date,
                    gpsd_table_data(i).int_calc_to_date,
                    gpsd_table_data(i).is_active,
                    gpsd_table_data(i).is_contra_reqd_yesno,
                    gpsd_table_data(i).is_deleted,
                    gpsd_table_data(i).is_ppf_cash_acct_cent,
                    gpsd_table_data(i).is_ppf_clrg_susp_acct_cent,
                    gpsd_table_data(i).is_ppf_coll_acct_cent,
                    gpsd_table_data(i).is_ppf_cons_acct_cent,
                    gpsd_table_data(i).is_ppf_ddpo_acct_cent,
                    gpsd_table_data(i).is_ppf_income_acct_cent,
                    gpsd_table_data(i).is_ppf_inetcoll_acct_cent,
                    gpsd_table_data(i).is_ppf_neft_acct_cent,
                    gpsd_table_data(i).is_ppf_payable_acct_cent,
                    gpsd_table_data(i).is_ppf_receivable_acct_cent,
                    gpsd_table_data(i).is_ppf_susp_acct_cent,
                    gpsd_table_data(i).is_preclose_allwd,
                    gpsd_table_data(i).is_xfer_allwd,
                    gpsd_table_data(i).last_mod_by,
                    gpsd_table_data(i).last_mod_date,
                    gpsd_table_data(i).max_deposit_amount,
                    gpsd_table_data(i).min_deposit_amount,
                    gpsd_table_data(i).nor_acct_wdl_percent,
                    gpsd_table_data(i).no_of_wdl_in_year,
                    gpsd_table_data(i).postmat_int_rate_code,
                    gpsd_table_data(i).ppf_cash_acct,
                    gpsd_table_data(i).ppf_clrg_susp_acct,
                    gpsd_table_data(i).ppf_coll_acct_acct,
                    gpsd_table_data(i).ppf_consolidated_acct,
                    gpsd_table_data(i).ppf_ddpo_acct,
                    gpsd_table_data(i).ppf_income_acct,
                    gpsd_table_data(i).ppf_inetcoll_acct_acct,
                    gpsd_table_data(i).ppf_neft_acct,
                    gpsd_table_data(i).ppf_payable_acct,
                    gpsd_table_data(i).ppf_receivable_acct,
                    gpsd_table_data(i).ppf_susp_acct,
                    gpsd_table_data(i).preclose_lockin_period,
                    gpsd_table_data(i).premat_int_rate_code,
                    gpsd_table_data(i).reg_int_rate_code,
                    gpsd_table_data(i).remarks,
                    gpsd_table_data(i).sch_code,
                    gpsd_table_data(i).show_aadhaar_yesno,
                    gpsd_table_data(i).srl_num,
                    gpsd_table_data(i).type_of_int_calc,
                    gpsd_table_data(i).verified_by,
                    gpsd_table_data(i).verified_date,
                    gpsd_table_data(i).verified_status,
                    gpsd_table_data(i).version_no,
                    gpsd_table_data(i).xfer_fee_amt
                );

        EXCEPTION
            WHEN OTHERS THEN
                v_records_count := v_records_count - SQL%bulk_exceptions.count;
                FOR j IN 1..SQL%bulk_exceptions.count LOOP BEGIN
                    v_idx := SQL%bulk_exceptions(j).error_index;
                    v_code := SQL%bulk_exceptions(j).error_code;
                    v_msg := 'Error Code: '
                             || v_code
                             || ' - '
                             || sqlerrm(-v_code);
                    log_mig_ppf_error(gpsd_table_data(v_idx).id, v_msg, v_idx, v_batch_no, 'gbm_ppf_scheme_details');
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        gpsd_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpsd_cur;
    msg_out := 'SUCCESS';
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        dbms_output.put_line('Error : '
                             || sqlerrm
                             || 'err line : '
                             || dbms_utility.format_error_backtrace);
        msg_out := sqlerrm
                   || ' '
                   || dbms_utility.format_error_backtrace;
--log_ins_count :=
  -- mig_fn_gbm_scss_log ('PPF', 'GBM_PPF_CUSTOMER_MASTER', NULL,
               --         msg_out);
END msp_gbm_ppf_scheme_details;