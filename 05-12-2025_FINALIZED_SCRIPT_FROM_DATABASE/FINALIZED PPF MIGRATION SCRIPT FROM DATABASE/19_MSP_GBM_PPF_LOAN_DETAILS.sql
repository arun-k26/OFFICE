CREATE OR REPLACE PROCEDURE msp_gbm_ppf_loan_details (
    msg_out OUT VARCHAR2
) AS

    TYPE loan_det_ref_cur IS REF CURSOR;
    loan_det_cur         loan_det_ref_cur;
    l_batch_size         CONSTANT PLS_INTEGER := 500;
    TYPE loan_det_rec IS RECORD (
        interest_amount_repaid    gbm_ppf_loan_details.interest_amount_repaid%TYPE,
        is_deleted                gbm_ppf_loan_details.is_deleted%TYPE,
        ln_acct_status            gbm_ppf_loan_details.ln_acct_status%TYPE,
        ln_branch_id              gbm_ppf_loan_details.ln_branch_id%TYPE,
        ln_closure_date           gbm_ppf_loan_details.ln_closure_date%TYPE,
        ln_disburse_date          gbm_ppf_loan_details.ln_disburse_date%TYPE,
        ln_end_date               gbm_ppf_loan_details.ln_end_date%TYPE,
        ln_interest_penalty       gbm_ppf_loan_details.ln_interest_penalty%TYPE,
        ln_interest_repay_prd     gbm_ppf_loan_details.ln_interest_repay_prd%TYPE,
        ln_percentage             gbm_ppf_loan_details.ln_percentage%TYPE,
        ln_principal_repay_prd    gbm_ppf_loan_details.ln_principal_repay_prd%TYPE,
        ln_start_date             gbm_ppf_loan_details.ln_start_date%TYPE,
        ppf_acct_num              gbm_ppf_loan_details.ppf_acct_num%TYPE,
        ppf_cust_id               gbm_ppf_loan_details.ppf_cust_id%TYPE,
        ppf_ln_acct_num           gbm_ppf_loan_details.ppf_ln_acct_num%TYPE,
        principal_amount          gbm_ppf_loan_details.principal_amount%TYPE,
        principal_amount_repaid   gbm_ppf_loan_details.principal_amount_repaid%TYPE,
        scheme_code               gbm_ppf_loan_details.scheme_code%TYPE,
        verified_by               gbm_ppf_loan_details.verified_by%TYPE,
        verified_date             gbm_ppf_loan_details.verified_date%TYPE,
        verified_status           gbm_ppf_loan_details.verified_status%TYPE
    );
    TYPE loan_det_tab IS
        TABLE OF loan_det_rec INDEX BY PLS_INTEGER;
    loan_det_tab_data    loan_det_tab;
    v_batch_no           NUMBER := 0;
    v_records_count      NUMBER;
    v_idx                NUMBER;
    v_code               NUMBER;
    v_msg                VARCHAR2(2000);
    v_count              NUMBER;
    v_ln_acct_status     gbm_ppf_loan_details.ln_acct_status%TYPE;
    v_ln_branch_id       gbm_ppf_loan_details.ln_branch_id%TYPE;
    v_ln_closure_date    gbm_ppf_loan_details.ln_closure_date%TYPE;
    v_ln_disburse_date   gbm_ppf_loan_details.ln_disburse_date%TYPE;
    v_ppf_cust_id        gbm_ppf_loan_details.ppf_cust_id%TYPE;
    v_ppf_ln_acct_num    gbm_ppf_loan_details.ppf_ln_acct_num%TYPE;
BEGIN
    OPEN loan_det_cur FOR SELECT
                              created_by                    created_by,
                              to_date(created_date, 'DD/MM/RRRR') created_date,
                              interest_amt_repaid           interest_amount_repaid,
                              is_deleted                    is_deleted,
                              NULL ln_acct_status,
                              NULL ln_branch_id,
                              NULL ln_closure_date,
                              NULL ln_disburse_date,
                              to_date(loan_end_date, 'DD/MM/RRRR') ln_end_date,
                              loan_interest_penalty         ln_interest_penalty,
                              loan_interest_repy_duration   ln_interest_repay_prd,
                              loan_percentage               ln_percentage,
                              '12' ln_principal_repay_prd,
                              to_date(loan_start_date, 'DD/MM/RRRR') ln_start_date,
                              ppf_acct_num                  ppf_acct_num,
                              NULL ppf_cust_id,
                              NULL ppf_ln_acct_num,
                              principal_amt                 principal_amount,
                              principal_amt_repaid          principal_amount_repaid,
                              '0900' scheme_code,
                              last_mod_by                   verified_by,
                              to_date(last_mod_date, 'DD/MM/RRRR') verified_date,
                              verified_status               verified_status
                          FROM
                              miggbm2.mig_gbm_ppf_loan_details
                          ORDER BY
                              ppf_acct_num;

    LOOP
        FETCH loan_det_cur BULK COLLECT INTO loan_det_tab_data LIMIT l_batch_size;
        EXIT WHEN loan_det_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := loan_det_tab_data.count;
        FOR i IN 1..loan_det_tab_data.count LOOP BEGIN
            v_count := NULL;
            v_ln_acct_status := NULL;
            v_ln_branch_id := NULL;
            v_ln_closure_date := NULL;
            v_ln_disburse_date := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_ln_acct_num := NULL;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.gbm_ppf_loan_master
            WHERE
                ppf_acct_num = loan_det_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            IF v_count > 0 THEN
                SELECT
                    ln_acct_status,
                    ln_branch_id,
                    ln_closure_date,
                    ln_disburse_date,
                    ppf_cust_id,
                    ppf_ln_acct_num
                INTO
                    v_ln_acct_status,
                    v_ln_branch_id,
                    v_ln_closure_date,
                    v_ln_disburse_date,
                    v_ppf_cust_id,
                    v_ppf_ln_acct_num
                FROM
                    miggbm2.gbm_ppf_loan_master
                WHERE
                    ppf_acct_num = loan_det_tab_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            END IF;

            loan_det_tab_data(i).ln_acct_status := v_ln_acct_status;
            loan_det_tab_data(i).ln_branch_id := v_ln_branch_id;
            loan_det_tab_data(i).ln_closure_date := v_ln_closure_date;
            loan_det_tab_data(i).ln_disburse_date := v_ln_disburse_date;
            loan_det_tab_data(i).ppf_cust_id := v_ppf_cust_id;
            loan_det_tab_data(i).ppf_ln_acct_num := v_ppf_ln_acct_num;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(loan_det_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'gbm_ppf_loan_details'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..loan_det_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_loan_details (
                    interest_amount_repaid,
                    is_deleted,
                    ln_acct_status,
                    ln_branch_id,
                    ln_closure_date,
                    ln_disburse_date,
                    ln_end_date,
                    ln_interest_penalty,
                    ln_interest_repay_prd,
                    ln_percentage,
                    ln_principal_repay_prd,
                    ln_start_date,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_ln_acct_num,
                    principal_amount,
                    principal_amount_repaid,
                    scheme_code,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    loan_det_tab_data(i).interest_amount_repaid,
                    loan_det_tab_data(i).is_deleted,
                    loan_det_tab_data(i).ln_acct_status,
                    loan_det_tab_data(i).ln_branch_id,
                    loan_det_tab_data(i).ln_closure_date,
                    loan_det_tab_data(i).ln_disburse_date,
                    loan_det_tab_data(i).ln_end_date,
                    loan_det_tab_data(i).ln_interest_penalty,
                    loan_det_tab_data(i).ln_interest_repay_prd,
                    loan_det_tab_data(i).ln_percentage,
                    loan_det_tab_data(i).ln_principal_repay_prd,
                    loan_det_tab_data(i).ln_start_date,
                    loan_det_tab_data(i).ppf_acct_num,
                    loan_det_tab_data(i).ppf_cust_id,
                    loan_det_tab_data(i).ppf_ln_acct_num,
                    loan_det_tab_data(i).principal_amount,
                    loan_det_tab_data(i).principal_amount_repaid,
                    loan_det_tab_data(i).scheme_code,
                    loan_det_tab_data(i).verified_by,
                    loan_det_tab_data(i).verified_date,
                    loan_det_tab_data(i).verified_status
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

                    log_mig_ppf_error(loan_det_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_loan_details');
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_loan_details', v_records_count, 'COMPLETED');
        loan_det_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE loan_det_cur;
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
END msp_gbm_ppf_loan_details;