CREATE OR REPLACE PROCEDURE msp_gbm_ppf_loan_acct_closure (
    msg_out OUT VARCHAR2
) AS

    TYPE loan_acct_cls_ref_cur IS REF CURSOR;
    loan_acct_cls_cur        loan_acct_cls_ref_cur;
    l_batch_size             CONSTANT PLS_INTEGER := 500;
    TYPE loan_acct_cls_rec IS RECORD (
        acct_branch_id           gbm_ppf_loan_acct_closure.acct_branch_id%TYPE,
        acct_hldr_name           gbm_ppf_loan_acct_closure.acct_hldr_name%TYPE,
        cbs_tran_id              gbm_ppf_loan_acct_closure.cbs_tran_id%TYPE,
        closure_branch_id        gbm_ppf_loan_acct_closure.closure_branch_id%TYPE,
        closure_date             gbm_ppf_loan_acct_closure.closure_date%TYPE,
        closure_remarks          gbm_ppf_loan_acct_closure.closure_remarks%TYPE,
        closure_request_by       gbm_ppf_loan_acct_closure.closure_request_by%TYPE,
        closure_settled_by       gbm_ppf_loan_acct_closure.closure_settled_by%TYPE,
        closure_type             gbm_ppf_loan_acct_closure.closure_type%TYPE,
        created_by               gbm_ppf_loan_acct_closure.created_by%TYPE,
        created_date             gbm_ppf_loan_acct_closure.created_date%TYPE,
        gbm_tran_id              gbm_ppf_loan_acct_closure.gbm_tran_id%TYPE,
        gbm_tran_ref_id          gbm_ppf_loan_acct_closure.gbm_tran_ref_id%TYPE,
        guard_name               gbm_ppf_loan_acct_closure.guard_name%TYPE,
        hldr_type                gbm_ppf_loan_acct_closure.hldr_type%TYPE,
        int_calc_amount          gbm_ppf_loan_acct_closure.int_calc_amount%TYPE,
        int_calc_from            gbm_ppf_loan_acct_closure.int_calc_from%TYPE,
        int_calc_to              gbm_ppf_loan_acct_closure.int_calc_to%TYPE,
        int_rate                 gbm_ppf_loan_acct_closure.int_rate%TYPE,
        is_deleted               gbm_ppf_loan_acct_closure.is_deleted%TYPE,
        ln_branch_id             gbm_ppf_loan_acct_closure.ln_branch_id%TYPE,
        ln_disburse_date         gbm_ppf_loan_acct_closure.ln_disburse_date%TYPE,
        opr_acct_num             gbm_ppf_loan_acct_closure.opr_acct_num%TYPE,
        payment_thru             gbm_ppf_loan_acct_closure.payment_thru%TYPE,
        ppf_acct_num             gbm_ppf_loan_acct_closure.ppf_acct_num%TYPE,
        ppf_cust_id              gbm_ppf_loan_acct_closure.ppf_cust_id%TYPE,
        ppf_guard_id             gbm_ppf_loan_acct_closure.ppf_guard_id%TYPE,
        ppf_ln_acct_num          gbm_ppf_loan_acct_closure.ppf_ln_acct_num%TYPE,
        ppf_operated_by          gbm_ppf_loan_acct_closure.ppf_operated_by%TYPE,
        principal_ln_amount      gbm_ppf_loan_acct_closure.principal_ln_amount%TYPE,
        pri_liability_amount     gbm_ppf_loan_acct_closure.pri_liability_amount%TYPE,
        scheme_code              gbm_ppf_loan_acct_closure.scheme_code%TYPE,
        srl_num                  gbm_ppf_loan_acct_closure.srl_num%TYPE,
        total_liability_amount   gbm_ppf_loan_acct_closure.total_liability_amount%TYPE,
        tran_date                gbm_ppf_loan_acct_closure.tran_date%TYPE,
        type_of_ln_acct          gbm_ppf_loan_acct_closure.type_of_ln_acct%TYPE,
        verified_by              gbm_ppf_loan_acct_closure.verified_by%TYPE,
        verified_date            gbm_ppf_loan_acct_closure.verified_date%TYPE,
        verified_status          gbm_ppf_loan_acct_closure.verified_status%TYPE
    );
    TYPE loan_acct_cls_tab IS
        TABLE OF loan_acct_cls_rec INDEX BY PLS_INTEGER;
    loan_acct_cls_tab_data   loan_acct_cls_tab;
    v_batch_no               NUMBER := 0;
    v_records_count          NUMBER;
    v_idx                    NUMBER;
    v_code                   NUMBER;
    v_msg                    VARCHAR2(2000);
    v_count                  NUMBER;
    v_cbs_tran_id            gbm_ppf_loan_acct_closure.cbs_tran_id%TYPE;
    v_gbm_tran_id            gbm_ppf_loan_acct_closure.gbm_tran_id%TYPE;
    v_opr_acct_num           gbm_ppf_loan_acct_closure.opr_acct_num%TYPE;
    v_ppf_cust_id            gbm_ppf_loan_acct_closure.ppf_cust_id%TYPE;
    v_ppf_guard_id           gbm_ppf_loan_acct_closure.ppf_guard_id%TYPE;
    v_acct_hldr_name         gbm_ppf_loan_acct_closure.acct_hldr_name%TYPE;
    v_guard_name             gbm_ppf_loan_acct_closure.guard_name%TYPE;
    v_hldr_type              gbm_ppf_loan_acct_closure.hldr_type%TYPE;
BEGIN
    OPEN loan_acct_cls_cur FOR SELECT
                                   sol_id            acct_branch_id,
                                   NULL acct_hldr_name,
                                   NULL cbs_tran_id,
                                   sol_id            closure_branch_id,
                                   NULL closure_date,
                                   NULL closure_remarks,
                                   'A' closure_request_by,
                                   NULL closure_settled_by,
                                   '1' closure_type,
                                   created_by        created_by,
                                   created_date      created_date,
                                   NULL gbm_tran_id,
                                   gbm_tran_ref_id   gbm_tran_ref_id,
                                   NULL guard_name,
                                   NULL hldr_type,
                                   NULL int_calc_amount,
                                   NULL int_calc_from,
                                   NULL int_calc_to,
                                   NULL int_rate,
                                   is_deleted        is_deleted,
                                   sol_id            ln_branch_id,
                                   NULL ln_disburse_date,
                                   NULL opr_acct_num,
                                   payment_through   payment_thru,
                                   ppf_acct_num      ppf_acct_num,
                                   NULL ppf_cust_id,
                                   NULL ppf_guard_id,
                                   loan_acct_num     ppf_ln_acct_num,
                                   NULL ppf_operated_by,
                                   NULL principal_ln_amount,
                                   '0' pri_liability_amount,
                                   '0900' scheme_code,
                                   NULL srl_num,
                                   NULL total_liability_amount,
                                   tran_date         tran_date,
                                   'N' type_of_ln_acct,
                                   verified_by       verified_by,
                                   verified_date     verified_date,
                                   verified_status   verified_status
                               FROM
                                   miggbm2.mig_gbm_ppf_loan_tran_details
                               WHERE
                                   is_closure = 'Y'
                               ORDER BY
                                   ppf_acct_num;

    LOOP
        FETCH loan_acct_cls_cur BULK COLLECT INTO loan_acct_cls_tab_data LIMIT l_batch_size;
        EXIT WHEN loan_acct_cls_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := loan_acct_cls_tab_data.count;
        FOR i IN 1..loan_acct_cls_tab_data.count LOOP BEGIN
            v_count := NULL;
            v_cbs_tran_id := NULL;
            v_gbm_tran_id := NULL;
            v_opr_acct_num := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_acct_hldr_name := NULL;
            v_guard_name := NULL;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = loan_acct_cls_tab_data(i).ppf_acct_num;

            SELECT
                acct_holder_first_name
                || acct_holder_last_name
                || acct_holder_middle_name,
                applicant_first_name
                || applicant_last_name
                || applicant_middle_name,
                is_minor
            INTO
                v_acct_hldr_name,
                v_guard_name,
                v_hldr_type
            FROM
                mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = loan_acct_cls_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            loan_acct_cls_tab_data(i).acct_hldr_name := v_acct_hldr_name;
            loan_acct_cls_tab_data(i).guard_name := v_guard_name;
            loan_acct_cls_tab_data(i).hldr_type :=
                CASE
                    WHEN v_hldr_type = 'Y' THEN
                        'M'
                    ELSE 'I'
                END;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(loan_acct_cls_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'GBM_PPF_LOAN_ACCT_CLOSURE'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..loan_acct_cls_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_loan_acct_closure (
                    acct_branch_id,
                    acct_hldr_name,
                    cbs_tran_id,
                    closure_branch_id,
                    closure_date,
                    closure_remarks,
                    closure_request_by,
                    closure_settled_by,
                    closure_type,
                    created_by,
                    created_date,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    guard_name,
                    hldr_type,
                    int_calc_amount,
                    int_calc_from,
                    int_calc_to,
                    int_rate,
                    is_deleted,
                    ln_branch_id,
                    ln_disburse_date,
                    opr_acct_num,
                    payment_thru,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    ppf_ln_acct_num,
                    ppf_operated_by,
                    principal_ln_amount,
                    pri_liability_amount,
                    scheme_code,
                    srl_num,
                    total_liability_amount,
                    tran_date,
                    type_of_ln_acct,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    loan_acct_cls_tab_data(i).acct_branch_id,
                    loan_acct_cls_tab_data(i).acct_hldr_name,
                    loan_acct_cls_tab_data(i).cbs_tran_id,
                    loan_acct_cls_tab_data(i).closure_branch_id,
                    loan_acct_cls_tab_data(i).closure_date,
                    loan_acct_cls_tab_data(i).closure_remarks,
                    loan_acct_cls_tab_data(i).closure_request_by,
                    loan_acct_cls_tab_data(i).closure_settled_by,
                    loan_acct_cls_tab_data(i).closure_type,
                    loan_acct_cls_tab_data(i).created_by,
                    loan_acct_cls_tab_data(i).created_date,
                    loan_acct_cls_tab_data(i).gbm_tran_id,
                    loan_acct_cls_tab_data(i).gbm_tran_ref_id,
                    loan_acct_cls_tab_data(i).guard_name,
                    loan_acct_cls_tab_data(i).hldr_type,
                    loan_acct_cls_tab_data(i).int_calc_amount,
                    loan_acct_cls_tab_data(i).int_calc_from,
                    loan_acct_cls_tab_data(i).int_calc_to,
                    loan_acct_cls_tab_data(i).int_rate,
                    loan_acct_cls_tab_data(i).is_deleted,
                    loan_acct_cls_tab_data(i).ln_branch_id,
                    loan_acct_cls_tab_data(i).ln_disburse_date,
                    loan_acct_cls_tab_data(i).opr_acct_num,
                    loan_acct_cls_tab_data(i).payment_thru,
                    loan_acct_cls_tab_data(i).ppf_acct_num,
                    loan_acct_cls_tab_data(i).ppf_cust_id,
                    loan_acct_cls_tab_data(i).ppf_guard_id,
                    loan_acct_cls_tab_data(i).ppf_ln_acct_num,
                    loan_acct_cls_tab_data(i).ppf_operated_by,
                    loan_acct_cls_tab_data(i).principal_ln_amount,
                    loan_acct_cls_tab_data(i).pri_liability_amount,
                    loan_acct_cls_tab_data(i).scheme_code,
                    loan_acct_cls_tab_data(i).srl_num,
                    loan_acct_cls_tab_data(i).total_liability_amount,
                    loan_acct_cls_tab_data(i).tran_date,
                    loan_acct_cls_tab_data(i).type_of_ln_acct,
                    loan_acct_cls_tab_data(i).verified_by,
                    loan_acct_cls_tab_data(i).verified_date,
                    loan_acct_cls_tab_data(i).verified_status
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

                    log_mig_ppf_error(loan_acct_cls_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'GBM_PPF_LOAN_ACCT_CLOSURE'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'GBM_PPF_LOAN_ACCT_CLOSURE', v_records_count, 'COMPLETED');
        loan_acct_cls_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE loan_acct_cls_cur;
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
END msp_gbm_ppf_loan_acct_closure;