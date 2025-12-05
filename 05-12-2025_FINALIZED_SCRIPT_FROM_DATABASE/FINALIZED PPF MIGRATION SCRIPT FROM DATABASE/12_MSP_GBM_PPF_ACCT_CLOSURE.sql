CREATE OR REPLACE PROCEDURE msp_gbm_ppf_acct_closure (
    msg_out OUT VARCHAR2
) AS

    TYPE gpac_ref_cur IS REF CURSOR;
    gpac_cur            gpac_ref_cur;
    l_batch_size        CONSTANT PLS_INTEGER := 500;
    TYPE gpac_table_rec IS RECORD (
        acct_branch_id            gbm_ppf_acct_closure.acct_branch_id%TYPE,
        acct_hldr_name            gbm_ppf_acct_closure.acct_hldr_name%TYPE,
        closure_branch_id         gbm_ppf_acct_closure.closure_branch_id%TYPE,
        closure_date              gbm_ppf_acct_closure.closure_date%TYPE,
        closure_reason            gbm_ppf_acct_closure.closure_reason%TYPE,
        closure_remarks           gbm_ppf_acct_closure.closure_remarks%TYPE,
        closure_request_by        gbm_ppf_acct_closure.closure_request_by%TYPE,
        closure_settled_to        gbm_ppf_acct_closure.closure_settled_to%TYPE,
        closure_thru              gbm_ppf_acct_closure.closure_thru%TYPE,
        closure_type              gbm_ppf_acct_closure.closure_type%TYPE,
        created_by                gbm_ppf_acct_closure.created_by%TYPE,
        created_date              gbm_ppf_acct_closure.created_date%TYPE,
        death_cert_receive        gbm_ppf_acct_closure.death_cert_receive%TYPE,
        gbm_tran_id               gbm_ppf_acct_closure.gbm_tran_id%TYPE,
        gbm_tran_ref_id           gbm_ppf_acct_closure.gbm_tran_ref_id%TYPE,
        gross_amount              gbm_ppf_acct_closure.gross_amount%TYPE,
        guard_date_of_death       gbm_ppf_acct_closure.guard_date_of_death%TYPE,
        guard_name                gbm_ppf_acct_closure.guard_name%TYPE,
        hldr_date_of_birth        gbm_ppf_acct_closure.hldr_date_of_birth%TYPE,
        hldr_date_of_death        gbm_ppf_acct_closure.hldr_date_of_death%TYPE,
        hldr_type                 gbm_ppf_acct_closure.hldr_type%TYPE,
        id                        gbm_ppf_acct_closure.id%TYPE,
        int_calc_amount           gbm_ppf_acct_closure.int_calc_amount%TYPE,
        int_calc_from_date        gbm_ppf_acct_closure.int_calc_from_date%TYPE,
        int_calc_rate             gbm_ppf_acct_closure.int_calc_rate%TYPE,
        int_calc_to_date          gbm_ppf_acct_closure.int_calc_to_date%TYPE,
        is_deleted                gbm_ppf_acct_closure.is_deleted%TYPE,
        maturity_date             gbm_ppf_acct_closure.maturity_date%TYPE,
        oper_acct_number          gbm_ppf_acct_closure.oper_acct_number%TYPE,
        ppf_acct_num              gbm_ppf_acct_closure.ppf_acct_num%TYPE,
        ppf_amt                   gbm_ppf_acct_closure.ppf_amt%TYPE,
        ppf_cust_id               gbm_ppf_acct_closure.ppf_cust_id%TYPE,
        ppf_deposit_period        gbm_ppf_acct_closure.ppf_deposit_period%TYPE,
        ppf_guard_id              gbm_ppf_acct_closure.ppf_guard_id%TYPE,
        ppf_open_date             gbm_ppf_acct_closure.ppf_open_date%TYPE,
        preclose_docs_recd        gbm_ppf_acct_closure.preclose_docs_recd%TYPE,
        preclose_docs_recd_date   gbm_ppf_acct_closure.preclose_docs_recd_date%TYPE,
        preclose_doc_date         gbm_ppf_acct_closure.preclose_doc_date%TYPE,
        reason_preclose           gbm_ppf_acct_closure.reason_preclose%TYPE,
        recint_calc_amount        gbm_ppf_acct_closure.recint_calc_amount%TYPE,
        recint_calc_from_date     gbm_ppf_acct_closure.recint_calc_from_date%TYPE,
        recint_calc_to_date       gbm_ppf_acct_closure.recint_calc_to_date%TYPE,
        total_amount_paid         gbm_ppf_acct_closure.total_amount_paid%TYPE,
        tran_mode                 gbm_ppf_acct_closure.tran_mode%TYPE,
        tran_type                 gbm_ppf_acct_closure.tran_type%TYPE,
        value_date                gbm_ppf_acct_closure.value_date%TYPE,
        verified_by               gbm_ppf_acct_closure.verified_by%TYPE,
        verified_date             gbm_ppf_acct_closure.verified_date%TYPE,
        verified_status           gbm_ppf_acct_closure.verified_status%TYPE
    );
    TYPE gpac_table_tab IS
        TABLE OF gpac_table_rec INDEX BY PLS_INTEGER;
    gpac_table_data     gpac_table_tab;
    v_batch_no          NUMBER := 0;
    v_records_count     NUMBER;
    v_idx               NUMBER;
    v_code              NUMBER;
    v_msg               VARCHAR2(2000);
    v_gbm_tran_id       gbm_ppf_transfer_details.gbm_tran_id%TYPE;
    v_gbm_tran_ref_id   gbm_ppf_transfer_details.gbm_tran_ref_id%TYPE;
    v_count_l           NUMBER;
    v_ppf_cust_id       gbm_ppf_acct_maintenance.ppf_cust_id%TYPE;
    v_ppf_guard_id      gbm_ppf_acct_maintenance.ppf_guard_id%TYPE;
    v_tran_mode         mig_gbm_transaction_table.tran_mode%TYPE;
    v_tran_amount       mig_gbm_ppf_transaction_details.tran_amount%TYPE;
    v_value_date        mig_gbm_ppf_transaction_details.value_date%TYPE;
    v_last_mod_by       mig_gbm_ppf_transaction_details.last_mod_by%TYPE;
    v_last_mod_date     mig_gbm_ppf_transaction_details.last_mod_date%TYPE;
BEGIN
    OPEN gpac_cur FOR SELECT
                          sol_id       acct_branch_id,
                          substr(acct_holder_first_name
                                 || ' '
                                 || acct_holder_last_name
                                 || ' '
                                 || acct_holder_middle_name, 1, 150),
                          sol_id       closure_branch_id,
                          to_date(acct_close_date, 'dd/mm/rrrr') closure_date,
                          NULL closure_reason,
                          substr(close_remarks, 1, 250) closure_remarks,
                          'A' closure_request_by,
                          'ACCT_HOLDER' closure_settled_to,
                          NULL closure_thru,
                          '1' closure_type,
                          substr(created_by, 1, 15),
                          to_date(created_date, 'dd/mm/rrrr'),
                          to_date(dod, 'dd/mm/rrrr') death_cert_receive,
                          NULL gbm_tran_id,
                          NULL gbm_tran_ref_id,
                          0 gross_amount,
                          NULL guard_date_of_death,
                          NULL guard_name,
                          to_date(dob, 'dd/mm/rrrr') hldr_date_of_birth,
                          to_date(dod, 'dd/mm/rrrr') hldr_date_of_death,
                          NULL hldr_type,
                          NULL id,
                          NULL int_calc_amount,
                          NULL int_calc_from_date,
                          NULL int_calc_rate,
                          NULL int_calc_to_date,
                          is_deleted,
                          to_date(maturity_date, 'dd/mm/rrrr'),
                          sb_account   oper_acct_number,
                          ppf_acct_num,
                          ppf_amt,
                          NULL ppf_cust_id,
                          '15' ppf_deposit_period,
                          NULL ppf_guard_id,
                          to_date(acct_open_date, 'dd/mm/rrrr') ppf_open_date,
                          NULL preclose_docs_recd,
                          NULL preclose_docs_recd_date,
                          NULL preclose_doc_date,
                          NULL reason_preclose,
                          NULL recint_calc_amount,
                          NULL recint_calc_from_date,
                          NULL recint_calc_to_date,
                          NULL total_amount_paid,
                          NULL tran_mode,
                          'P' tran_type,
                          NULL value_date,
                          NULL verified_by,
                          NULL verified_date,
                          NULL verified_status
                      FROM
                          mig_gbm_ppf_acct_holder
                      WHERE
                          acct_status = 'X'
                          AND ppf_acct_num = '43710PPF000000000019';

    LOOP
        FETCH gpac_cur BULK COLLECT INTO gpac_table_data LIMIT l_batch_size;
        EXIT WHEN gpac_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gpac_table_data.count;
        FOR i IN 1..gpac_table_data.count LOOP
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_ppf_acct_preclosure
            WHERE
                ppf_acct_num = gpac_table_data(i).ppf_acct_num;

            IF v_count_l > 0 THEN
                IF gpac_table_data(i).hldr_date_of_death IS NULL THEN
                    gpac_table_data(i).closure_reason := 'CR003';
                ELSIF gpac_table_data(i).hldr_date_of_death IS NOT NULL THEN
                    gpac_table_data(i).closure_reason := 'CR004';
                END IF;

            ELSE
                IF gpac_table_data(i).hldr_date_of_death IS NULL THEN
                    gpac_table_data(i).closure_reason := 'CR001';
                ELSIF gpac_table_data(i).hldr_date_of_death IS NOT NULL THEN
                    gpac_table_data(i).closure_reason := 'CR002';
                END IF;
            END IF;

            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_ppf_transaction_details
            WHERE
                tran_particulars = 'To SB'
                AND ppf_acct_num = gpac_table_data(i).ppf_acct_num;

            IF v_count_l > 0 THEN
                gpac_table_data(i).closure_thru := 'PM001';
            END IF;
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_ppf_transaction_details
            WHERE
                tran_particulars = 'To PO'
                AND ppf_acct_num = gpac_table_data(i).ppf_acct_num;

            IF v_count_l > 0 THEN
                gpac_table_data(i).closure_thru := 'PM002';
            END IF;
            BEGIN
                SELECT
                    gbm_tran_id
                INTO v_gbm_tran_id
                FROM
                    mig_gbm_transaction_table
                WHERE
                    gbm_tran_ref_id IN (
                        SELECT
                            gbm_tran_ref_id
                        FROM
                            mig_gbm_ppf_transaction_details
                        WHERE
                            tran_type = 'C'
                            AND ppf_acct_num = gpac_table_data(i).ppf_acct_num
                            AND ROWNUM = 1
                    )
                    AND sch_code = '0311'
                    AND ROWNUM = 1;

            EXCEPTION
                WHEN OTHERS THEN
                    v_gbm_tran_id := 'MIG';
            END;

            gpac_table_data(i).gbm_tran_id := v_gbm_tran_id;
            BEGIN
                SELECT
                    gbm_tran_ref_id
                INTO v_gbm_tran_ref_id
                FROM
                    mig_gbm_ppf_transaction_details
                WHERE
                    tran_type = 'C'
                    AND ppf_acct_num = gpac_table_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            EXCEPTION
                WHEN OTHERS THEN
                    v_gbm_tran_ref_id := 'MIG';
            END;

            gpac_table_data(i).gbm_tran_ref_id := v_gbm_tran_ref_id;
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = gpac_table_data(i).ppf_acct_num
                AND is_minor = 'Y';

            IF v_count_l > 0 THEN
                gpac_table_data(i).hldr_type := 'M';
                BEGIN
                    SELECT
                        substr(applicant_first_name
                               || ' '
                               || applicant_middle_name
                               || ' '
                               || applicant_last_name, 1, 100)
                    INTO gpac_table_data(i).guard_name
                    FROM
                        mig_gbm_ppf_acct_holder
                    WHERE
                        ppf_acct_num = gpac_table_data(i).ppf_acct_num;

                EXCEPTION
                    WHEN OTHERS THEN
                        gpac_table_data(i).guard_name := NULL;
                END;

            ELSE
                gpac_table_data(i).hldr_type := 'I';
            END IF;

            gpac_table_data(i).id := seq_gbm_ppf_acct_closure.nextval;
            BEGIN
                SELECT
                    nvl(SUM(tran_amount), 0)
                INTO v_tran_amount
                FROM
                    mig_gbm_ppf_transaction_details
                WHERE
                    ppf_acct_num = gpac_table_data(i).ppf_acct_num
                    AND tran_type = 'I'
                    AND tran_date IN (
                        SELECT
                            tran_date
                        FROM
                            mig_gbm_ppf_transaction_details
                        WHERE
                            ppf_acct_num = gpac_table_data(i).ppf_acct_num
                            AND tran_type = 'C'
                    );

            EXCEPTION
                WHEN OTHERS THEN
                    v_tran_amount := 0;
            END;

            gpac_table_data(i).int_calc_amount := v_tran_amount;
            BEGIN
                SELECT
                    tran_amount,
                    tran_mode,
                    value_date,
                    last_mod_by,
                    to_date(last_mod_date, 'dd/mm/rrrr')
                INTO
                    v_tran_amount,
                    v_tran_mode,
                    v_value_date,
                    v_last_mod_by,
                    v_last_mod_date
                FROM
                    mig_gbm_ppf_transaction_details
                WHERE
                    ppf_acct_num = gpac_table_data(i).ppf_acct_num
                    AND tran_type = 'C'
                    AND ROWNUM = 1;

            EXCEPTION
                WHEN OTHERS THEN
                    v_tran_amount := 0;
                    v_tran_mode := 'T';
                    v_value_date := to_date(sysdate, 'dd/mm/rrrr');
                    v_last_mod_by := 'GBS_MIG';
                    v_last_mod_date := to_date(sysdate, 'dd/mm/rrrr');
            END;

            gpac_table_data(i).total_amount_paid := v_tran_amount;
            gpac_table_data(i).gross_amount := v_tran_amount;
            gpac_table_data(i).tran_mode := v_tran_mode;
            gpac_table_data(i).value_date := v_value_date;

--------------------------------------------------------------------------------------------
            BEGIN
                SELECT
                    ppf_cust_id,
                    ppf_guard_id
                INTO
                    v_ppf_cust_id,
                    v_ppf_guard_id
                FROM
                    gbm_ppf_acct_maintenance
                WHERE
                    ppf_acct_num = gpac_table_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            END;

            gpac_table_data(i).ppf_cust_id := v_ppf_cust_id;
            gpac_table_data(i).ppf_guard_id := v_ppf_guard_id;
            v_gbm_tran_id := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_tran_mode := NULL;
            v_tran_amount := NULL;
            v_tran_mode := NULL;
            v_value_date := NULL;
            v_last_mod_by := NULL;
            v_last_mod_date := NULL;
        END LOOP;

        BEGIN
            FORALL i IN 1..gpac_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_acct_closure (
                    acct_branch_id,
                    acct_hldr_name,
                    closure_branch_id,
                    closure_date,
                    closure_reason,
                    closure_remarks,
                    closure_request_by,
                    closure_settled_to,
                    closure_thru,
                    closure_type,
                    created_by,
                    created_date,
                    death_cert_receive,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    gross_amount,
                    guard_date_of_death,
                    guard_name,
                    hldr_date_of_birth,
                    hldr_date_of_death,
                    hldr_type,
                    id,
                    int_calc_amount,
                    int_calc_from_date,
                    int_calc_rate,
                    int_calc_to_date,
                    is_deleted,
                    maturity_date,
                    oper_acct_number,
                    ppf_acct_num,
                    ppf_amt,
                    ppf_cust_id,
                    ppf_deposit_period,
                    ppf_guard_id,
                    ppf_open_date,
                    preclose_docs_recd,
                    preclose_docs_recd_date,
                    preclose_doc_date,
                    reason_preclose,
                    recint_calc_amount,
                    recint_calc_from_date,
                    recint_calc_to_date,
                    total_amount_paid,
                    tran_mode,
                    tran_type,
                    value_date,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    gpac_table_data(i).acct_branch_id,
                    gpac_table_data(i).acct_hldr_name,
                    gpac_table_data(i).closure_branch_id,
                    gpac_table_data(i).closure_date,
                    gpac_table_data(i).closure_reason,
                    gpac_table_data(i).closure_remarks,
                    gpac_table_data(i).closure_request_by,
                    gpac_table_data(i).closure_settled_to,
                    gpac_table_data(i).closure_thru,
                    gpac_table_data(i).closure_type,
                    gpac_table_data(i).created_by,
                    gpac_table_data(i).created_date,
                    gpac_table_data(i).death_cert_receive,
                    gpac_table_data(i).gbm_tran_id,
                    gpac_table_data(i).gbm_tran_ref_id,
                    gpac_table_data(i).gross_amount,
                    gpac_table_data(i).guard_date_of_death,
                    gpac_table_data(i).guard_name,
                    gpac_table_data(i).hldr_date_of_birth,
                    gpac_table_data(i).hldr_date_of_death,
                    gpac_table_data(i).hldr_type,
                    gpac_table_data(i).id,
                    gpac_table_data(i).int_calc_amount,
                    gpac_table_data(i).int_calc_from_date,
                    gpac_table_data(i).int_calc_rate,
                    gpac_table_data(i).int_calc_to_date,
                    gpac_table_data(i).is_deleted,
                    gpac_table_data(i).maturity_date,
                    gpac_table_data(i).oper_acct_number,
                    gpac_table_data(i).ppf_acct_num,
                    gpac_table_data(i).ppf_amt,
                    gpac_table_data(i).ppf_cust_id,
                    gpac_table_data(i).ppf_deposit_period,
                    gpac_table_data(i).ppf_guard_id,
                    gpac_table_data(i).ppf_open_date,
                    gpac_table_data(i).preclose_docs_recd,
                    gpac_table_data(i).preclose_docs_recd_date,
                    gpac_table_data(i).preclose_doc_date,
                    gpac_table_data(i).reason_preclose,
                    gpac_table_data(i).recint_calc_amount,
                    gpac_table_data(i).recint_calc_from_date,
                    gpac_table_data(i).recint_calc_to_date,
                    gpac_table_data(i).total_amount_paid,
                    gpac_table_data(i).tran_mode,
                    gpac_table_data(i).tran_type,
                    gpac_table_data(i).value_date,
                    gpac_table_data(i).verified_by,
                    gpac_table_data(i).verified_date,
                    gpac_table_data(i).verified_status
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
                    log_mig_ppf_error(gpac_table_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_acct_closure');
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        gpac_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpac_cur;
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
END msp_gbm_ppf_acct_closure;