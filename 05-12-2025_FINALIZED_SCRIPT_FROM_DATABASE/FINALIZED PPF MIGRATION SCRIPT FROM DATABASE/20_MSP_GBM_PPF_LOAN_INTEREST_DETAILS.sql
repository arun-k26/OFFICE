CREATE OR REPLACE PROCEDURE msp_gbm_ppf_loan_interest_details (
    msg_out OUT VARCHAR2
) AS

    TYPE loan_int_det_ref_cur IS REF CURSOR;
    loan_int_det_cur        loan_int_det_ref_cur;
    l_batch_size            CONSTANT PLS_INTEGER := 500;
    TYPE loan_int_det_rec IS RECORD (
        created_by            gbm_ppf_loan_interest_details.created_by%TYPE,
        created_date          gbm_ppf_loan_interest_details.created_date%TYPE,
        int_calc_amt          gbm_ppf_loan_interest_details.int_calc_amt%TYPE,
        int_calc_date         gbm_ppf_loan_interest_details.int_calc_date%TYPE,
        int_from_date         gbm_ppf_loan_interest_details.int_from_date%TYPE,
        int_rate              gbm_ppf_loan_interest_details.int_rate%TYPE,
        int_rate_code         gbm_ppf_loan_interest_details.int_rate_code%TYPE,
        int_srl_num           gbm_ppf_loan_interest_details.int_srl_num%TYPE,
        int_to_date           gbm_ppf_loan_interest_details.int_to_date%TYPE,
        is_deleted            gbm_ppf_loan_interest_details.is_deleted%TYPE,
        ln_branch_id          gbm_ppf_loan_interest_details.ln_branch_id%TYPE,
        no_of_months          gbm_ppf_loan_interest_details.no_of_months%TYPE,
        outstanding_balance   gbm_ppf_loan_interest_details.outstanding_balance%TYPE,
        ppf_acct_num          gbm_ppf_loan_interest_details.ppf_acct_num%TYPE,
        ppf_cust_id           gbm_ppf_loan_interest_details.ppf_cust_id%TYPE,
        ppf_guard_id          gbm_ppf_loan_interest_details.ppf_guard_id%TYPE,
        ppf_ln_acct_num       gbm_ppf_loan_interest_details.ppf_ln_acct_num%TYPE,
        remarks               gbm_ppf_loan_interest_details.remarks%TYPE,
        scheme_code           gbm_ppf_loan_interest_details.scheme_code%TYPE,
        type_of_int           gbm_ppf_loan_interest_details.type_of_int%TYPE,
        verified_by           gbm_ppf_loan_interest_details.verified_by%TYPE,
        verified_date         gbm_ppf_loan_interest_details.verified_date%TYPE,
        verified_status       gbm_ppf_loan_interest_details.verified_status%TYPE
    );
    TYPE loan_int_det_tab IS
        TABLE OF loan_int_det_rec INDEX BY PLS_INTEGER;
    loan_int_det_tab_data   loan_int_det_tab;
    v_batch_no              NUMBER := 0;
    v_records_count         NUMBER;
    v_idx                   NUMBER;
    v_code                  NUMBER;
    v_msg                   VARCHAR2(2000);
    v_count                 NUMBER;
    v_int_calc_date         gbm_ppf_loan_interest_details.int_calc_date%TYPE;
    v_ln_branch_id          gbm_ppf_loan_interest_details.ln_branch_id%TYPE;
    v_outstanding_balance   gbm_ppf_loan_interest_details.outstanding_balance%TYPE;
    v_ppf_acct_num          gbm_ppf_loan_interest_details.ppf_acct_num%TYPE;
    v_ppf_cust_id           gbm_ppf_loan_interest_details.ppf_cust_id%TYPE;
    v_ppf_guard_id          gbm_ppf_loan_interest_details.ppf_guard_id%TYPE;
    v_remarks               gbm_ppf_loan_interest_details.remarks%TYPE;
BEGIN
    OPEN loan_int_det_cur FOR SELECT
                                  'SYSTEM' created_by,
                                  TO_DATE('01/01/2000', 'DD/MM/RRRR') created_date,
                                  interest_amt    int_calc_amt,
                                  NULL int_calc_date,
                                  to_date(int_from_date, 'DD/MM/RRRR') int_from_date,
                                  interest_rate   int_rate,
                                  'LNINT' int_rate_code,
                                  NULL int_srl_num,
                                  to_date(int_to_date, 'DD/MM/RRRR') int_to_date,
                                  'N' is_deleted,
                                  NULL ln_branch_id,
                                  NULL no_of_months,
                                  NULL outstanding_balance,
                                  NULL ppf_acct_num,
                                  NULL ppf_cust_id,
                                  NULL ppf_guard_id,
                                  loan_acct_num   ppf_ln_acct_num,
                                  NULL remarks,
                                  '0900' scheme_code,
                                  'L' type_of_int,
                                  'SYSTEM' verified_by,
                                  TO_DATE('01/01/2025', 'DD/MM/RRRR') verified_date,
                                  'Y' verified_status
                              FROM
                                  miggbm2.mig_gbm_ppf_loan_interest_details;

    LOOP
        FETCH loan_int_det_cur BULK COLLECT INTO loan_int_det_tab_data LIMIT l_batch_size;
        EXIT WHEN loan_int_det_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := loan_int_det_tab_data.count;
        FOR i IN 1..loan_int_det_tab_data.count LOOP BEGIN
            v_count := NULL;
            v_int_calc_date := NULL;
            v_ln_branch_id := NULL;
            v_outstanding_balance := NULL;
            v_ppf_acct_num := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_remarks := NULL;
            loan_int_det_tab_data(i).int_srl_num := seq_ppf_loan_closure.nextval;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.gbm_ppf_loan_master
            WHERE
                ppf_ln_acct_num = loan_int_det_tab_data(i).ppf_ln_acct_num
                AND ROWNUM = 1;

            IF v_count > 0 THEN
                SELECT
                    nvl(to_date(ln_closure_date, 'DD/MM/RRRR'), '01/01/2000'),
                    ln_branch_id,
                    ln_outstanding_amount,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    remarks
                INTO
                    v_int_calc_date,
                    v_ln_branch_id,
                    v_outstanding_balance,
                    v_ppf_acct_num,
                    v_ppf_cust_id,
                    v_ppf_guard_id,
                    v_remarks
                FROM
                    miggbm2.gbm_ppf_loan_master
                WHERE
                    ppf_ln_acct_num = loan_int_det_tab_data(i).ppf_ln_acct_num
                    AND ROWNUM = 1;

            END IF;

            loan_int_det_tab_data(i).int_calc_date := v_int_calc_date;
            loan_int_det_tab_data(i).ln_branch_id := v_ln_branch_id;
            loan_int_det_tab_data(i).outstanding_balance := v_outstanding_balance;
            loan_int_det_tab_data(i).ppf_acct_num := v_ppf_acct_num;
            loan_int_det_tab_data(i).ppf_cust_id := v_ppf_cust_id;
            loan_int_det_tab_data(i).ppf_guard_id := v_ppf_guard_id;
            loan_int_det_tab_data(i).remarks := v_remarks;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(loan_int_det_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'gbm_ppf_loan_interest_details'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..loan_int_det_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_loan_interest_details (
                    created_by,
                    created_date,
                    int_calc_amt,
                    int_calc_date,
                    int_from_date,
                    int_rate,
                    int_rate_code,
                    int_srl_num,
                    int_to_date,
                    is_deleted,
                    ln_branch_id,
                    no_of_months,
                    outstanding_balance,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    ppf_ln_acct_num,
                    remarks,
                    scheme_code,
                    type_of_int,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    loan_int_det_tab_data(i).created_by,
                    loan_int_det_tab_data(i).created_date,
                    loan_int_det_tab_data(i).int_calc_amt,
                    loan_int_det_tab_data(i).int_calc_date,
                    loan_int_det_tab_data(i).int_from_date,
                    loan_int_det_tab_data(i).int_rate,
                    loan_int_det_tab_data(i).int_rate_code,
                    loan_int_det_tab_data(i).int_srl_num,
                    loan_int_det_tab_data(i).int_to_date,
                    loan_int_det_tab_data(i).is_deleted,
                    loan_int_det_tab_data(i).ln_branch_id,
                    loan_int_det_tab_data(i).no_of_months,
                    loan_int_det_tab_data(i).outstanding_balance,
                    loan_int_det_tab_data(i).ppf_acct_num,
                    loan_int_det_tab_data(i).ppf_cust_id,
                    loan_int_det_tab_data(i).ppf_guard_id,
                    loan_int_det_tab_data(i).ppf_ln_acct_num,
                    loan_int_det_tab_data(i).remarks,
                    loan_int_det_tab_data(i).scheme_code,
                    loan_int_det_tab_data(i).type_of_int,
                    loan_int_det_tab_data(i).verified_by,
                    loan_int_det_tab_data(i).verified_date,
                    loan_int_det_tab_data(i).verified_status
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

                    log_mig_ppf_error(loan_int_det_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_loan_interest_details'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_loan_interest_details', v_records_count, 'COMPLETED');
        loan_int_det_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE loan_int_det_cur;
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
END msp_gbm_ppf_loan_interest_details;