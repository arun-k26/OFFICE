CREATE OR REPLACE PROCEDURE msp_gbm_ppf_loan_tran_details (
    msg_out OUT VARCHAR2
) AS

    TYPE loan_tran_det_ref_cur IS REF CURSOR;
    loan_tran_det_cur        loan_tran_det_ref_cur;
    l_batch_size             CONSTANT PLS_INTEGER := 500;
    TYPE loan_tran_det_rec IS RECORD (
        acct_branch_id          gbm_ppf_loan_tran_details.acct_branch_id%TYPE,
        cbs_tran_id             gbm_ppf_loan_tran_details.cbs_tran_id%TYPE,
        created_by              gbm_ppf_loan_tran_details.created_by%TYPE,
        created_date            gbm_ppf_loan_tran_details.created_date%TYPE,
        gbm_tran_id             gbm_ppf_loan_tran_details.gbm_tran_id%TYPE,
        gbm_tran_ref_id         gbm_ppf_loan_tran_details.gbm_tran_ref_id%TYPE,
        inst_amount             gbm_ppf_loan_tran_details.inst_amount%TYPE,
        inst_date               gbm_ppf_loan_tran_details.inst_date%TYPE,
        inst_number             gbm_ppf_loan_tran_details.inst_number%TYPE,
        inst_type               gbm_ppf_loan_tran_details.inst_type%TYPE,
        is_deleted              gbm_ppf_loan_tran_details.is_deleted%TYPE,
        is_loan_repay           gbm_ppf_loan_tran_details.is_loan_repay%TYPE,
        ln_branch_id            gbm_ppf_loan_tran_details.ln_branch_id%TYPE,
        ln_disburse_amount      gbm_ppf_loan_tran_details.ln_disburse_amount%TYPE,
        ln_int_balance_exist    gbm_ppf_loan_tran_details.ln_int_balance_exist%TYPE,
        ln_int_repaid_sofar     gbm_ppf_loan_tran_details.ln_int_repaid_sofar%TYPE,
        ln_pri_balance_exist    gbm_ppf_loan_tran_details.ln_pri_balance_exist%TYPE,
        ln_pri_repaid_sofar     gbm_ppf_loan_tran_details.ln_pri_repaid_sofar%TYPE,
        ln_srl_num              gbm_ppf_loan_tran_details.ln_srl_num%TYPE,
        ln_tran_amount          gbm_ppf_loan_tran_details.ln_tran_amount%TYPE,
        ln_tran_date            gbm_ppf_loan_tran_details.ln_tran_date%TYPE,
        ln_tran_particulars     gbm_ppf_loan_tran_details.ln_tran_particulars%TYPE,
        ln_tran_type            gbm_ppf_loan_tran_details.ln_tran_type%TYPE,
        new_ln_balance_amount   gbm_ppf_loan_tran_details.new_ln_balance_amount%TYPE,
        old_ln_balance_amount   gbm_ppf_loan_tran_details.old_ln_balance_amount%TYPE,
        opr_acct_num            gbm_ppf_loan_tran_details.opr_acct_num%TYPE,
        ppf_acct_num            gbm_ppf_loan_tran_details.ppf_acct_num%TYPE,
        ppf_cust_id             gbm_ppf_loan_tran_details.ppf_cust_id%TYPE,
        ppf_guard_id            gbm_ppf_loan_tran_details.ppf_guard_id%TYPE,
        ppf_ln_acct_num         gbm_ppf_loan_tran_details.ppf_ln_acct_num%TYPE,
        remarks                 gbm_ppf_loan_tran_details.remarks%TYPE,
        scheme_code             gbm_ppf_loan_tran_details.scheme_code%TYPE,
        tran_mode               gbm_ppf_loan_tran_details.tran_mode%TYPE,
        value_date              gbm_ppf_loan_tran_details.value_date%TYPE,
        verified_by             gbm_ppf_loan_tran_details.verified_by%TYPE,
        verified_date           gbm_ppf_loan_tran_details.verified_date%TYPE,
        verified_status         gbm_ppf_loan_tran_details.verified_status%TYPE
    );
    TYPE loan_tran_det_tab IS
        TABLE OF loan_tran_det_rec INDEX BY PLS_INTEGER;
    loan_tran_det_tab_data   loan_tran_det_tab;
    v_batch_no               NUMBER := 0;
    v_records_count          NUMBER;
    v_idx                    NUMBER;
    v_code                   NUMBER;
    v_msg                    VARCHAR2(2000);
    v_count                  NUMBER;
    v_cbs_tran_id            gbm_ppf_loan_tran_details.cbs_tran_id%TYPE;
    v_gbm_tran_id            gbm_ppf_loan_tran_details.gbm_tran_id%TYPE;
    v_inst_date              gbm_ppf_loan_tran_details.inst_date%TYPE;
    v_inst_number            gbm_ppf_loan_tran_details.inst_number%TYPE;
    v_inst_type              gbm_ppf_loan_tran_details.inst_type%TYPE;
    v_opr_acct_num           gbm_ppf_loan_tran_details.opr_acct_num%TYPE;
    v_ppf_cust_id            gbm_ppf_loan_tran_details.ppf_cust_id%TYPE;
    v_ppf_guard_id           gbm_ppf_loan_tran_details.ppf_guard_id%TYPE;
BEGIN
    OPEN loan_tran_det_cur FOR SELECT
                                   sol_id            acct_branch_id,
                                   NULL cbs_tran_id,
                                   created_by        created_by,
                                   to_date(created_date, 'DD/MM/RRRR') created_date,
                                   NULL gbm_tran_id,
                                   gbm_tran_ref_id   gbm_tran_ref_id,
                                   loan_amount       inst_amount,
                                   NULL inst_date,
                                   NULL inst_number,
                                   NULL inst_type,
                                   is_deleted        is_deleted,
                                   is_repay          is_loan_repay,
                                   sol_id            ln_branch_id,
                                   loan_amount       ln_disburse_amount,
                                   NULL ln_int_balance_exist,
                                   NULL ln_int_repaid_sofar,
                                   NULL ln_pri_balance_exist,
                                   NULL ln_pri_repaid_sofar,
                                   NULL ln_srl_num,
                                   loan_amount       ln_tran_amount,
                                   to_date(tran_date, 'DD/MM/RRRR') ln_tran_date,
                                   remarks           ln_tran_particulars,
                                   'P' ln_tran_type,
                                   NULL new_ln_balance_amount,
                                   NULL old_ln_balance_amount,
                                   NULL opr_acct_num,
                                   ppf_acct_num      ppf_acct_num,
                                   NULL ppf_cust_id,
                                   NULL ppf_guard_id,
                                   loan_acct_num     ppf_ln_acct_num,
                                   remarks           remarks,
                                   '0900' scheme_code,
                                   tran_mode         tran_mode,
                                   to_date(value_date, 'DD/MM/RRRR') value_date,
                                   verified_by       verified_by,
                                   to_date(verified_date, 'DD/MM/RRRR') verified_date,
                                   verified_status   verified_status
                               FROM
                                   miggbm2.mig_gbm_ppf_loan_tran_details
                               ORDER BY
                                   ppf_acct_num;

    LOOP
        FETCH loan_tran_det_cur BULK COLLECT INTO loan_tran_det_tab_data LIMIT l_batch_size;
        EXIT WHEN loan_tran_det_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := loan_tran_det_tab_data.count;
        FOR i IN 1..loan_tran_det_tab_data.count LOOP BEGIN
            v_count := NULL;
            v_cbs_tran_id := NULL;
            v_gbm_tran_id := NULL;
            v_inst_date := NULL;
            v_inst_number := NULL;
            v_inst_type := NULL;
            v_opr_acct_num := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            loan_tran_det_tab_data(i).ln_srl_num := seq_gbm_ppf_loan_tran_dtls.nextval;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.mig_gbm_transaction_table
            WHERE
                gbm_tran_ref_id = loan_tran_det_tab_data(i).gbm_tran_ref_id;

            IF v_count > 0 THEN
                SELECT
                    nvl(finacle_tran_id, 'CBS_ID'),
                    gbm_tran_id
                INTO
                    v_cbs_tran_id,
                    v_gbm_tran_id
                FROM
                    miggbm2.mig_gbm_transaction_table
                WHERE
                    gbm_tran_ref_id = loan_tran_det_tab_data(i).gbm_tran_ref_id
                    AND ROWNUM = 1;

            ELSE
                v_cbs_tran_id := 'MIG_CBSID';
                v_gbm_tran_id := 'MIG_GBM_TRAN_REF_ID';
            END IF;

            loan_tran_det_tab_data(i).cbs_tran_id := v_cbs_tran_id;
            loan_tran_det_tab_data(i).gbm_tran_id := v_gbm_tran_id;
            v_count := NULL;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.gbm_instrument_details
            WHERE
                gbm_tran_ref_id = loan_tran_det_tab_data(i).gbm_tran_ref_id;

            IF v_count > 0 THEN
                SELECT
                    to_date(inst_date, 'DD/MM/RRRR'),
                    inst_number,
                    inst_type
                INTO
                    v_inst_date,
                    v_inst_number,
                    v_inst_type
                FROM
                    miggbm2.gbm_instrument_details
                WHERE
                    gbm_tran_ref_id = loan_tran_det_tab_data(i).gbm_tran_ref_id
                    AND ROWNUM = 1;

            ELSE
                v_inst_date := TO_DATE('01/01/2000', 'DD/MM/RRRR');
                v_inst_number := '1234567890';
                v_inst_type := 'TYP_P';
            END IF;

            loan_tran_det_tab_data(i).inst_date := v_inst_date;
            loan_tran_det_tab_data(i).inst_number := v_inst_number;
            loan_tran_det_tab_data(i).inst_type := v_inst_type;
            v_count := NULL;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.gbm_ppf_loan_master
            WHERE
                ppf_acct_num = loan_tran_det_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            IF v_count > 0 THEN
                SELECT
                    opr_acct_num,
                    ppf_cust_id,
                    ppf_guard_id
                INTO
                    v_opr_acct_num,
                    v_ppf_cust_id,
                    v_ppf_guard_id
                FROM
                    miggbm2.gbm_ppf_loan_master
                WHERE
                    ppf_acct_num = loan_tran_det_tab_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            END IF;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(loan_tran_det_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'GBM_PPF_LOAN_TRAN_DETAILS'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..loan_tran_det_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_loan_tran_details (
                    acct_branch_id,
                    cbs_tran_id,
                    created_by,
                    created_date,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    inst_amount,
                    inst_date,
                    inst_number,
                    inst_type,
                    is_deleted,
                    is_loan_repay,
                    ln_branch_id,
                    ln_disburse_amount,
                    ln_int_balance_exist,
                    ln_int_repaid_sofar,
                    ln_pri_balance_exist,
                    ln_pri_repaid_sofar,
                    ln_srl_num,
                    ln_tran_amount,
                    ln_tran_date,
                    ln_tran_particulars,
                    ln_tran_type,
                    new_ln_balance_amount,
                    old_ln_balance_amount,
                    opr_acct_num,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    ppf_ln_acct_num,
                    remarks,
                    scheme_code,
                    tran_mode,
                    value_date,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    loan_tran_det_tab_data(i).acct_branch_id,
                    loan_tran_det_tab_data(i).cbs_tran_id,
                    loan_tran_det_tab_data(i).created_by,
                    loan_tran_det_tab_data(i).created_date,
                    loan_tran_det_tab_data(i).gbm_tran_id,
                    loan_tran_det_tab_data(i).gbm_tran_ref_id,
                    loan_tran_det_tab_data(i).inst_amount,
                    loan_tran_det_tab_data(i).inst_date,
                    loan_tran_det_tab_data(i).inst_number,
                    loan_tran_det_tab_data(i).inst_type,
                    loan_tran_det_tab_data(i).is_deleted,
                    loan_tran_det_tab_data(i).is_loan_repay,
                    loan_tran_det_tab_data(i).ln_branch_id,
                    loan_tran_det_tab_data(i).ln_disburse_amount,
                    loan_tran_det_tab_data(i).ln_int_balance_exist,
                    loan_tran_det_tab_data(i).ln_int_repaid_sofar,
                    loan_tran_det_tab_data(i).ln_pri_balance_exist,
                    loan_tran_det_tab_data(i).ln_pri_repaid_sofar,
                    loan_tran_det_tab_data(i).ln_srl_num,
                    loan_tran_det_tab_data(i).ln_tran_amount,
                    loan_tran_det_tab_data(i).ln_tran_date,
                    loan_tran_det_tab_data(i).ln_tran_particulars,
                    loan_tran_det_tab_data(i).ln_tran_type,
                    loan_tran_det_tab_data(i).new_ln_balance_amount,
                    loan_tran_det_tab_data(i).old_ln_balance_amount,
                    loan_tran_det_tab_data(i).opr_acct_num,
                    loan_tran_det_tab_data(i).ppf_acct_num,
                    loan_tran_det_tab_data(i).ppf_cust_id,
                    loan_tran_det_tab_data(i).ppf_guard_id,
                    loan_tran_det_tab_data(i).ppf_ln_acct_num,
                    loan_tran_det_tab_data(i).remarks,
                    loan_tran_det_tab_data(i).scheme_code,
                    loan_tran_det_tab_data(i).tran_mode,
                    loan_tran_det_tab_data(i).value_date,
                    loan_tran_det_tab_data(i).verified_by,
                    loan_tran_det_tab_data(i).verified_date,
                    loan_tran_det_tab_data(i).verified_status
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

                    log_mig_ppf_error(loan_tran_det_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'GBM_PPF_LOAN_TRAN_DETAILS'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'GBM_PPF_LOAN_TRAN_DETAILS', v_records_count, 'COMPLETED');
        loan_tran_det_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE loan_tran_det_cur;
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
END msp_gbm_ppf_loan_tran_details;