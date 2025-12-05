CREATE OR REPLACE PROCEDURE msp_gbm_ppf_acct_num_updation (
    msg_out OUT VARCHAR2
) AS

    TYPE gpanu_ref_cur IS REF CURSOR;
    gpanu_cur            gpanu_ref_cur;
    l_batch_size         CONSTANT PLS_INTEGER := 500;
    TYPE gpanu_table_rec IS RECORD (
        auditable                 gbm_ppf_acct_num_updation.auditable%TYPE,
        created_by                gbm_ppf_acct_num_updation.created_by%TYPE,
        created_date              gbm_ppf_acct_num_updation.created_date%TYPE,
        deposit_branch_id         gbm_ppf_acct_num_updation.deposit_branch_id%TYPE,
        from_ppf_acct_num         gbm_ppf_acct_num_updation.from_ppf_acct_num%TYPE,
        from_ppf_cust_id          gbm_ppf_acct_num_updation.from_ppf_cust_id%TYPE,
        from_ppf_guard_id         gbm_ppf_acct_num_updation.from_ppf_guard_id%TYPE,
        gbm_tran_id               gbm_ppf_acct_num_updation.gbm_tran_id%TYPE,
        id                        gbm_ppf_acct_num_updation.id%TYPE,
        inter_deposit_branch_id   gbm_ppf_acct_num_updation.inter_deposit_branch_id%TYPE,
        is_deleted                gbm_ppf_acct_num_updation.is_deleted%TYPE,
        last_mod_by               gbm_ppf_acct_num_updation.last_mod_by%TYPE,
        last_mod_date             gbm_ppf_acct_num_updation.last_mod_date%TYPE,
        ppf_reversal_id           gbm_ppf_acct_num_updation.ppf_reversal_id%TYPE,
        reversal_date             gbm_ppf_acct_num_updation.reversal_date%TYPE,
        reversal_remarks          gbm_ppf_acct_num_updation.reversal_remarks%TYPE,
        to_ppf_acct_num           gbm_ppf_acct_num_updation.to_ppf_acct_num%TYPE,
        to_ppf_cust_id            gbm_ppf_acct_num_updation.to_ppf_cust_id%TYPE,
        to_ppf_guard_id           gbm_ppf_acct_num_updation.to_ppf_guard_id%TYPE,
        tran_amount               gbm_ppf_acct_num_updation.tran_amount%TYPE,
        tran_date                 gbm_ppf_acct_num_updation.tran_date%TYPE,
        verified_by               gbm_ppf_acct_num_updation.verified_by%TYPE,
        verified_date             gbm_ppf_acct_num_updation.verified_date%TYPE,
        verified_status           gbm_ppf_acct_num_updation.verified_status%TYPE
    );
    TYPE gpanu_table_tab IS
        TABLE OF gpanu_table_rec INDEX BY PLS_INTEGER;
    gpanu_table_data     gpanu_table_tab;
    v_batch_no           NUMBER := 0;
    v_records_count      NUMBER;
    v_idx                NUMBER;
    v_code               NUMBER;
    v_msg                VARCHAR2(2000);
    v_gbm_tran_id        gbm_ppf_transfer_details.gbm_tran_id%TYPE;
    v_maturiy_date       mig_gbm_ppf_acct_holder.maturity_date%TYPE;
    v_new_maturiy_date   mig_gbm_ppf_acct_extn.new_maturity_date%TYPE;
    v_count_l            NUMBER;
    v_opr_acct_num       gbm_ppf_transfer_details.opr_acct_num%TYPE;
    v_ppf_cust_id        gbm_ppf_transfer_details.ppf_cust_id%TYPE;
    v_ppf_guard_id       gbm_ppf_transfer_details.ppf_guard_id%TYPE;
    v_ppf_open_date      gbm_ppf_transfer_details.ppf_open_date%TYPE;
    v_to_bank            gbm_ppf_transfer_details.to_bank%TYPE;
    v_to_bank_branch     gbm_ppf_transfer_details.to_bank_branch%TYPE;
    v_tran_type          mig_gbm_ppf_transfer_details.transfer_type%TYPE;
    v_tran_mode          mig_gbm_transaction_table.tran_mode%TYPE;
BEGIN
    OPEN gpanu_cur FOR SELECT
                           '1' auditable,
                           substr(created_by, 1, 15),
                           to_date(created_date, 'DD/MM/RRRR'),
                           sol_id           deposit_branch_id,
                           from_acct_num    from_ppf_acct_num,
                           NULL from_ppf_cust_id,
                           NULL from_ppf_guard_id,
                           to_gbm_tran_id   gbm_tran_id,
                           NULL id,
                           sol_id           inter_deposit_branch_id,
                           is_deleted,
                           substr(last_mod_by, 1, 15),
                           to_date(last_mod_date, 'DD/MM/RRRR'),
                           NULL ppf_reversal_id,
                           to_date(reversal_date, 'DD/MM/RRRR'),
                           remarks          reversal_remarks,
                           to_acct_num      to_ppf_acct_num,
                           NULL to_ppf_cust_id,
                           NULL to_ppf_guard_id,
                           to_amount        tran_amount,
                           to_date(to_tran_date, 'DD/MM/RRRR'),
                           substr(last_mod_by, 1, 15),
                           to_date(last_mod_date, 'DD/MM/RRRR') last_mod_date,
                           verified_status
                       FROM
                           mig_gbm_reversal_tran_details;

   --mig_gbm_reversal_tran_details

    LOOP
        FETCH gpanu_cur BULK COLLECT INTO gpanu_table_data LIMIT l_batch_size;
        EXIT WHEN gpanu_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gpanu_table_data.count;
        FOR i IN 1..gpanu_table_data.count LOOP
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
                    ppf_acct_num = gpanu_table_data(i).from_ppf_acct_num
                    AND ROWNUM = 1;

            EXCEPTION
                WHEN no_data_found THEN
                    v_ppf_cust_id := NULL;
                    v_ppf_guard_id := NULL;
            END;

            gpanu_table_data(i).from_ppf_cust_id := v_ppf_cust_id;
            gpanu_table_data(i).from_ppf_guard_id := v_ppf_guard_id;
            gpanu_table_data(i).id := seq_gbm_ppf_acct_num_updation.nextval;
            gpanu_table_data(i).ppf_reversal_id := 'PPFREV'
                                                   || ''
                                                   || lpad(res_id_seq.nextval, 5, 0);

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
                    ppf_acct_num = gpanu_table_data(i).to_ppf_acct_num
                    AND ROWNUM = 1;

            EXCEPTION
                WHEN no_data_found THEN
                    v_ppf_cust_id := NULL;
                    v_ppf_guard_id := NULL;
            END;

            gpanu_table_data(i).to_ppf_cust_id := v_ppf_cust_id;
            gpanu_table_data(i).to_ppf_guard_id := v_ppf_guard_id;
            v_gbm_tran_id := NULL;
            v_maturiy_date := NULL;
            v_new_maturiy_date := NULL;
            v_opr_acct_num := NULL;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_ppf_open_date := NULL;
            v_to_bank := NULL;
            v_to_bank_branch := NULL;
            v_tran_type := NULL;
            v_tran_mode := NULL;
        END LOOP;

        BEGIN
            FORALL i IN 1..gpanu_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_acct_num_updation (
                    auditable,
                    created_by,
                    created_date,
                    deposit_branch_id,
                    from_ppf_acct_num,
                    from_ppf_cust_id,
                    from_ppf_guard_id,
                    gbm_tran_id,
                    id,
                    inter_deposit_branch_id,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    ppf_reversal_id,
                    reversal_date,
                    reversal_remarks,
                    to_ppf_acct_num,
                    to_ppf_cust_id,
                    to_ppf_guard_id,
                    tran_amount,
                    tran_date,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    gpanu_table_data(i).auditable,
                    gpanu_table_data(i).created_by,
                    gpanu_table_data(i).created_date,
                    gpanu_table_data(i).deposit_branch_id,
                    gpanu_table_data(i).from_ppf_acct_num,
                    gpanu_table_data(i).from_ppf_cust_id,
                    gpanu_table_data(i).from_ppf_guard_id,
                    gpanu_table_data(i).gbm_tran_id,
                    gpanu_table_data(i).id,
                    gpanu_table_data(i).inter_deposit_branch_id,
                    gpanu_table_data(i).is_deleted,
                    gpanu_table_data(i).last_mod_by,
                    gpanu_table_data(i).last_mod_date,
                    gpanu_table_data(i).ppf_reversal_id,
                    gpanu_table_data(i).reversal_date,
                    gpanu_table_data(i).reversal_remarks,
                    gpanu_table_data(i).to_ppf_acct_num,
                    gpanu_table_data(i).to_ppf_cust_id,
                    gpanu_table_data(i).to_ppf_guard_id,
                    gpanu_table_data(i).tran_amount,
                    gpanu_table_data(i).tran_date,
                    gpanu_table_data(i).verified_by,
                    gpanu_table_data(i).verified_date,
                    gpanu_table_data(i).verified_status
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
                    log_mig_ppf_error(gpanu_table_data(v_idx).from_ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_transfer_details'
                    );
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        gpanu_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpanu_cur;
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
END msp_gbm_ppf_acct_num_updation;