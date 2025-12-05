CREATE OR REPLACE PROCEDURE msp_gbm_ppf_nominee_master (
    msg_out OUT VARCHAR2
) AS

    TYPE gpnm_ref_cur IS REF CURSOR;
    gpnm_cur              gpnm_ref_cur;
    l_batch_size          CONSTANT PLS_INTEGER := 500;
    TYPE gpnm_table_rec IS RECORD (
        acct_branch_id                 gbm_ppf_nominee_master.acct_branch_id%TYPE,
        address1                       gbm_ppf_nominee_master.address1%TYPE,
        address2                       gbm_ppf_nominee_master.address2%TYPE,
        address3                       gbm_ppf_nominee_master.address3%TYPE,
        auditable                      gbm_ppf_nominee_master.auditable%TYPE,
        city                           gbm_ppf_nominee_master.city%TYPE,
        created_by                     gbm_ppf_nominee_master.created_by%TYPE,
        created_date                   gbm_ppf_nominee_master.created_date%TYPE,
        created_sol_id                 gbm_ppf_nominee_master.created_sol_id%TYPE,
        date_of_birth                  gbm_ppf_nominee_master.date_of_birth%TYPE,
        date_of_cancellation           gbm_ppf_nominee_master.date_of_cancellation%TYPE,
        date_of_nomination             gbm_ppf_nominee_master.date_of_nomination%TYPE,
        debit_ln_closure_amount        gbm_ppf_nominee_master.debit_ln_closure_amount%TYPE,
        debit_ln_closure_ref_id        gbm_ppf_nominee_master.debit_ln_closure_ref_id%TYPE,
        first_name                     gbm_ppf_nominee_master.first_name%TYPE,
        guard_address1                 gbm_ppf_nominee_master.guard_address1%TYPE,
        guard_address2                 gbm_ppf_nominee_master.guard_address2%TYPE,
        guard_city                     gbm_ppf_nominee_master.guard_city%TYPE,
        guard_date_of_birth            gbm_ppf_nominee_master.guard_date_of_birth%TYPE,
        guard_name                     gbm_ppf_nominee_master.guard_name%TYPE,
        guard_pincode                  gbm_ppf_nominee_master.guard_pincode%TYPE,
        guard_relation_with_customer   gbm_ppf_nominee_master.guard_relation_with_customer%TYPE,
        guard_state_code               gbm_ppf_nominee_master.guard_state_code%TYPE,
        id                             gbm_ppf_nominee_master.id%TYPE,
        is_active                      gbm_ppf_nominee_master.is_active%TYPE,
        is_cancelled                   gbm_ppf_nominee_master.is_cancelled%TYPE,
        is_deleted                     gbm_ppf_nominee_master.is_deleted%TYPE,
        is_nominee_minor               gbm_ppf_nominee_master.is_nominee_minor%TYPE,
        last_mod_by                    gbm_ppf_nominee_master.last_mod_by%TYPE,
        last_mod_date                  gbm_ppf_nominee_master.last_mod_date%TYPE,
        ln_closure_branch_id           gbm_ppf_nominee_master.ln_closure_branch_id%TYPE,
        ln_closure_date                gbm_ppf_nominee_master.ln_closure_date%TYPE,
        ln_closure_remarks             gbm_ppf_nominee_master.ln_closure_remarks%TYPE,
        mobile_number                  gbm_ppf_nominee_master.mobile_number%TYPE,
        nominee_email                  gbm_ppf_nominee_master.nominee_email%TYPE,
        nominee_id                     gbm_ppf_nominee_master.nominee_id%TYPE,
        oper_acct_num                  gbm_ppf_nominee_master.oper_acct_num%TYPE,
        payment_thru                   gbm_ppf_nominee_master.payment_thru%TYPE,
        pincode                        gbm_ppf_nominee_master.pincode%TYPE,
        ppf_acct_num                   gbm_ppf_nominee_master.ppf_acct_num%TYPE,
        ppf_cust_id                    gbm_ppf_nominee_master.ppf_cust_id%TYPE,
        ppf_guard_id                   gbm_ppf_nominee_master.ppf_guard_id%TYPE,
        relation_with_customer         gbm_ppf_nominee_master.relation_with_customer%TYPE,
        remarks                        gbm_ppf_nominee_master.remarks%TYPE,
        share_percentage               gbm_ppf_nominee_master.share_percentage%TYPE,
        state_code                     gbm_ppf_nominee_master.state_code%TYPE,
        verified_by                    gbm_ppf_nominee_master.verified_by%TYPE,
        verified_date                  gbm_ppf_nominee_master.verified_date%TYPE,
        verified_status                gbm_ppf_nominee_master.verified_status%TYPE
    );
    TYPE gpnm_table_tab IS
        TABLE OF gpnm_table_rec INDEX BY PLS_INTEGER;
    gpnm_table_data       gpnm_table_tab;
    v_batch_no            NUMBER := 0;
    v_records_count       NUMBER;
    v_idx                 NUMBER;
    v_code                NUMBER;
    v_msg                 VARCHAR2(2000);
    v_ppf_cust_id         gbm_ppf_transfer_details.ppf_cust_id%TYPE;
    v_ppf_guard_id        gbm_ppf_transfer_details.ppf_guard_id%TYPE;
    v_deposit_branch_id   gbm_ppf_acct_extn.deposit_branch_id%TYPE;
    v_sub_code            gbm_sub_code_master.sub_code%TYPE;
BEGIN
    OPEN gpnm_cur FOR SELECT
                          NULL acct_branch_id,
                          substr(address, 1, 250) address1,
                          NULL address2,
                          NULL address3,
                          '1' auditable,
                          'MIG_CITY' city,
                          substr(created_by, 1, 15),
                          to_date(created_date, 'dd/mm/rrrr'),
                          NULL created_sol_id,
                          to_date(dob, 'dd/mm/rrrr') date_of_birth,
                          to_date(cancellation_date, 'dd/mm/rrrr') date_of_cancellation,
                          to_date(nomination_date, 'dd/mm/rrrr') date_of_nomination,
                          NULL debit_ln_closure_amount,
                          NULL debit_ln_closure_ref_id,
                          first_name
                          || ' '
                          || middle_name
                          || ' '
                          || last_name first_name,
                          substr(guardian_address, 1, 250) guard_address1,
                          NULL guard_address2,
                          'MIG_CITY' guard_city,
                          NULL guard_date_of_birth,
                          guardian_first_name
                          || ' '
                          || guardian_last_name
                          || ' '
                          || guardian_middle_name guard_name,
                          NULL guard_pincode,
                          NULL guard_relation_with_customer,
                          NULL guard_state_code,
                          NULL id,
                          is_nomination_cancelled   is_active,
                          is_nomination_cancelled   is_cancelled,
                          is_deleted,
                          is_minor                  is_nominee_minor,
                          substr(last_mod_by, 1, 15),
                          to_date(last_mod_date, 'dd/mm/rrrr'),
                          NULL ln_closure_branch_id,
                          NULL ln_closure_date,
                          NULL ln_closure_remarks,
                          NULL mobile_number,
                          NULL nominee_email,
                          NULL nominee_id,
                          NULL oper_acct_num,
                          NULL payment_thru,
                          'MIGPIN' pincode,
                          acct_num                  ppf_acct_num,
                          NULL ppf_cust_id,
                          NULL ppf_guard_id,
                          relation_with_hldr        relation_with_customer,
                          NULL remarks,
                          nvl(percentage_share, 0) share_percentage,
                          NULL state_code,
                          substr(last_mod_by, 1, 15) verified_by,
                          to_date(last_mod_date, 'dd/mm/rrrr') verified_date,
                          verified_status
                      FROM
                          mig_gbm_nomination_details;

   --edit mig_gbm_sub_code_master where sub_code='0246'

   --mig_gbm_reversal_tran_details
   -- seq_ppf_legal_heir.NEXTVAL;
   --SEQ_GBM_PPF_NOMINEE_MASTER

    LOOP
        FETCH gpnm_cur BULK COLLECT INTO gpnm_table_data LIMIT l_batch_size;
        EXIT WHEN gpnm_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gpnm_table_data.count;
        FOR i IN 1..gpnm_table_data.count LOOP
            BEGIN
                SELECT
                    ppf_branch_id,
                    ppf_cust_id,
                    ppf_guard_id
                INTO
                    v_deposit_branch_id,
                    v_ppf_cust_id,
                    v_ppf_guard_id
                FROM
                    gbm_ppf_acct_maintenance
                WHERE
                    ppf_acct_num = gpnm_table_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            END;

            gpnm_table_data(i).acct_branch_id := v_deposit_branch_id;
            gpnm_table_data(i).created_sol_id := v_deposit_branch_id;
            gpnm_table_data(i).id := seq_gbm_ppf_nominee_master.nextval;
         --'NOM' || '' || LPAD (seq_gbm_ppf_nominee_master.NEXTVAL, 12, 0);
            gpnm_table_data(i).nominee_id := 'NOM'
                                             || ''
                                             || lpad(gpnm_table_data(i).id, 12, 0);

            IF ( gpnm_table_data(i).is_active <> 'Y' ) THEN
                gpnm_table_data(i).is_active := 'Y';
            ELSE
                gpnm_table_data(i).is_active := 'N';
            END IF;

         /*BEGIN
            SELECT ppf_cust_id
              INTO v_ppf_cust_id
              FROM gbm_ppf_acct_maintenance
             WHERE ppf_acct_num = gpnm_table_data (i).ppf_acct_num
               AND ROWNUM = 1;
         EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
               v_ppf_cust_id := NULL;
         END;*/

            gpnm_table_data(i).ppf_cust_id := v_ppf_cust_id;
         /*BEGIN
            SELECT ppf_guard_id
              INTO v_ppf_guard_id
              FROM gbm_ppf_acct_maintenance
             WHERE ppf_acct_num = gpnm_table_data (i).ppf_acct_num
               AND ROWNUM = 1;
         EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
               v_ppf_guard_id := NULL;
         END;*/
            gpnm_table_data(i).ppf_guard_id := v_ppf_guard_id;
            IF gpnm_table_data(i).relation_with_customer IS NOT NULL THEN
            /*BEGIN
               SELECT UPPER (TRIM (sub_code_desc))
                 INTO v_sub_code_desc
                 FROM mig_gbm_sub_code_master
                WHERE sub_code = gpnm_table_data (i).relation_with_customer;
            EXCEPTION
               WHEN NO_DATA_FOUND
               THEN
                  v_sub_code_desc := NULL;
            END;*/
                BEGIN
                    SELECT
                        sub_code
                    INTO v_sub_code
                    FROM
                        gbm_ppf_sub_code_master
                    WHERE
                        code = '015'
                        AND upper(TRIM(sub_code_desc)) = upper(TRIM(gpnm_table_data(i).relation_with_customer));

                EXCEPTION
                    WHEN no_data_found THEN
                        v_sub_code := NULL;
                END;
            END IF;

            gpnm_table_data(i).relation_with_customer := v_sub_code;
            v_ppf_cust_id := NULL;
            v_ppf_guard_id := NULL;
            v_sub_code := NULL;
            v_deposit_branch_id := NULL;
        END LOOP;

        BEGIN
            FORALL i IN 1..gpnm_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_nominee_master (
                    acct_branch_id,
                    address1,
                    address2,
                    address3,
                    auditable,
                    city,
                    created_by,
                    created_date,
                    created_sol_id,
                    date_of_birth,
                    date_of_cancellation,
                    date_of_nomination,
                    debit_ln_closure_amount,
                    debit_ln_closure_ref_id,
                    first_name,
                    guard_address1,
                    guard_address2,
                    guard_city,
                    guard_date_of_birth,
                    guard_name,
                    guard_pincode,
                    guard_relation_with_customer,
                    guard_state_code,
                    id,
                    is_active,
                    is_cancelled,
                    is_deleted,
                    is_nominee_minor,
                    last_mod_by,
                    last_mod_date,
                    ln_closure_branch_id,
                    ln_closure_date,
                    ln_closure_remarks,
                    mobile_number,
                    nominee_email,
                    nominee_id,
                    oper_acct_num,
                    payment_thru,
                    pincode,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    relation_with_customer,
                    remarks,
                    share_percentage,
                    state_code,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    gpnm_table_data(i).acct_branch_id,
                    gpnm_table_data(i).address1,
                    gpnm_table_data(i).address2,
                    gpnm_table_data(i).address3,
                    gpnm_table_data(i).auditable,
                    gpnm_table_data(i).city,
                    gpnm_table_data(i).created_by,
                    gpnm_table_data(i).created_date,
                    gpnm_table_data(i).created_sol_id,
                    gpnm_table_data(i).date_of_birth,
                    gpnm_table_data(i).date_of_cancellation,
                    gpnm_table_data(i).date_of_nomination,
                    gpnm_table_data(i).debit_ln_closure_amount,
                    gpnm_table_data(i).debit_ln_closure_ref_id,
                    gpnm_table_data(i).first_name,
                    gpnm_table_data(i).guard_address1,
                    gpnm_table_data(i).guard_address2,
                    gpnm_table_data(i).guard_city,
                    gpnm_table_data(i).guard_date_of_birth,
                    gpnm_table_data(i).guard_name,
                    gpnm_table_data(i).guard_pincode,
                    gpnm_table_data(i).guard_relation_with_customer,
                    gpnm_table_data(i).guard_state_code,
                    gpnm_table_data(i).id,
                    gpnm_table_data(i).is_active,
                    gpnm_table_data(i).is_cancelled,
                    gpnm_table_data(i).is_deleted,
                    gpnm_table_data(i).is_nominee_minor,
                    gpnm_table_data(i).last_mod_by,
                    gpnm_table_data(i).last_mod_date,
                    gpnm_table_data(i).ln_closure_branch_id,
                    gpnm_table_data(i).ln_closure_date,
                    gpnm_table_data(i).ln_closure_remarks,
                    gpnm_table_data(i).mobile_number,
                    gpnm_table_data(i).nominee_email,
                    gpnm_table_data(i).nominee_id,
                    gpnm_table_data(i).oper_acct_num,
                    gpnm_table_data(i).payment_thru,
                    gpnm_table_data(i).pincode,
                    gpnm_table_data(i).ppf_acct_num,
                    gpnm_table_data(i).ppf_cust_id,
                    gpnm_table_data(i).ppf_guard_id,
                    gpnm_table_data(i).relation_with_customer,
                    gpnm_table_data(i).remarks,
                    gpnm_table_data(i).share_percentage,
                    gpnm_table_data(i).state_code,
                    gpnm_table_data(i).verified_by,
                    gpnm_table_data(i).verified_date,
                    gpnm_table_data(i).verified_status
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
                    log_mig_ppf_error(gpnm_table_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_nominee_master');
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        gpnm_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpnm_cur;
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
END msp_gbm_ppf_nominee_master;