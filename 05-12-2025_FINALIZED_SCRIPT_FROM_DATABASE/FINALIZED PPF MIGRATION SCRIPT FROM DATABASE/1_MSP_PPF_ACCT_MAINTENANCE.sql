create or replace PROCEDURE         msp_gbm_ppf_acct_maintenance (
    msg_out OUT VARCHAR2
) AS

    TYPE gpah_ref_cur IS REF CURSOR;
    gpah_cur              gpah_ref_cur;
    l_batch_size          CONSTANT PLS_INTEGER := 100;
    TYPE ppf_acct_main_rec IS RECORD (
        closure_date              gbm_ppf_acct_maintenance.closure_date%TYPE,
        closure_remarks           gbm_ppf_acct_maintenance.closure_remarks%TYPE,
        closure_tran_ref_id       gbm_ppf_acct_maintenance.closure_tran_ref_id%TYPE,
        created_by                gbm_ppf_acct_maintenance.created_by%TYPE,
        created_date              gbm_ppf_acct_maintenance.created_date%TYPE,
        created_sol_id            gbm_ppf_acct_maintenance.created_sol_id%TYPE,
        freezed_date              gbm_ppf_acct_maintenance.freezed_date%TYPE,
        gbm_reference_id          gbm_ppf_acct_maintenance.gbm_reference_id%TYPE,
        guard_death_date          gbm_ppf_acct_maintenance.guard_death_date%TYPE,
        hldr_date_of_death        gbm_ppf_acct_maintenance.hldr_date_of_death%TYPE,
        hldr_num                  gbm_ppf_acct_maintenance.hldr_num%TYPE,
        hldr_type                 gbm_ppf_acct_maintenance.hldr_type%TYPE,
        id                        gbm_ppf_acct_maintenance.id%TYPE,
        inet_acct_yesno           gbm_ppf_acct_maintenance.inet_acct_yesno%TYPE,
        is_acct_extended          gbm_ppf_acct_maintenance.is_acct_extended%TYPE,
        is_closed                 gbm_ppf_acct_maintenance.is_closed%TYPE,
        is_deleted                gbm_ppf_acct_maintenance.is_deleted%TYPE,
        is_freeze_status          gbm_ppf_acct_maintenance.is_freeze_status%TYPE,
        is_loan_availed           gbm_ppf_acct_maintenance.is_loan_availed%TYPE,
        last_int_paid_date        gbm_ppf_acct_maintenance.last_int_paid_date%TYPE,
        last_mod_by               gbm_ppf_acct_maintenance.last_mod_by%TYPE,
        last_mod_date             gbm_ppf_acct_maintenance.last_mod_date%TYPE,
        maturity_date             gbm_ppf_acct_maintenance.maturity_date%TYPE,
        ppf_acct_num              gbm_ppf_acct_maintenance.ppf_acct_num%TYPE,
        ppf_acct_status           gbm_ppf_acct_maintenance.ppf_acct_status%TYPE,
        ppf_amt                   gbm_ppf_acct_maintenance.ppf_amt%TYPE,
        ppf_branch_id             gbm_ppf_acct_maintenance.ppf_branch_id%TYPE,
        ppf_cust_id               gbm_ppf_acct_maintenance.ppf_cust_id%TYPE,
        ppf_guard_id              gbm_ppf_acct_maintenance.ppf_guard_id%TYPE,
        ppf_int_rate              gbm_ppf_acct_maintenance.ppf_int_rate%TYPE,
        ppf_maturity_period       gbm_ppf_acct_maintenance.ppf_maturity_period%TYPE,
        ppf_open_date             gbm_ppf_acct_maintenance.ppf_open_date%TYPE,
        ppf_operated_by           gbm_ppf_acct_maintenance.ppf_operated_by%TYPE,
        preclose_docs_recd        gbm_ppf_acct_maintenance.preclose_docs_recd%TYPE,
        preclose_docs_recd_date   gbm_ppf_acct_maintenance.preclose_docs_recd_date%TYPE,
        preclose_doc_date         gbm_ppf_acct_maintenance.preclose_doc_date%TYPE,
        reason_preclose           gbm_ppf_acct_maintenance.reason_preclose%TYPE,
        remarks                   gbm_ppf_acct_maintenance.remarks%TYPE,
        scheme_code               gbm_ppf_acct_maintenance.scheme_code%TYPE,
        value_date                gbm_ppf_acct_maintenance.value_date%TYPE,
        verified_by               gbm_ppf_acct_maintenance.verified_by%TYPE,
        verified_date             gbm_ppf_acct_maintenance.verified_date%TYPE,
        verified_status           gbm_ppf_acct_maintenance.verified_status%TYPE,
        xfer_in_oth_bank_acct     gbm_ppf_acct_maintenance.xfer_in_oth_bank_acct%TYPE,
        agent_id                  gbm_ppf_acct_maintenance.agent_id%TYPE
    );
    TYPE ppf_acct_main_tab IS
        TABLE OF ppf_acct_main_rec INDEX BY PLS_INTEGER;
    ppf_acct_main_data    ppf_acct_main_tab;
    v_batch_no            NUMBER := 0;
    v_records_count       NUMBER;
    v_idx                 NUMBER;
    v_code                NUMBER;
    v_msg                 VARCHAR2(2000);
    count_l               NUMBER;
    v_gbm_tran_ref_id     mig_gbm_ppf_transaction_details.gbm_tran_ref_id%TYPE;
    v_is_minor            mig_gbm_ppf_acct_holder.is_minor%TYPE;
    v_acct_status         mig_gbm_ppf_acct_holder.acct_status%TYPE;
    v_is_nri              mig_gbm_ppf_acct_holder.is_nri%TYPE;
    v_pan_applied_date    mig_gbm_ppf_acct_holder.pan_applied_date%TYPE;
    v_cert_received       mig_gbm_ppf_acct_preclosure.cert_received%TYPE;
    v_preclosure_date     mig_gbm_ppf_acct_preclosure.preclosure_date%TYPE;
    v_reason_preclosure   mig_gbm_ppf_acct_preclosure.reason_preclosure%TYPE;
BEGIN
    OPEN gpah_cur FOR SELECT
                          acct_close_date   closure_date,
                          close_remarks     closure_remarks,
                          NULL closure_tran_ref_id,
                          nvl(substr(created_by, 1, 15), 'GBM_MIG'),
                          to_date(created_date, 'DD/MM/RRRR'),
                          sol_id            created_sol_id,
                          to_date(acct_freezed_date, 'DD/MM/RRRR') freezed_date,
                          'GBM_MIG' gbm_reference_id,
                          NULL guard_death_date,
                          to_date(dod, 'DD/MM/RRRR') hldr_date_of_death,
                          1 hldr_num,
                          NULL hldr_type,
                          NULL id,
                          NULL inet_acct_yesno,
                          nvl(is_acct_ext, 'N') is_acct_extended,
                          NULL is_closed,
                          is_deleted,
                          NULL is_freeze_status,
                          loan_availed      is_loan_availed,
                          to_date(last_int_posted_date, 'DD/MM/RRRR') last_int_paid_date,
                          substr(last_mod_by, 1, 15),
                          to_date(last_mod_date, 'DD/MM/RRRR'),
                          to_date(maturity_date, 'DD/MM/RRRR'),
                          ppf_acct_num,
                          NULL ppf_acct_status,
                          nvl(ppf_amt, 0),
                          sol_id            ppf_branch_id,
                          NULL ppf_cust_id,
                          NULL ppf_guard_id,
                          NULL ppf_int_rate,
                          '15' ppf_maturity_period,
                          to_date(acct_open_date, 'dd/mm/rrrr'),
                          NULL ppf_operated_by,
                          NULL preclose_docs_recd,
                          NULL preclose_docs_recd_date,
                          NULL preclose_doc_date,
                          NULL reason_preclose,
                          remarks           remarks,
                          '0900' scheme_code,
                          NULL value_date,
                          substr(last_mod_by, 1, 15) verified_by,
                          to_date(last_mod_date, 'dd/mm/rrrr') verified_date,
                          verified_status,
                          nvl(is_transfer, 'N') xfer_in_oth_bank_acct,
                          agent_id
                      FROM
                          mig_gbm_ppf_acct_holder a
--         WHERE ppf_acct_num = '42450PPF000000000089'
                      ORDER BY
                          a.ppf_acct_num;

    LOOP
        FETCH gpah_cur BULK COLLECT INTO ppf_acct_main_data LIMIT l_batch_size;
        EXIT WHEN ppf_acct_main_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := ppf_acct_main_data.count;

      --gbm_ppf_customer_master--
        FOR i IN 1..ppf_acct_main_data.count LOOP BEGIN
            count_l := NULL;
            v_gbm_tran_ref_id := NULL;
            v_is_minor := NULL;
            v_acct_status := NULL;
            v_is_nri := NULL;
            v_pan_applied_date := NULL;
            v_cert_received := NULL;
            v_preclosure_date := NULL;
            v_reason_preclosure := NULL;
            SELECT
                is_minor,
                acct_status
            INTO
                v_is_minor,
                v_acct_status
            FROM
                mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = ppf_acct_main_data(i).ppf_acct_num
                AND ROWNUM = 1;

            IF v_is_minor = 'Y' THEN
                ppf_acct_main_data(i).hldr_type := 'M';
                ppf_acct_main_data(i).ppf_guard_id := 'GID'
                                                      || lpad(seq_ppf_guardian_master.nextval, 12, 0);

            ELSE
                ppf_acct_main_data(i).hldr_type := 'I';
            END IF;

            IF v_acct_status = 'X' THEN
                SELECT
                    coalesce((
                        SELECT
                            gbm_tran_ref_id
                        FROM
                            mig_gbm_ppf_transaction_details
                        WHERE
                            tran_type = 'C'
                            AND ppf_acct_num = ppf_acct_main_data(i).ppf_acct_num
                            AND ROWNUM = 1
                    ), 'GBM_MIG') AS gbm_ref
                INTO v_gbm_tran_ref_id
                FROM
                    dual;

                ppf_acct_main_data(i).closure_tran_ref_id := v_gbm_tran_ref_id;
                ppf_acct_main_data(i).is_closed := 'Y';
                ppf_acct_main_data(i).ppf_acct_status := 'C';
                SELECT
                    COUNT(*)
                INTO count_l
                FROM
                    mig_gbm_ppf_acct_preclosure
                WHERE
                    ppf_acct_num = ppf_acct_main_data(i).ppf_acct_num;

                IF count_l > 0 THEN
                    SELECT
                        nvl(cert_received, 'N'),
                        to_date(preclosure_date, 'DD/MM/RRRR'),
                        substr(reason_preclosure, 1, 2)
                    INTO
                        v_cert_received,
                        v_preclosure_date,
                        v_reason_preclosure
                    FROM
                        mig_gbm_ppf_acct_preclosure
                    WHERE
                        ppf_acct_num = ppf_acct_main_data(i).ppf_acct_num
                        AND ROWNUM = 1;

                    ppf_acct_main_data(i).preclose_docs_recd := v_cert_received;
                    ppf_acct_main_data(i).preclose_docs_recd_date := v_preclosure_date;
                    ppf_acct_main_data(i).preclose_doc_date := v_preclosure_date;
                    ppf_acct_main_data(i).reason_preclose := v_reason_preclosure;
                END IF;

            ELSE
                ppf_acct_main_data(i).is_closed := 'N';
            END IF;

            ppf_acct_main_data(i).id := seq_ppf_acct_maintenance.nextval;
            count_l := NULL;
            SELECT
                COUNT(*)
            INTO count_l
            FROM
                mig_gbm_ppf_inet_acct_open
            WHERE
                ppf_acct_num = ppf_acct_main_data(i).ppf_acct_num
                AND ROWNUM = 1;

            IF count_l > 0 THEN
                ppf_acct_main_data(i).inet_acct_yesno := 'Y';
            ELSE
                ppf_acct_main_data(i).inet_acct_yesno := 'N';
            END IF;

            IF v_acct_status = 'F' THEN
                ppf_acct_main_data(i).is_freeze_status := 'Y';
                ppf_acct_main_data(i).ppf_acct_status := 'F';
            ELSE
                ppf_acct_main_data(i).is_freeze_status := 'N';
            END IF;

            IF v_acct_status = 'A' THEN
                ppf_acct_main_data(i).ppf_acct_status := 'A';
            END IF;
            IF v_acct_status = 'T' THEN
                ppf_acct_main_data(i).ppf_acct_status := 'T';
            END IF;
            IF v_acct_status = 'I' THEN
                ppf_acct_main_data(i).ppf_acct_status := 'I';
            END IF;
            ppf_acct_main_data(i).ppf_cust_id := nvl('PPF'
                                                     || lpad(ppf_acct_main_data(i).created_sol_id, 5, 0)
                                                     || to_char(sysdate, 'YY')
                                                     || lpad(seq_ppf_customer_master.nextval, 8, 0), 'NA');

            SELECT
                interest_percent
            INTO ppf_acct_main_data(i).ppf_int_rate
            FROM
                mig_gbm_ppf_scheme_details
            WHERE
                to_date(ppf_acct_main_data(i).ppf_open_date, 'dd/mm/rrrr') BETWEEN eff_from_date AND eff_to_date
                AND verified_status = 'Y'
                AND is_deleted = 'N'
                AND ROWNUM = 1;

            ppf_acct_main_data(i).ppf_operated_by :=
                CASE
                    WHEN ppf_acct_main_data(i).hldr_type = 'M' THEN
                        'G'
                    ELSE 'S'
                END;

            ppf_acct_main_data(i).value_date := ppf_acct_main_data(i).ppf_open_date;
            count_l := NULL;
            SELECT
                COUNT(*)
            INTO count_l
            FROM
                miggbm2.mig_gbm_ppf_acct_extn
            WHERE
                ppf_acct_num = ppf_acct_main_data(i).ppf_acct_num;

            IF count_l >= 1 AND ppf_acct_main_data(i).maturity_date IS NULL THEN
                ppf_acct_main_data(i).maturity_date := add_months(to_date(ppf_acct_main_data(i).ppf_open_date, 'dd/mm/rrrr'), 15 *
                12);

                ppf_acct_main_data(i).maturity_date := add_months(ppf_acct_main_data(i).maturity_date,(5 * count_l) * 12);

            ELSIF count_l = 0 AND ppf_acct_main_data(i).maturity_date IS NULL THEN
                ppf_acct_main_data(i).maturity_date := add_months(to_date(ppf_acct_main_data(i).ppf_open_date, 'dd/mm/rrrr'), 15 *
                12);
            END IF;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || nvl(ppf_acct_main_data(i).ppf_acct_num, '<NULL>')
                         || ' - '
                         || sqlerrm
                         || ' error at line : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(ppf_acct_main_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'msp_gpcm_lookup');

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..ppf_acct_main_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_acct_maintenance (
                    closure_date,
                    closure_remarks,
                    closure_tran_ref_id,
                    created_by,
                    created_date,
                    created_sol_id,
                    freezed_date,
                    gbm_reference_id,
                    guard_death_date,
                    hldr_date_of_death,
                    hldr_num,
                    hldr_type,
                    id,
                    inet_acct_yesno,
                    is_acct_extended,
                    is_closed,
                    is_deleted,
                    is_freeze_status,
                    is_loan_availed,
                    last_int_paid_date,
                    last_mod_by,
                    last_mod_date,
                    maturity_date,
                    ppf_acct_num,
                    ppf_acct_status,
                    ppf_amt,
                    ppf_branch_id,
                    ppf_cust_id,
                    ppf_guard_id,
                    ppf_int_rate,
                    ppf_maturity_period,
                    ppf_open_date,
                    ppf_operated_by,
                    preclose_docs_recd,
                    preclose_docs_recd_date,
                    preclose_doc_date,
                    reason_preclose,
                    remarks,
                    scheme_code,
                    value_date,
                    verified_by,
                    verified_date,
                    verified_status,
                    xfer_in_oth_bank_acct,
                    agent_id
                ) VALUES (
                    ppf_acct_main_data(i).closure_date,
                    ppf_acct_main_data(i).closure_remarks,
                    ppf_acct_main_data(i).closure_tran_ref_id,
                    ppf_acct_main_data(i).created_by,
                    ppf_acct_main_data(i).created_date,
                    ppf_acct_main_data(i).created_sol_id,
                    ppf_acct_main_data(i).freezed_date,
                    ppf_acct_main_data(i).gbm_reference_id,
                    ppf_acct_main_data(i).guard_death_date,
                    ppf_acct_main_data(i).hldr_date_of_death,
                    ppf_acct_main_data(i).hldr_num,
                    ppf_acct_main_data(i).hldr_type,
                    ppf_acct_main_data(i).id,
                    ppf_acct_main_data(i).inet_acct_yesno,
                    ppf_acct_main_data(i).is_acct_extended,
                    ppf_acct_main_data(i).is_closed,
                    ppf_acct_main_data(i).is_deleted,
                    ppf_acct_main_data(i).is_freeze_status,
                    ppf_acct_main_data(i).is_loan_availed,
                    ppf_acct_main_data(i).last_int_paid_date,
                    ppf_acct_main_data(i).last_mod_by,
                    ppf_acct_main_data(i).last_mod_date,
                    ppf_acct_main_data(i).maturity_date,
                    ppf_acct_main_data(i).ppf_acct_num,
                    ppf_acct_main_data(i).ppf_acct_status,
                    ppf_acct_main_data(i).ppf_amt,
                    ppf_acct_main_data(i).ppf_branch_id,
                    ppf_acct_main_data(i).ppf_cust_id,
                    ppf_acct_main_data(i).ppf_guard_id,
                    ppf_acct_main_data(i).ppf_int_rate,
                    ppf_acct_main_data(i).ppf_maturity_period,
                    ppf_acct_main_data(i).ppf_open_date,
                    ppf_acct_main_data(i).ppf_operated_by,
                    ppf_acct_main_data(i).preclose_docs_recd,
                    ppf_acct_main_data(i).preclose_docs_recd_date,
                    ppf_acct_main_data(i).preclose_doc_date,
                    ppf_acct_main_data(i).reason_preclose,
                    ppf_acct_main_data(i).remarks,
                    ppf_acct_main_data(i).scheme_code,
                    ppf_acct_main_data(i).value_date,
                    ppf_acct_main_data(i).verified_by,
                    ppf_acct_main_data(i).verified_date,
                    ppf_acct_main_data(i).verified_status,
                    ppf_acct_main_data(i).xfer_in_oth_bank_acct,
                    ppf_acct_main_data(i).agent_id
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
                    log_mig_ppf_error(ppf_acct_main_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_acct_maintenance'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_acct_maintenance', v_records_count, 'COMPLETED');
        ppf_acct_main_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpah_cur;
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
END msp_gbm_ppf_acct_maintenance;
