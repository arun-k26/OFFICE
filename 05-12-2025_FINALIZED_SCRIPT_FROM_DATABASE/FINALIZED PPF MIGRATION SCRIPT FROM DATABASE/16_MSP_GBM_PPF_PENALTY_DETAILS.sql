CREATE OR REPLACE PROCEDURE msp_gbm_ppf_penalty_details (
    msg_out OUT VARCHAR2
) AS

    TYPE penalty_det_ref_cur IS REF CURSOR;
    penalty_det_cur        penalty_det_ref_cur;
    l_batch_size           CONSTANT PLS_INTEGER := 500;
    TYPE penalty_det_rec IS RECORD (
        branch_id             gbm_ppf_penalty_details.branch_id%TYPE,
        created_by            gbm_ppf_penalty_details.created_by%TYPE,
        created_date          gbm_ppf_penalty_details.created_date%TYPE,
        deposit_branch_id     gbm_ppf_penalty_details.deposit_branch_id%TYPE,
        eff_penalty_amount    gbm_ppf_penalty_details.eff_penalty_amount%TYPE,
        fin_year              gbm_ppf_penalty_details.fin_year%TYPE,
        fin_year_end          gbm_ppf_penalty_details.fin_year_end%TYPE,
        fin_year_start        gbm_ppf_penalty_details.fin_year_start%TYPE,
        is_deleted            gbm_ppf_penalty_details.is_deleted%TYPE,
        is_migrated_acct      gbm_ppf_penalty_details.is_migrated_acct%TYPE,
        is_penalty_paid       gbm_ppf_penalty_details.is_penalty_paid%TYPE,
        is_penalty_waived     gbm_ppf_penalty_details.is_penalty_waived%TYPE,
        last_mod_by           gbm_ppf_penalty_details.last_mod_by%TYPE,
        last_mod_date         gbm_ppf_penalty_details.last_mod_date%TYPE,
        min_deposit_amount    gbm_ppf_penalty_details.min_deposit_amount%TYPE,
        penalty_paid_date     gbm_ppf_penalty_details.penalty_paid_date%TYPE,
        penalty_waived_date   gbm_ppf_penalty_details.penalty_waived_date%TYPE,
        pen_srl_num           gbm_ppf_penalty_details.pen_srl_num%TYPE,
        ppf_acct_num          gbm_ppf_penalty_details.ppf_acct_num%TYPE,
        ppf_cust_id           gbm_ppf_penalty_details.ppf_cust_id%TYPE,
        remarks               gbm_ppf_penalty_details.remarks%TYPE,
        scheme_code           gbm_ppf_penalty_details.scheme_code%TYPE,
        verified_by           gbm_ppf_penalty_details.verified_by%TYPE,
        verified_date         gbm_ppf_penalty_details.verified_date%TYPE,
        verified_status       gbm_ppf_penalty_details.verified_status%TYPE
    );
    TYPE penalty_det_tab IS
        TABLE OF penalty_det_rec INDEX BY PLS_INTEGER;
    penalty_det_tab_data   penalty_det_tab;
    v_batch_no             NUMBER := 0;
    v_records_count        NUMBER;
    v_idx                  NUMBER;
    v_code                 NUMBER;
    v_msg                  VARCHAR2(2000);
    v_ppf_cust_id          gbm_ppf_penalty_details.ppf_cust_id%TYPE;
BEGIN
    OPEN penalty_det_cur FOR SELECT
                                 sol_id                branch_id,
                                 created_by            created_by,
                                 created_date          created_date,
                                 sol_id                deposit_branch_id,
                                 eff_penalty_amount    eff_penalty_amount,
                                 NULL fin_year,
                                 fin_year_end          fin_year_end,
                                 fin_year_start        fin_year_start,
                                 'N' is_deleted,
                                 is_migrated           is_migrated_acct,
                                 penalty_paid_status   is_penalty_paid,
                                 'N' is_penalty_waived,
                                 last_mod_by           last_mod_by,
                                 last_mod_date         last_mod_date,
                                 min_sub_amount        min_deposit_amount,
                                 penalty_paid_date     penalty_paid_date,
                                 NULL penalty_waived_date,
                                 NULL pen_srl_num,
                                 ppf_acct_num          ppf_acct_num,
                                 NULL ppf_cust_id,
                                 remarks               remarks,
                                 '0900' scheme_code,
                                 last_mod_by           verified_by,
                                 last_mod_date         verified_date,
                                 'Y' verified_status
                             FROM
                                 miggbm2.mig_gbm_ppf_annual_details;

    LOOP
        FETCH penalty_det_cur BULK COLLECT INTO penalty_det_tab_data LIMIT l_batch_size;
        EXIT WHEN penalty_det_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := penalty_det_tab_data.count;
        FOR i IN 1..penalty_det_tab_data.count LOOP BEGIN
            v_ppf_cust_id := NULL;
            penalty_det_tab_data(i).fin_year := penalty_det_tab_data(i).fin_year_start
                                                || '-'
                                                || penalty_det_tab_data(i).fin_year_end;

            penalty_det_tab_data(i).pen_srl_num := seq_gbm_ppf_penalty_details.nextval;
            SELECT
                ppf_cust_id
            INTO v_ppf_cust_id
            FROM
                miggbm2.gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = penalty_det_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            penalty_det_tab_data(i).ppf_cust_id := v_ppf_cust_id;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(penalty_det_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'GBM_PPF_PENALTY_DETAILS'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..penalty_det_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_penalty_details (
                    branch_id,
                    created_by,
                    created_date,
                    deposit_branch_id,
                    eff_penalty_amount,
                    fin_year,
                    fin_year_end,
                    fin_year_start,
                    is_deleted,
                    is_migrated_acct,
                    is_penalty_paid,
                    is_penalty_waived,
                    last_mod_by,
                    last_mod_date,
                    min_deposit_amount,
                    penalty_paid_date,
                    penalty_waived_date,
                    pen_srl_num,
                    ppf_acct_num,
                    ppf_cust_id,
                    remarks,
                    scheme_code,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    penalty_det_tab_data(i).branch_id,
                    penalty_det_tab_data(i).created_by,
                    penalty_det_tab_data(i).created_date,
                    penalty_det_tab_data(i).deposit_branch_id,
                    penalty_det_tab_data(i).eff_penalty_amount,
                    penalty_det_tab_data(i).fin_year,
                    penalty_det_tab_data(i).fin_year_end,
                    penalty_det_tab_data(i).fin_year_start,
                    penalty_det_tab_data(i).is_deleted,
                    penalty_det_tab_data(i).is_migrated_acct,
                    penalty_det_tab_data(i).is_penalty_paid,
                    penalty_det_tab_data(i).is_penalty_waived,
                    penalty_det_tab_data(i).last_mod_by,
                    penalty_det_tab_data(i).last_mod_date,
                    penalty_det_tab_data(i).min_deposit_amount,
                    penalty_det_tab_data(i).penalty_paid_date,
                    penalty_det_tab_data(i).penalty_waived_date,
                    penalty_det_tab_data(i).pen_srl_num,
                    penalty_det_tab_data(i).ppf_acct_num,
                    penalty_det_tab_data(i).ppf_cust_id,
                    penalty_det_tab_data(i).remarks,
                    penalty_det_tab_data(i).scheme_code,
                    penalty_det_tab_data(i).verified_by,
                    penalty_det_tab_data(i).verified_date,
                    penalty_det_tab_data(i).verified_status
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
                             || sqlerrm(-v_code)
                             || 'Error line no : '
                             || dbms_utility.format_error_backtrace;

                    log_mig_ppf_error(penalty_det_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'GBM_PPF_PENALTY_DETAILS'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'GBM_PPF_PENALTY_DETAILS', v_records_count, 'COMPLETED');
        penalty_det_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE penalty_det_cur;
    msg_out := 'SUCCESS';
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        msg_out := sqlerrm
                   || ' '
                   || dbms_utility.format_error_backtrace;
--log_ins_count :=
  -- mig_fn_gbm_scss_log ('PPF', 'GBM_PPF_CUSTOMER_MASTER', NULL,
               --         msg_out);
END msp_gbm_ppf_penalty_details;