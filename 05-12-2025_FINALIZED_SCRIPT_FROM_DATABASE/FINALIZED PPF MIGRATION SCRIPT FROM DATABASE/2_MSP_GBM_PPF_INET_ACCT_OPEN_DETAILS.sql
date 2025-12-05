create or replace PROCEDURE         msp_gbm_ppf_inet_acct_open_details (
    msg_out OUT VARCHAR2
) AS

    TYPE gpiaod_ref_cur IS REF CURSOR;
    gpiaod_cur                  gpiaod_ref_cur;
    l_batch_size                CONSTANT PLS_INTEGER := 500;
    TYPE ppf_inet_acct_holder_rec IS RECORD (
        application_date         gbm_ppf_inet_acct_open_details.application_date%TYPE,
        application_status       gbm_ppf_inet_acct_open_details.application_status%TYPE,
        created_by               gbm_ppf_inet_acct_open_details.created_by%TYPE,
        created_date             gbm_ppf_inet_acct_open_details.created_date%TYPE,
        fin_year                 gbm_ppf_inet_acct_open_details.fin_year%TYPE,
        gbm_reference_id         gbm_ppf_inet_acct_open_details.gbm_reference_id%TYPE,
        gbm_tran_id              gbm_ppf_inet_acct_open_details.gbm_tran_id%TYPE,
        guard_aadhaar_no         gbm_ppf_inet_acct_open_details.guard_aadhaar_no%TYPE,
        guard_acct_branch_id     gbm_ppf_inet_acct_open_details.guard_acct_branch_id%TYPE,
        guard_address1           gbm_ppf_inet_acct_open_details.guard_address1%TYPE,
        guard_address2           gbm_ppf_inet_acct_open_details.guard_address2%TYPE,
        guard_cbs_cust_id        gbm_ppf_inet_acct_open_details.guard_cbs_cust_id%TYPE,
        guard_city               gbm_ppf_inet_acct_open_details.guard_city%TYPE,
        guard_date_of_birth      gbm_ppf_inet_acct_open_details.guard_date_of_birth%TYPE,
        guard_email              gbm_ppf_inet_acct_open_details.guard_email%TYPE,
        guard_name               gbm_ppf_inet_acct_open_details.guard_name%TYPE,
        guard_oper_acct_number   gbm_ppf_inet_acct_open_details.guard_oper_acct_number%TYPE,
        guard_pan_num            gbm_ppf_inet_acct_open_details.guard_pan_num%TYPE,
        guard_phone_number       gbm_ppf_inet_acct_open_details.guard_phone_number%TYPE,
        guard_pincode            gbm_ppf_inet_acct_open_details.guard_pincode%TYPE,
        guard_state              gbm_ppf_inet_acct_open_details.guard_state%TYPE,
        hldr_aadhaar_no          gbm_ppf_inet_acct_open_details.hldr_aadhaar_no%TYPE,
        hldr_acct_branch_id      gbm_ppf_inet_acct_open_details.hldr_acct_branch_id%TYPE,
        hldr_address1            gbm_ppf_inet_acct_open_details.hldr_address1%TYPE,
        hldr_address2            gbm_ppf_inet_acct_open_details.hldr_address2%TYPE,
        hldr_address3            gbm_ppf_inet_acct_open_details.hldr_address3%TYPE,
        hldr_cbs_cust_id         gbm_ppf_inet_acct_open_details.hldr_cbs_cust_id%TYPE,
        hldr_city                gbm_ppf_inet_acct_open_details.hldr_city%TYPE,
        hldr_date_of_birth       gbm_ppf_inet_acct_open_details.hldr_date_of_birth%TYPE,
        hldr_email               gbm_ppf_inet_acct_open_details.hldr_email%TYPE,
        hldr_first_name          gbm_ppf_inet_acct_open_details.hldr_first_name%TYPE,
        hldr_last_name           gbm_ppf_inet_acct_open_details.hldr_last_name%TYPE,
        hldr_middle_name         gbm_ppf_inet_acct_open_details.hldr_middle_name%TYPE,
        hldr_oper_acct_number    gbm_ppf_inet_acct_open_details.hldr_oper_acct_number%TYPE,
        hldr_pan_num             gbm_ppf_inet_acct_open_details.hldr_pan_num%TYPE,
        hldr_phone_number        gbm_ppf_inet_acct_open_details.hldr_phone_number%TYPE,
        hldr_pincode             gbm_ppf_inet_acct_open_details.hldr_pincode%TYPE,
        hldr_state               gbm_ppf_inet_acct_open_details.hldr_state%TYPE,
        hldr_type                gbm_ppf_inet_acct_open_details.hldr_type%TYPE,
        hub_dad_mom_name         gbm_ppf_inet_acct_open_details.hub_dad_mom_name%TYPE,
        id                       gbm_ppf_inet_acct_open_details.id%TYPE,
        init_cont_amt            gbm_ppf_inet_acct_open_details.init_cont_amt%TYPE,
        is_deleted               gbm_ppf_inet_acct_open_details.is_deleted%TYPE,
        is_nri                   gbm_ppf_inet_acct_open_details.is_nri%TYPE,
        ppf_acct_num             gbm_ppf_inet_acct_open_details.ppf_acct_num%TYPE,
        ppf_branch_id            gbm_ppf_inet_acct_open_details.ppf_branch_id%TYPE,
        ppf_cust_id              gbm_ppf_inet_acct_open_details.ppf_cust_id%TYPE,
        ppf_guard_id             gbm_ppf_inet_acct_open_details.ppf_guard_id%TYPE,
        reason_for_rejection     gbm_ppf_inet_acct_open_details.reason_for_rejection%TYPE,
        relation_with_minor      gbm_ppf_inet_acct_open_details.relation_with_minor%TYPE,
        tran_date                gbm_ppf_inet_acct_open_details.tran_date%TYPE,
        value_date               gbm_ppf_inet_acct_open_details.value_date%TYPE,
        verified_by              gbm_ppf_inet_acct_open_details.verified_by%TYPE,
        verified_date            gbm_ppf_inet_acct_open_details.verified_date%TYPE,
        verified_status          gbm_ppf_inet_acct_open_details.verified_status%TYPE
    );
    TYPE ppf_inet_acct_holder_tab IS
        TABLE OF ppf_inet_acct_holder_rec INDEX BY PLS_INTEGER;
    ppf_inet_acct_holder_data   ppf_inet_acct_holder_tab;
    v_batch_no                  NUMBER := 0;
    v_records_count             NUMBER;
    v_idx                       NUMBER;
    v_code                      NUMBER;
    v_msg                       VARCHAR2(2000);
    v_fin_year_start            NUMBER;
    v_fin_year_end              NUMBER;
    v_fin_year                  VARCHAR2(10);
    v_guard_name                gbm_ppf_inet_acct_open_details.guard_name%TYPE;
    v_hldr_email                gbm_ppf_inet_acct_open_details.hldr_email%TYPE;
    v_hldr_address1             gbm_ppf_inet_acct_open_details.hldr_address1%TYPE;
    v_ppf_guard_id              gbm_ppf_inet_acct_open_details.ppf_guard_id%TYPE;
    v_ppf_cust_id               gbm_ppf_inet_acct_open_details.ppf_cust_id%TYPE;
BEGIN
    OPEN gpiaod_cur FOR SELECT
                            to_date(created_date, 'DD/MM/RRRR') application_date,
                            req_status                    application_status,
                            NULL created_by,
                            to_date(created_date, 'DD/MM/RRRR') created_date,
                            NULL fin_year,
                            NULL gbm_reference_id,
                            NULL gbm_tran_id,
                            NULL guard_aadhaar_no,
                            NULL guard_acct_branch_id,
                            subscriber_guardian_address   guard_address1,
                            NULL guard_address2,
                            NULL guard_cbs_cust_id,
                            NULL guard_city,
                            NULL guard_date_of_birth,
                            NULL guard_email,
                            NULL guard_name,
                            NULL guard_oper_acct_number,
                            NULL guard_pan_num,
                            NULL guard_phone_number,
                            NULL guard_pincode,
                            NULL guard_state,
                            aadhaar_id                    hldr_aadhaar_no,
                            sol_id                        hldr_acct_branch_id,
                            NULL hldr_address1,
                            NULL hldr_address2,
                            NULL hldr_address3,
                            cust_id                       hldr_cbs_cust_id,
                            'MIG_CITY' hldr_city,
                            to_date(dob, 'DD/MM/RRRR') hldr_date_of_birth,
                            NULL hldr_email,
                            substr(acct_holder_name, 1, 90) hldr_first_name,
                            NULL hldr_last_name,
                            NULL hldr_middle_name,
                            sb_account                    hldr_oper_acct_number,
                            pan_gir_num                   hldr_pan_num,
                            phone_num                     hldr_phone_number,
                            NULL hldr_pincode,
                            'MIGST' hldr_state,
                            is_minor                      hldr_type,
                            father_name                   hub_dad_mom_name,
                            NULL id,
                            NULL init_cont_amt,
                            'N' is_deleted,
                            'N' is_nri,
                            ppf_acct_num                  ppf_acct_num,
                            sol_id                        ppf_branch_id,
                            NULL ppf_cust_id,
                            NULL ppf_guard_id,
                            NULL reason_for_rejection,
                            substr(relation_with_minor, 1, 5) relation_with_minor,
                            to_date(created_date, 'DD/MM/RRRR') tran_date,
                            to_date(created_date, 'DD/MM/RRRR') value_date,
                            NULL verified_by,
                            to_date(created_date, 'DD/MM/RRRR') verified_date,
                            'Y' verified_status
                        FROM
                            miggbm2.mig_gbm_ppf_inet_acct_open a
                        WHERE
                            ppf_acct_num IN (
                                '0103PPF0000000000001',
                                '0103PPF0000000000001',
                                '101PPF00000000000002',
                                '33730PPF000000000002',
                                '34540PPF000000002908'
                            )
                        ORDER BY
                            a.ppf_acct_num;

    LOOP
        FETCH gpiaod_cur BULK COLLECT INTO ppf_inet_acct_holder_data LIMIT l_batch_size;
        EXIT WHEN ppf_inet_acct_holder_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := ppf_inet_acct_holder_data.count;
        FOR i IN 1..ppf_inet_acct_holder_data.count LOOP BEGIN
            v_fin_year_start := NULL;
            v_fin_year_end := NULL;
            v_fin_year := NULL;
            v_guard_name := NULL;
            v_hldr_email := NULL;
            v_hldr_address1 := NULL;
            v_ppf_guard_id := NULL;
            v_ppf_cust_id := NULL;
            ppf_inet_acct_holder_data(i).gbm_reference_id := trim('PPFINET'
                                                                  || lpad(seq_ppf_account_regist_inet.nextval, 6, 0));

            ppf_inet_acct_holder_data(i).hldr_type :=
                CASE
                    WHEN ppf_inet_acct_holder_data(i).hldr_type = 'Y' THEN
                        'M'
                    ELSE 'I'
                END;

            v_fin_year_start := extract(YEAR FROM ppf_inet_acct_holder_data(i).created_date) - CASE
                WHEN extract(MONTH FROM ppf_inet_acct_holder_data(i).created_date) < 4 THEN
                    1
                ELSE 0
            END;

            v_fin_year_end := v_fin_year_start + 1;
            ppf_inet_acct_holder_data(i).fin_year := v_fin_year_start
                                                     || '-'
                                                     || v_fin_year_end;
            SELECT
                substr(rtrim(nvl(substr(applicant_first_name, 1, 90), '')
                             || nvl(substr(applicant_middle_name, 1, 30), '')
                             || nvl(substr(applicant_last_name, 1, 30), '')), 1, 150) guard_name,
                nvl(email_id, 'MIG_MAIL') hldr_email,
                nvl(applicant_address, 'GBMMIG_ADDRESS') v_hldr_address1,
                nvl(created_by, 'SYSTEM'),
                nvl(last_mod_by, 'SYSTEM')
            INTO
                v_guard_name,
                v_hldr_email,
                v_hldr_address1,
                ppf_inet_acct_holder_data(i).created_by,
                ppf_inet_acct_holder_data(i).verified_by
            FROM
                miggbm2.mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = ppf_inet_acct_holder_data(i).ppf_acct_num
                AND ROWNUM = 1;

            ppf_inet_acct_holder_data(i).guard_name := v_guard_name;
            ppf_inet_acct_holder_data(i).hldr_email := v_hldr_email;
            ppf_inet_acct_holder_data(i).id := miggbm2.seq_ppf_account_regist_inet.nextval;
            ppf_inet_acct_holder_data(i).init_cont_amt := 0;
            ppf_inet_acct_holder_data(i).hldr_address1 := v_hldr_address1;
            ppf_inet_acct_holder_data(i).application_status :=
                CASE
                    WHEN ppf_inet_acct_holder_data(i).application_status = 'Y' THEN
                        'A'
                    ELSE 'N'
                END;

            SELECT
                ppf_cust_id,
                CASE
                    WHEN hldr_type = 'I' THEN
                        ppf_guard_id
                    ELSE
                        NULL
                END AS ppf_guard_id
            INTO
                v_ppf_cust_id,
                v_ppf_guard_id
            FROM
                miggbm2.gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = ppf_inet_acct_holder_data(i).ppf_acct_num
                AND ROWNUM = 1;

            ppf_inet_acct_holder_data(i).ppf_cust_id := v_ppf_cust_id;
            ppf_inet_acct_holder_data(i).ppf_guard_id := v_ppf_guard_id;
            ppf_inet_acct_holder_data(i).relation_with_minor :=
                CASE
                    WHEN lower(ppf_inet_acct_holder_data(i).relation_with_minor) = 'fathe' AND ppf_inet_acct_holder_data(i).hldr_type
                    = 'M' THEN
                        'RE003'
                    WHEN lower(ppf_inet_acct_holder_data(i).relation_with_minor) = 'mothe' AND ppf_inet_acct_holder_data(i).hldr_type
                    = 'M' THEN
                        'RE004'
                    WHEN lower(ppf_inet_acct_holder_data(i).relation_with_minor) = 'legal' AND ppf_inet_acct_holder_data(i).hldr_type
                    = 'M' THEN
                        'G'
                    ELSE NULL
                END;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || nvl(ppf_inet_acct_holder_data(i).ppf_acct_num, '<NULL>')
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(ppf_inet_acct_holder_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'msp_gbm_ppf_inet_acct_open_details'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..ppf_inet_acct_holder_data.count SAVE EXCEPTIONS
                INSERT INTO gbm_ppf_inet_acct_open_details (
                    application_date,
                    application_status,
                    created_by,
                    created_date,
                    fin_year,
                    gbm_reference_id,
                    gbm_tran_id,
                    guard_aadhaar_no,
                    guard_acct_branch_id,
                    guard_address1,
                    guard_address2,
                    guard_cbs_cust_id,
                    guard_city,
                    guard_date_of_birth,
                    guard_email,
                    guard_name,
                    guard_oper_acct_number,
                    guard_pan_num,
                    guard_phone_number,
                    guard_pincode,
                    guard_state,
                    hldr_aadhaar_no,
                    hldr_acct_branch_id,
                    hldr_address1,
                    hldr_address2,
                    hldr_address3,
                    hldr_cbs_cust_id,
                    hldr_city,
                    hldr_date_of_birth,
                    hldr_email,
                    hldr_first_name,
                    hldr_last_name,
                    hldr_middle_name,
                    hldr_oper_acct_number,
                    hldr_pan_num,
                    hldr_phone_number,
                    hldr_pincode,
                    hldr_state,
                    hldr_type,
                    hub_dad_mom_name,
                    id,
                    init_cont_amt,
                    is_deleted,
                    is_nri,
                    ppf_acct_num,
                    ppf_branch_id,
                    ppf_cust_id,
                    ppf_guard_id,
                    reason_for_rejection,
                    relation_with_minor,
                    tran_date,
                    value_date,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    ppf_inet_acct_holder_data(i).application_date,
                    ppf_inet_acct_holder_data(i).application_status,
                    ppf_inet_acct_holder_data(i).created_by,
                    ppf_inet_acct_holder_data(i).created_date,
                    ppf_inet_acct_holder_data(i).fin_year,
                    ppf_inet_acct_holder_data(i).gbm_reference_id,
                    ppf_inet_acct_holder_data(i).gbm_tran_id,
                    ppf_inet_acct_holder_data(i).guard_aadhaar_no,
                    ppf_inet_acct_holder_data(i).guard_acct_branch_id,
                    ppf_inet_acct_holder_data(i).guard_address1,
                    ppf_inet_acct_holder_data(i).guard_address2,
                    ppf_inet_acct_holder_data(i).guard_cbs_cust_id,
                    ppf_inet_acct_holder_data(i).guard_city,
                    ppf_inet_acct_holder_data(i).guard_date_of_birth,
                    ppf_inet_acct_holder_data(i).guard_email,
                    ppf_inet_acct_holder_data(i).guard_name,
                    ppf_inet_acct_holder_data(i).guard_oper_acct_number,
                    ppf_inet_acct_holder_data(i).guard_pan_num,
                    ppf_inet_acct_holder_data(i).guard_phone_number,
                    ppf_inet_acct_holder_data(i).guard_pincode,
                    ppf_inet_acct_holder_data(i).guard_state,
                    ppf_inet_acct_holder_data(i).hldr_aadhaar_no,
                    ppf_inet_acct_holder_data(i).hldr_acct_branch_id,
                    ppf_inet_acct_holder_data(i).hldr_address1,
                    ppf_inet_acct_holder_data(i).hldr_address2,
                    ppf_inet_acct_holder_data(i).hldr_address3,
                    ppf_inet_acct_holder_data(i).hldr_cbs_cust_id,
                    ppf_inet_acct_holder_data(i).hldr_city,
                    ppf_inet_acct_holder_data(i).hldr_date_of_birth,
                    ppf_inet_acct_holder_data(i).hldr_email,
                    ppf_inet_acct_holder_data(i).hldr_first_name,
                    ppf_inet_acct_holder_data(i).hldr_last_name,
                    ppf_inet_acct_holder_data(i).hldr_middle_name,
                    ppf_inet_acct_holder_data(i).hldr_oper_acct_number,
                    ppf_inet_acct_holder_data(i).hldr_pan_num,
                    ppf_inet_acct_holder_data(i).hldr_phone_number,
                    ppf_inet_acct_holder_data(i).hldr_pincode,
                    ppf_inet_acct_holder_data(i).hldr_state,
                    ppf_inet_acct_holder_data(i).hldr_type,
                    ppf_inet_acct_holder_data(i).hub_dad_mom_name,
                    ppf_inet_acct_holder_data(i).id,
                    ppf_inet_acct_holder_data(i).init_cont_amt,
                    ppf_inet_acct_holder_data(i).is_deleted,
                    ppf_inet_acct_holder_data(i).is_nri,
                    ppf_inet_acct_holder_data(i).ppf_acct_num,
                    ppf_inet_acct_holder_data(i).ppf_branch_id,
                    ppf_inet_acct_holder_data(i).ppf_cust_id,
                    ppf_inet_acct_holder_data(i).ppf_guard_id,
                    ppf_inet_acct_holder_data(i).reason_for_rejection,
                    ppf_inet_acct_holder_data(i).relation_with_minor,
                    ppf_inet_acct_holder_data(i).tran_date,
                    ppf_inet_acct_holder_data(i).value_date,
                    ppf_inet_acct_holder_data(i).verified_by,
                    ppf_inet_acct_holder_data(i).verified_date,
                    ppf_inet_acct_holder_data(i).verified_status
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
                    log_mig_ppf_error(ppf_inet_acct_holder_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_inet_acct_open_details'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_inet_acct_open_details', v_records_count, 'COMPLETED');
        ppf_inet_acct_holder_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpiaod_cur;
    msg_out := 'SUCCESS';
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        dbms_output.put_line('Error at FETCH: ' || sqlerrm);
        msg_out := sqlerrm
                   || ' '
                   || dbms_utility.format_error_backtrace;
--log_ins_count :=
  -- mig_fn_gbm_scss_log ('PPF', 'GBM_PPF_CUSTOMER_MASTER', NULL,
               --         msg_out);
END msp_gbm_ppf_inet_acct_open_details;
