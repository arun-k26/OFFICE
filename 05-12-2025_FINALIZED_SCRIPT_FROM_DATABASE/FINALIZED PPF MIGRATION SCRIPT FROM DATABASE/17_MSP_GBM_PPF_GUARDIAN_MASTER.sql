CREATE OR REPLACE PROCEDURE msp_gbm_ppf_guardian_master (
    msg_out OUT VARCHAR2
) AS

    TYPE guard_mas_ref_cur IS REF CURSOR;
    guard_mas_cur        guard_mas_ref_cur;
    l_batch_size         CONSTANT PLS_INTEGER := 500;
    TYPE guard_mas_rec IS RECORD (
        acct_branch_id           gbm_ppf_guardian_master.acct_branch_id%TYPE,
        application_date         gbm_ppf_guardian_master.application_date%TYPE,
        auditable                gbm_ppf_guardian_master.auditable%TYPE,
        cbs_cust_id              gbm_ppf_guardian_master.cbs_cust_id%TYPE,
        created_by               gbm_ppf_guardian_master.created_by%TYPE,
        created_date             gbm_ppf_guardian_master.created_date%TYPE,
        gbm_reference_id         gbm_ppf_guardian_master.gbm_reference_id%TYPE,
        guard_aadhaar_no         gbm_ppf_guardian_master.guard_aadhaar_no%TYPE,
        guard_address1           gbm_ppf_guardian_master.guard_address1%TYPE,
        guard_address2           gbm_ppf_guardian_master.guard_address2%TYPE,
        guard_city               gbm_ppf_guardian_master.guard_city%TYPE,
        guard_date_of_birth      gbm_ppf_guardian_master.guard_date_of_birth%TYPE,
        guard_email              gbm_ppf_guardian_master.guard_email%TYPE,
        guard_exp_date           gbm_ppf_guardian_master.guard_exp_date%TYPE,
        guard_is_exp             gbm_ppf_guardian_master.guard_is_exp%TYPE,
        guard_name               gbm_ppf_guardian_master.guard_name%TYPE,
        guard_oper_acct_number   gbm_ppf_guardian_master.guard_oper_acct_number%TYPE,
        guard_pan_num            gbm_ppf_guardian_master.guard_pan_num%TYPE,
        guard_phone_number       gbm_ppf_guardian_master.guard_phone_number%TYPE,
        guard_pincode            gbm_ppf_guardian_master.guard_pincode%TYPE,
        guard_state              gbm_ppf_guardian_master.guard_state%TYPE,
        guard_status             gbm_ppf_guardian_master.guard_status%TYPE,
        id                       gbm_ppf_guardian_master.id%TYPE,
        is_deleted               gbm_ppf_guardian_master.is_deleted%TYPE,
        last_mod_by              gbm_ppf_guardian_master.last_mod_by%TYPE,
        last_mod_date            gbm_ppf_guardian_master.last_mod_date%TYPE,
        payment_thru             gbm_ppf_guardian_master.payment_thru%TYPE,
        ppf_guard_id             gbm_ppf_guardian_master.ppf_guard_id%TYPE,
        relation_with_minor      gbm_ppf_guardian_master.relation_with_minor%TYPE,
        remarks                  gbm_ppf_guardian_master.remarks%TYPE,
        scheme_code              gbm_ppf_guardian_master.scheme_code%TYPE,
        verified_by              gbm_ppf_guardian_master.verified_by%TYPE,
        verified_date            gbm_ppf_guardian_master.verified_date%TYPE,
        verified_status          gbm_ppf_guardian_master.verified_status%TYPE,
        ppf_acct_num             gbm_ppf_acct_maintenance.ppf_acct_num%TYPE
    );
    TYPE guard_mas_tab IS
        TABLE OF guard_mas_rec INDEX BY PLS_INTEGER;
    guard_mas_tab_data   guard_mas_tab;
    v_batch_no           NUMBER := 0;
    v_records_count      NUMBER;
    v_idx                NUMBER;
    v_code               NUMBER;
    v_msg                VARCHAR2(2000);
    v_ppf_guard_id       gbm_ppf_guardian_master.ppf_guard_id%TYPE;
    v_hldr_type          gbm_ppf_acct_maintenance.hldr_type%TYPE;
BEGIN
    OPEN guard_mas_cur FOR SELECT
                               sol_id            acct_branch_id,
                               to_date(acct_open_date, 'DD/MM/RRRR') application_date,
                               '1' auditable,
                               cust_id           cbs_cust_id,
                               created_by        created_by,
                               to_date(created_date, 'DD/MM/RRRR') created_date,
                               NULL gbm_reference_id,
                               NULL guard_aadhaar_no,
                               'MIG_ADD1' guard_address1,
                               NULL guard_address2,
                               'MIG_CITY' guard_city,
                               TO_DATE('01/01/2000', 'DD/MM/RRRR') guard_date_of_birth,
                               NULL guard_email,
                               NULL guard_exp_date,
                               NULL guard_is_exp,
                               applicant_first_name
                               || ' '
                               || applicant_last_name
                               || ' '
                               || applicant_middle_name guard_name,
                               NULL guard_oper_acct_number,
                               NULL guard_pan_num,
                               NULL guard_phone_number,
                               '123456' guard_pincode,
                               'MIGST' guard_state,
                               NULL guard_status,
                               NULL id,
                               'N' is_deleted,
                               last_mod_by       last_mod_by,
                               to_date(last_mod_date, 'DD/MM/RRRR') last_mod_date,
                               NULL payment_thru,
                               NULL ppf_guard_id,
                               substr(relation_with_acct_holder, 1, 5) relation_with_minor,
                               remarks           remarks,
                               '0900' scheme_code,
                               last_mod_by       verified_by,
                               to_date(last_mod_date, 'DD/MM/RRRR') verified_date,
                               verified_status   verified_status,
                               ppf_acct_num      ppf_acct_num
                           FROM
                               miggbm2.mig_gbm_ppf_acct_holder;

    LOOP
        FETCH guard_mas_cur BULK COLLECT INTO guard_mas_tab_data LIMIT l_batch_size;
        EXIT WHEN guard_mas_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := guard_mas_tab_data.count;
        FOR i IN 1..guard_mas_tab_data.count LOOP BEGIN
            guard_mas_tab_data(i).id := seq_ppf_guardian_master.nextval;
            SELECT
                ppf_guard_id,
                hldr_type
            INTO
                v_ppf_guard_id,
                v_hldr_type
            FROM
                miggbm2.gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = guard_mas_tab_data(i).ppf_acct_num
                AND hldr_type = 'M'
                AND ROWNUM = 1;

            guard_mas_tab_data(i).ppf_guard_id := v_ppf_guard_id;
            guard_mas_tab_data(i).relation_with_minor :=
                CASE
                    WHEN lower(guard_mas_tab_data(i).relation_with_minor) = 'fathe' AND v_hldr_type = 'M' THEN
                        'RE003'
                    WHEN lower(guard_mas_tab_data(i).relation_with_minor) = 'mothe' AND v_hldr_type = 'M' THEN
                        'RE004'
                    WHEN lower(guard_mas_tab_data(i).relation_with_minor) = 'legal' AND v_hldr_type = 'M' THEN
                        'G'
                END;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(guard_mas_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'GBM_PPF_GUARDIAN_MASTER'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..guard_mas_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_guardian_master (
                    acct_branch_id,
                    application_date,
                    auditable,
                    cbs_cust_id,
                    created_by,
                    created_date,
                    gbm_reference_id,
                    guard_aadhaar_no,
                    guard_address1,
                    guard_address2,
                    guard_city,
                    guard_date_of_birth,
                    guard_email,
                    guard_exp_date,
                    guard_is_exp,
                    guard_name,
                    guard_oper_acct_number,
                    guard_pan_num,
                    guard_phone_number,
                    guard_pincode,
                    guard_state,
                    guard_status,
                    id,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    payment_thru,
                    ppf_guard_id,
                    relation_with_minor,
                    remarks,
                    scheme_code,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    guard_mas_tab_data(i).acct_branch_id,
                    guard_mas_tab_data(i).application_date,
                    guard_mas_tab_data(i).auditable,
                    guard_mas_tab_data(i).cbs_cust_id,
                    guard_mas_tab_data(i).created_by,
                    guard_mas_tab_data(i).created_date,
                    guard_mas_tab_data(i).gbm_reference_id,
                    guard_mas_tab_data(i).guard_aadhaar_no,
                    guard_mas_tab_data(i).guard_address1,
                    guard_mas_tab_data(i).guard_address2,
                    guard_mas_tab_data(i).guard_city,
                    guard_mas_tab_data(i).guard_date_of_birth,
                    guard_mas_tab_data(i).guard_email,
                    guard_mas_tab_data(i).guard_exp_date,
                    guard_mas_tab_data(i).guard_is_exp,
                    guard_mas_tab_data(i).guard_name,
                    guard_mas_tab_data(i).guard_oper_acct_number,
                    guard_mas_tab_data(i).guard_pan_num,
                    guard_mas_tab_data(i).guard_phone_number,
                    guard_mas_tab_data(i).guard_pincode,
                    guard_mas_tab_data(i).guard_state,
                    guard_mas_tab_data(i).guard_status,
                    guard_mas_tab_data(i).id,
                    guard_mas_tab_data(i).is_deleted,
                    guard_mas_tab_data(i).last_mod_by,
                    guard_mas_tab_data(i).last_mod_date,
                    guard_mas_tab_data(i).payment_thru,
                    guard_mas_tab_data(i).ppf_guard_id,
                    guard_mas_tab_data(i).relation_with_minor,
                    guard_mas_tab_data(i).remarks,
                    guard_mas_tab_data(i).scheme_code,
                    guard_mas_tab_data(i).verified_by,
                    guard_mas_tab_data(i).verified_date,
                    guard_mas_tab_data(i).verified_status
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

                    log_mig_ppf_error(guard_mas_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'GBM_PPF_GUARDIAN_MASTER'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'GBM_PPF_GUARDIAN_MASTER', v_records_count, 'COMPLETED');
        guard_mas_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE guard_mas_cur;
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
END msp_gbm_ppf_guardian_master;