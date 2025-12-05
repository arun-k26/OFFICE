CREATE OR REPLACE PROCEDURE msp_gbm_ppf_loan_master (
    msg_out OUT VARCHAR2
) AS

    TYPE loan_mast_ref_cur IS REF CURSOR;
    loan_mast_cur          loan_mast_ref_cur;
    l_batch_size           CONSTANT PLS_INTEGER := 500;
    TYPE loan_mast_rec IS RECORD (
        acct_branch_id          gbm_ppf_loan_master.acct_branch_id%TYPE,
        cbs_tran_id             gbm_ppf_loan_master.cbs_tran_id%TYPE,
        cert_bene_min_obt       gbm_ppf_loan_master.cert_bene_min_obt%TYPE,
        created_by              gbm_ppf_loan_master.created_by%TYPE,
        created_date            gbm_ppf_loan_master.created_date%TYPE,
        gbm_tran_id             gbm_ppf_loan_master.gbm_tran_id%TYPE,
        gbm_tran_ref_id         gbm_ppf_loan_master.gbm_tran_ref_id%TYPE,
        is_deleted              gbm_ppf_loan_master.is_deleted%TYPE,
        ln_acct_status          gbm_ppf_loan_master.ln_acct_status%TYPE,
        ln_branch_id            gbm_ppf_loan_master.ln_branch_id%TYPE,
        ln_closure_date         gbm_ppf_loan_master.ln_closure_date%TYPE,
        ln_disburse_amount      gbm_ppf_loan_master.ln_disburse_amount%TYPE,
        ln_disburse_date        gbm_ppf_loan_master.ln_disburse_date%TYPE,
        ln_elig_amount          gbm_ppf_loan_master.ln_elig_amount%TYPE,
        ln_elig_end_date        gbm_ppf_loan_master.ln_elig_end_date%TYPE,
        ln_elig_percent         gbm_ppf_loan_master.ln_elig_percent%TYPE,
        ln_elig_start_date      gbm_ppf_loan_master.ln_elig_start_date%TYPE,
        ln_outstanding_amount   gbm_ppf_loan_master.ln_outstanding_amount%TYPE,
        opr_acct_num            gbm_ppf_loan_master.opr_acct_num%TYPE,
        payment_thru            gbm_ppf_loan_master.payment_thru%TYPE,
        ppf_acct_num            gbm_ppf_loan_master.ppf_acct_num%TYPE,
        ppf_cust_id             gbm_ppf_loan_master.ppf_cust_id%TYPE,
        ppf_guard_id            gbm_ppf_loan_master.ppf_guard_id%TYPE,
        ppf_ln_acct_num         gbm_ppf_loan_master.ppf_ln_acct_num%TYPE,
        remarks                 gbm_ppf_loan_master.remarks%TYPE,
        scheme_code             gbm_ppf_loan_master.scheme_code%TYPE,
        tran_date               gbm_ppf_loan_master.tran_date%TYPE,
        tran_mode               gbm_ppf_loan_master.tran_mode%TYPE,
        verified_by             gbm_ppf_loan_master.verified_by%TYPE,
        verified_date           gbm_ppf_loan_master.verified_date%TYPE,
        verified_status         gbm_ppf_loan_master.verified_status%TYPE
    );
    TYPE loan_mast_tab IS
        TABLE OF loan_mast_rec INDEX BY PLS_INTEGER;
    loan_mast_tab_data     loan_mast_tab;
    v_batch_no             NUMBER := 0;
    v_records_count        NUMBER;
    v_idx                  NUMBER;
    v_code                 NUMBER;
    v_msg                  VARCHAR2(2000);
    v_count                NUMBER;
    v_cbs_tran_id          gbm_ppf_loan_master.cbs_tran_id%TYPE;
    v_gbm_tran_id          gbm_ppf_loan_master.gbm_tran_id%TYPE;
    v_opr_acct_num         gbm_ppf_loan_master.opr_acct_num%TYPE;
    v_cert_bene_min_obt    gbm_ppf_loan_master.cert_bene_min_obt%TYPE;
    v_ppf_cust_id          gbm_ppf_acct_maintenance.ppf_cust_id%TYPE;
    v_ppf_guard_id         gbm_ppf_acct_maintenance.ppf_guard_id%TYPE;
    v_ppf_open_date        gbm_ppf_acct_maintenance.ppf_open_date%TYPE;
    v_fy_end_date          DATE;
    v_ln_elig_start_date   gbm_ppf_loan_master.ln_elig_start_date%TYPE;
    v_ln_elig_end_date     gbm_ppf_loan_master.ln_elig_end_date%TYPE;
BEGIN
    OPEN loan_mast_cur FOR SELECT
                               sol_id                 acct_branch_id,
                               NULL cbs_tran_id,
                               NULL cert_bene_min_obt,
                               created_by             created_by,
                               to_date(created_date, 'DD/MM/RRRR') created_date,
                               NULL gbm_tran_id,
                               gbm_tran_ref_id        gbm_tran_ref_id,
                               is_deleted             is_deleted,
                               loan_status            ln_acct_status,
                               sol_id                 ln_branch_id,
                               to_date(loan_closure_date, 'DD/MM/RRRR') ln_closure_date,
                               amt_disbursed          ln_disburse_amount,
                               to_date(disburse_date, 'DD/MM/RRRR') ln_disburse_date,
                               eligible_amt           ln_elig_amount,
                               NULL ln_elig_end_date,
                               '25' ln_elig_percent,
                               NULL ln_elig_start_date,
                               loan_outstanding_amt   ln_outstanding_amount,
                               NULL opr_acct_num,
                               nvl(payment_through, 'T') payment_thru,
                               ppf_acct_num           ppf_acct_num,
                               NULL ppf_cust_id,
                               NULL ppf_guard_id,
                               loan_acct_num          ppf_ln_acct_num,
                               remarks                remarks,
                               '0900' scheme_code,
                               to_date(disburse_date, 'DD/MM/RRRR') tran_date,
                               disburse_mode          tran_mode,
                               verified_by            verified_by,
                               to_date(verified_date, 'DD/MM/RRRR') verified_date,
                               verified_status        verified_status
                           FROM
                               miggbm2.mig_gbm_ppf_loan_master
--                           WHERE
--                               ppf_acct_num IN (
--                                   '00012PPF000000000009'
----                                   '0103PPF0000000000002',
----                                   '0150PPF0000000000115',
----                                   '101PPF00000000000059',
----                                   '31900PPF000000000415'
--                               )
                           ORDER BY
                               ppf_acct_num;

    LOOP
        FETCH loan_mast_cur BULK COLLECT INTO loan_mast_tab_data LIMIT l_batch_size;
        EXIT WHEN loan_mast_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := loan_mast_tab_data.count;
        FOR i IN 1..loan_mast_tab_data.count LOOP BEGIN
            v_count := NULL;
            v_cbs_tran_id := NULL;
            v_gbm_tran_id := NULL;
            v_opr_acct_num := NULL;
            v_cert_bene_min_obt := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_ppf_open_date := NULL;
            v_fy_end_date := NULL;
            v_ln_elig_start_date := NULL;
            v_ln_elig_end_date := NULL;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.gbm_transaction_table
            WHERE
                gbm_tran_ref_id = loan_mast_tab_data(i).gbm_tran_ref_id;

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
                    gbm_tran_ref_id = loan_mast_tab_data(i).gbm_tran_ref_id
                    AND tran_date = loan_mast_tab_data(i).ln_disburse_date
                    AND ROWNUM = 1;

            ELSE
                v_cbs_tran_id := 'MIG_CBSID';
                v_gbm_tran_id := 'MIG_GBM_TRAN_REF_ID';
            END IF;

            loan_mast_tab_data(i).cbs_tran_id := v_cbs_tran_id;
            loan_mast_tab_data(i).gbm_tran_id := v_gbm_tran_id;
            v_count := 0;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = loan_mast_tab_data(i).ppf_acct_num;

            IF v_count > 0 THEN
                SELECT
                    sb_account,
                    decode(is_minor, 'Y', 'M', 'N', 'I') AS is_minor
                INTO
                    v_opr_acct_num,
                    v_cert_bene_min_obt
                FROM
                    miggbm2.mig_gbm_ppf_acct_holder
                WHERE
                    ppf_acct_num = loan_mast_tab_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            ELSE
                v_opr_acct_num := NULL;
                v_cert_bene_min_obt := NULL;
            END IF;

            loan_mast_tab_data(i).opr_acct_num := v_opr_acct_num;
            loan_mast_tab_data(i).cert_bene_min_obt := v_cert_bene_min_obt;
            v_count := 0;
            SELECT
                COUNT(*)
            INTO v_count
            FROM
                miggbm2.gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = loan_mast_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            IF v_count > 0 THEN
                SELECT
                    ppf_cust_id,
                    ppf_guard_id,
                    ppf_open_date
                INTO
                    v_ppf_cust_id,
                    v_ppf_guard_id,
                    v_ppf_open_date
                FROM
                    miggbm2.gbm_ppf_acct_maintenance
                WHERE
                    ppf_acct_num = loan_mast_tab_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            END IF;

            loan_mast_tab_data(i).ppf_cust_id := v_ppf_cust_id;
            loan_mast_tab_data(i).ppf_guard_id := v_ppf_guard_id;
            IF v_ppf_open_date IS NOT NULL THEN
                v_fy_end_date :=
                    CASE
                        WHEN to_char(v_ppf_open_date, 'MM') <= '03' THEN
                            to_date('31/03/' || to_char(v_ppf_open_date, 'RRRR'), 'DD/MM/RRRR')
                        ELSE to_date('31/03/'
                                     ||(to_char(v_ppf_open_date, 'RRRR') + 1), 'DD/MM/RRRR')
                    END;

                v_ln_elig_start_date := add_months(v_fy_end_date, 12) + 1;
                v_ln_elig_end_date := add_months(v_fy_end_date, 60);
                loan_mast_tab_data(i).ln_elig_start_date := v_ln_elig_start_date;
                loan_mast_tab_data(i).ln_elig_end_date := v_ln_elig_end_date;
            ELSE
                v_ln_elig_start_date := '01/04/2000';
                v_ln_elig_end_date := '01/04/2000';
                loan_mast_tab_data(i).ln_elig_start_date := v_ln_elig_start_date;
                loan_mast_tab_data(i).ln_elig_end_date := v_ln_elig_end_date;
            END IF;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(loan_mast_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'GBM_PPF_LOAN_MASTER'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..loan_mast_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_loan_master (
                    acct_branch_id,
                    cbs_tran_id,
                    cert_bene_min_obt,
                    created_by,
                    created_date,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    is_deleted,
                    ln_acct_status,
                    ln_branch_id,
                    ln_closure_date,
                    ln_disburse_amount,
                    ln_disburse_date,
                    ln_elig_amount,
                    ln_elig_end_date,
                    ln_elig_percent,
                    ln_elig_start_date,
                    ln_outstanding_amount,
                    opr_acct_num,
                    payment_thru,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    ppf_ln_acct_num,
                    remarks,
                    scheme_code,
                    tran_date,
                    tran_mode,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    loan_mast_tab_data(i).acct_branch_id,
                    loan_mast_tab_data(i).cbs_tran_id,
                    loan_mast_tab_data(i).cert_bene_min_obt,
                    loan_mast_tab_data(i).created_by,
                    loan_mast_tab_data(i).created_date,
                    loan_mast_tab_data(i).gbm_tran_id,
                    loan_mast_tab_data(i).gbm_tran_ref_id,
                    loan_mast_tab_data(i).is_deleted,
                    loan_mast_tab_data(i).ln_acct_status,
                    loan_mast_tab_data(i).ln_branch_id,
                    loan_mast_tab_data(i).ln_closure_date,
                    loan_mast_tab_data(i).ln_disburse_amount,
                    loan_mast_tab_data(i).ln_disburse_date,
                    loan_mast_tab_data(i).ln_elig_amount,
                    loan_mast_tab_data(i).ln_elig_end_date,
                    loan_mast_tab_data(i).ln_elig_percent,
                    loan_mast_tab_data(i).ln_elig_start_date,
                    loan_mast_tab_data(i).ln_outstanding_amount,
                    loan_mast_tab_data(i).opr_acct_num,
                    loan_mast_tab_data(i).payment_thru,
                    loan_mast_tab_data(i).ppf_acct_num,
                    loan_mast_tab_data(i).ppf_cust_id,
                    loan_mast_tab_data(i).ppf_guard_id,
                    loan_mast_tab_data(i).ppf_ln_acct_num,
                    loan_mast_tab_data(i).remarks,
                    loan_mast_tab_data(i).scheme_code,
                    loan_mast_tab_data(i).tran_date,
                    loan_mast_tab_data(i).tran_mode,
                    loan_mast_tab_data(i).verified_by,
                    loan_mast_tab_data(i).verified_date,
                    loan_mast_tab_data(i).verified_status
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

                    log_mig_ppf_error(loan_mast_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'GBM_PPF_LOAN_MASTER');
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'GBM_PPF_LOAN_MASTER', v_records_count, 'COMPLETED');
        loan_mast_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE loan_mast_cur;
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
END msp_gbm_ppf_loan_master;