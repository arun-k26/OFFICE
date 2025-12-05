CREATE OR REPLACE PROCEDURE msp_gbm_ppf_legalheir_master (
    msg_out OUT VARCHAR2
) AS

    TYPE gplm_ref_cur IS REF CURSOR;
    gplm_cur              gplm_ref_cur;
    l_batch_size          CONSTANT PLS_INTEGER := 500;
    TYPE gplm_table_rec IS RECORD (
        acct_branch_id           gbm_ppf_legalheir_master.acct_branch_id%TYPE,
        auditable                gbm_ppf_legalheir_master.auditable%TYPE,
        closure_branch_id        gbm_ppf_legalheir_master.closure_branch_id%TYPE,
        closure_date             gbm_ppf_legalheir_master.closure_date%TYPE,
        created_by               gbm_ppf_legalheir_master.created_by%TYPE,
        created_date             gbm_ppf_legalheir_master.created_date%TYPE,
        credit_closure_amount    gbm_ppf_legalheir_master.credit_closure_amount%TYPE,
        credit_closure_ref_id    gbm_ppf_legalheir_master.credit_closure_ref_id%TYPE,
        date_of_entry            gbm_ppf_legalheir_master.date_of_entry%TYPE,
        id                       gbm_ppf_legalheir_master.id%TYPE,
        is_active                gbm_ppf_legalheir_master.is_active%TYPE,
        is_deleted               gbm_ppf_legalheir_master.is_deleted%TYPE,
        last_mod_by              gbm_ppf_legalheir_master.last_mod_by%TYPE,
        last_mod_date            gbm_ppf_legalheir_master.last_mod_date%TYPE,
        legalheir_id             gbm_ppf_legalheir_master.legalheir_id%TYPE,
        legalheir_name           gbm_ppf_legalheir_master.legalheir_name%TYPE,
        oper_acct_num            gbm_ppf_legalheir_master.oper_acct_num%TYPE,
        payment_thru             gbm_ppf_legalheir_master.payment_thru%TYPE,
        ppf_acct_num             gbm_ppf_legalheir_master.ppf_acct_num%TYPE,
        ppf_cust_id              gbm_ppf_legalheir_master.ppf_cust_id%TYPE,
        ppf_guard_id             gbm_ppf_legalheir_master.ppf_guard_id%TYPE,
        relation_with_customer   gbm_ppf_legalheir_master.relation_with_customer%TYPE,
        remarks                  gbm_ppf_legalheir_master.remarks%TYPE,
        share_percentage         gbm_ppf_legalheir_master.share_percentage%TYPE,
        verified_by              gbm_ppf_legalheir_master.verified_by%TYPE,
        verified_date            gbm_ppf_legalheir_master.verified_date%TYPE,
        verified_status          gbm_ppf_legalheir_master.verified_status%TYPE
    );
    TYPE gplm_table_tab IS
        TABLE OF gplm_table_rec INDEX BY PLS_INTEGER;
    gplm_table_data       gplm_table_tab;
    v_batch_no            NUMBER := 0;
    v_records_count       NUMBER;
    v_idx                 NUMBER;
    v_code                NUMBER;
    v_msg                 VARCHAR2(2000);
    v_count_l             NUMBER;
    v_ppf_cust_id         gbm_ppf_transfer_details.ppf_cust_id%TYPE;
    v_ppf_guard_id        gbm_ppf_transfer_details.ppf_guard_id%TYPE;
    v_deposit_branch_id   gbm_ppf_acct_extn.deposit_branch_id%TYPE;
    v_sub_code            gbm_sub_code_master.sub_code%TYPE;
BEGIN
    OPEN gplm_cur FOR SELECT
                          sol_id                      acct_branch_id,
                          '1' auditable,
                          NULL closure_branch_id,
                          to_date(acct_close_date, 'dd/mm/rrrr') closure_date,
                          substr(created_by, 1, 15),
                          to_date(created_date, 'dd/mm/rrrr'),
                          NULL credit_closure_amount,
                          NULL credit_closure_ref_id,
                          to_date(acct_open_date, 'dd/mm/rrrr') date_of_entry,
                          NULL id,
                          'Y' is_active,
                          'N' is_deleted,
                          substr(last_mod_by, 1, 15),
                          to_date(last_mod_date, 'dd/mm/rrrr'),
                          NULL legalheir_id,
                          applicant_first_name
                          || ' '
                          || applicant_last_name
                          || ' '
                          || applicant_middle_name,
                          sb_account                  oper_acct_num,
                          NULL payment_thru,
                          ppf_acct_num,
                          NULL ppf_cust_id,
                          NULL ppf_guard_id,
                          relation_with_acct_holder   relation_with_customer,
                          remarks,
                          NULL share_percentage,
                          substr(last_mod_by, 1, 15),
                          to_date(last_mod_date, 'dd/mm/rrrr'),
                          verified_status
                      FROM
                          mig_gbm_ppf_acct_holder;

    LOOP
        FETCH gplm_cur BULK COLLECT INTO gplm_table_data LIMIT l_batch_size;
        EXIT WHEN gplm_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gplm_table_data.count;
        FOR i IN 1..gplm_table_data.count LOOP
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = gplm_table_data(i).ppf_acct_num;

            IF v_count_l > 0 THEN
                SELECT
                    ppf_cust_id,
                    ppf_guard_id
                INTO
                    v_ppf_cust_id,
                    v_ppf_guard_id
                FROM
                    gbm_ppf_acct_maintenance
                WHERE
                    ppf_acct_num = gplm_table_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            ELSE
                CONTINUE;
            END IF;

         --gplm_table_data (i).acct_branch_id := v_deposit_branch_id;

            gplm_table_data(i).closure_branch_id := v_deposit_branch_id;
            gplm_table_data(i).credit_closure_ref_id := seq_ppf_legal_heir.nextval;
            gplm_table_data(i).id := seq_id_leg_hier.nextval;
            gplm_table_data(i).legalheir_id := seq_ppf_legal_heir.nextval;
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_ppf_transaction_details
            WHERE
                tran_particulars = 'To SB'
                AND ppf_acct_num = gplm_table_data(i).ppf_acct_num;

            IF v_count_l > 0 THEN
                gplm_table_data(i).payment_thru := 'PM001';
            END IF;
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_ppf_transaction_details
            WHERE
                tran_particulars = 'To PO'
                AND ppf_acct_num = gplm_table_data(i).ppf_acct_num;

            IF v_count_l > 0 THEN
                gplm_table_data(i).payment_thru := 'PM002';
            END IF;
            gplm_table_data(i).ppf_cust_id := v_ppf_cust_id;
            gplm_table_data(i).ppf_guard_id := v_ppf_guard_id;
            IF gplm_table_data(i).relation_with_customer IS NOT NULL THEN
                BEGIN
                    SELECT
                        sub_code
                    INTO v_sub_code
                    FROM
                        gbm_ppf_sub_code_master
                    WHERE
                        code = '015'
                        AND upper(TRIM(sub_code_desc)) = upper(TRIM(gplm_table_data(i).relation_with_customer));

                EXCEPTION
                    WHEN no_data_found THEN
                        v_sub_code := NULL;
                END;
            END IF;

            gplm_table_data(i).relation_with_customer := v_sub_code;
            SELECT
                COUNT(*)
            INTO v_count_l
            FROM
                mig_gbm_nomination_details
            WHERE
                acct_num = gplm_table_data(i).ppf_acct_num
                AND percentage_share IS NOT NULL;

            IF v_count_l > 0 THEN
                BEGIN
                    SELECT
                        percentage_share
                    INTO gplm_table_data(i).share_percentage
                    FROM
                        mig_gbm_nomination_details
                    WHERE
                        acct_num = gplm_table_data(i).ppf_acct_num;

                EXCEPTION
                    WHEN OTHERS THEN
                        gplm_table_data(i).share_percentage := NULL;
                END;
            END IF;

            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_sub_code := NULL;
            v_deposit_branch_id := NULL;
        END LOOP;

        BEGIN
            FORALL i IN 1..gplm_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_legalheir_master (
                    acct_branch_id,
                    auditable,
                    closure_branch_id,
                    closure_date,
                    created_by,
                    created_date,
                    credit_closure_amount,
                    credit_closure_ref_id,
                    date_of_entry,
                    id,
                    is_active,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    legalheir_id,
                    legalheir_name,
                    oper_acct_num,
                    payment_thru,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    relation_with_customer,
                    remarks,
                    share_percentage,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    gplm_table_data(i).acct_branch_id,
                    gplm_table_data(i).auditable,
                    gplm_table_data(i).closure_branch_id,
                    gplm_table_data(i).closure_date,
                    gplm_table_data(i).created_by,
                    gplm_table_data(i).created_date,
                    gplm_table_data(i).credit_closure_amount,
                    gplm_table_data(i).credit_closure_ref_id,
                    gplm_table_data(i).date_of_entry,
                    gplm_table_data(i).id,
                    gplm_table_data(i).is_active,
                    gplm_table_data(i).is_deleted,
                    gplm_table_data(i).last_mod_by,
                    gplm_table_data(i).last_mod_date,
                    gplm_table_data(i).legalheir_id,
                    gplm_table_data(i).legalheir_name,
                    gplm_table_data(i).oper_acct_num,
                    gplm_table_data(i).payment_thru,
                    gplm_table_data(i).ppf_acct_num,
                    gplm_table_data(i).ppf_cust_id,
                    gplm_table_data(i).ppf_guard_id,
                    gplm_table_data(i).relation_with_customer,
                    gplm_table_data(i).remarks,
                    gplm_table_data(i).share_percentage,
                    gplm_table_data(i).verified_by,
                    gplm_table_data(i).verified_date,
                    gplm_table_data(i).verified_status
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
                    log_mig_ppf_error(gplm_table_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_legalheir_master');
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        gplm_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gplm_cur;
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
END msp_gbm_ppf_legalheir_master;