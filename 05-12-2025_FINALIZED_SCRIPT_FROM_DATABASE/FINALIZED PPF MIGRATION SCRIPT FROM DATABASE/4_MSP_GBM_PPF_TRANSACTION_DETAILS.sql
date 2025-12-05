create or replace PROCEDURE         msp_gbm_ppf_transaction_details (
    msg_out OUT VARCHAR2
) AS

    TYPE gptd_ref_cur IS REF CURSOR;
    gptd_cur            gptd_ref_cur;
    l_batch_size        CONSTANT PLS_INTEGER := 500;
    TYPE gptd_rec IS RECORD (
        cbs_tran_id               gbm_ppf_transaction_details.cbs_tran_id%TYPE,
        created_by                gbm_ppf_transaction_details.created_by%TYPE,
        created_date              gbm_ppf_transaction_details.created_date%TYPE,
        curr_balance              gbm_ppf_transaction_details.curr_balance%TYPE,
        deposit_branch_id         gbm_ppf_transaction_details.deposit_branch_id%TYPE,
        dep_srl_num               gbm_ppf_transaction_details.dep_srl_num%TYPE,
        fin_year_end              gbm_ppf_transaction_details.fin_year_end%TYPE,
        fin_year_start            gbm_ppf_transaction_details.fin_year_start%TYPE,
        gbm_tran_id               gbm_ppf_transaction_details.gbm_tran_id%TYPE,
        gbm_tran_ref_id           gbm_ppf_transaction_details.gbm_tran_ref_id%TYPE,
        id                        gbm_ppf_transaction_details.id%TYPE,
        inet_ref_num              gbm_ppf_transaction_details.inet_ref_num%TYPE,
        inter_deposit_branch_id   gbm_ppf_transaction_details.inter_deposit_branch_id%TYPE,
        int_eligible_balance      gbm_ppf_transaction_details.int_eligible_balance%TYPE,
        is_deleted                gbm_ppf_transaction_details.is_deleted%TYPE,
        last_mod_by               gbm_ppf_transaction_details.last_mod_by%TYPE,
        last_mod_date             gbm_ppf_transaction_details.last_mod_date%TYPE,
        payment_thru              gbm_ppf_transaction_details.payment_thru%TYPE,
        ppf_acct_num              gbm_ppf_transaction_details.ppf_acct_num%TYPE,
        ppf_cust_id               gbm_ppf_transaction_details.ppf_cust_id%TYPE,
        ppf_guard_id              gbm_ppf_transaction_details.ppf_guard_id%TYPE,
        remarks                   gbm_ppf_transaction_details.remarks%TYPE,
        scheme_code               gbm_ppf_transaction_details.scheme_code%TYPE,
        tran_amount               gbm_ppf_transaction_details.tran_amount%TYPE,
        tran_date                 gbm_ppf_transaction_details.tran_date%TYPE,
        tran_mode                 gbm_ppf_transaction_details.tran_mode%TYPE,
        tran_particulars          gbm_ppf_transaction_details.tran_particulars%TYPE,
        tran_type                 gbm_ppf_transaction_details.tran_type%TYPE,
        value_date                gbm_ppf_transaction_details.value_date%TYPE,
        verified_by               gbm_ppf_transaction_details.verified_by%TYPE,
        verified_date             gbm_ppf_transaction_details.verified_date%TYPE,
        verified_status           gbm_ppf_transaction_details.verified_status%TYPE
    );
    TYPE gptd_tab IS
        TABLE OF gptd_rec INDEX BY PLS_INTEGER;
    gptd_tab_data       gptd_tab;
    v_batch_no          NUMBER := 0;
    v_records_count     NUMBER;
    v_idx               NUMBER;
    v_code              NUMBER;
    v_msg               VARCHAR2(2000);
    v_finacle_tran_id   gbm_ppf_transaction_details.cbs_tran_id%TYPE;
    v_gbm_tran_id       gbm_ppf_transaction_details.gbm_tran_id%TYPE;
    v_ppf_guard_id      gbm_ppf_transaction_details.ppf_guard_id%TYPE;
    v_ppf_cust_id       gbm_ppf_transaction_details.ppf_cust_id%TYPE;
BEGIN
    OPEN gptd_cur FOR SELECT
                          NULL cbs_tran_id,
                          created_by         created_by,
                          to_date(created_date, 'DD/MM/RRRR') created_date,
                          nvl(curr_balance, 0) curr_balance,
                          sol_id             deposit_branch_id,
                          NULL dep_srl_num,
                          fin_year_end       fin_year_end,
                          fin_year_start     fin_year_start,
                          NULL gbm_tran_id,
                          gbm_tran_ref_id    gbm_tran_ref_id,
                          NULL id,
                          inet_ref_number    inet_ref_num,
                          tran_sol_id        inter_deposit_branch_id,
                          nvl(int_eligible_amount, 0) int_eligible_balance,
                          is_deleted         is_deleted,
                          nvl(last_mod_by, 'SYSTEM') last_mod_by,
                          to_date(last_mod_date, 'DD/MM/RRRR') last_mod_date,
                          payment_through    payment_thru,
                          ppf_acct_num       ppf_acct_num,
                          NULL ppf_cust_id,
                          NULL ppf_guard_id,
                          substr(remarks, 1, 100) remarks,
                          sch_code           scheme_code,
                          nvl(tran_amount, 0) tran_amount,
                          nvl(to_date(tran_date, 'DD/MM/RRRR'), to_date(value_date, 'DD/MM/RRRR')) tran_date,
                          tran_mode          tran_mode,
                          tran_particulars   tran_particulars,
                          tran_type          tran_type,
                          to_date(value_date, 'DD/MM/RRRR') value_date,
                          last_mod_by        verified_by,
                          to_date(last_mod_date, 'DD/MM/RRRR') verified_date,
                          verified_status    verified_status
                      FROM
                          miggbm2.mig_gbm_ppf_transaction_details
--         WHERE ppf_acct_num = '31900PPF000000000295'
                      ORDER BY
                          ppf_acct_num,
                          srl_num,
                          tran_date,
                          value_date;

    LOOP
        FETCH gptd_cur BULK COLLECT INTO gptd_tab_data LIMIT l_batch_size;
        EXIT WHEN gptd_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gptd_tab_data.count;
        FOR i IN 1..gptd_tab_data.count LOOP BEGIN
            SELECT
                finacle_tran_id,
                gbm_tran_id
            INTO
                v_finacle_tran_id,
                v_gbm_tran_id
            FROM
                miggbm2.mig_gbm_transaction_table
            WHERE
                gbm_tran_ref_id = gptd_tab_data(i).gbm_tran_ref_id;
--            v_finacle_tran_id := 'FIN123';
--            v_gbm_tran_id := 'GBMARUN123';

            gptd_tab_data(i).cbs_tran_id := v_finacle_tran_id;
            gptd_tab_data(i).gbm_tran_id := v_gbm_tran_id;
            gptd_tab_data(i).id := seq_ppf_transaction_details.nextval;
            gptd_tab_data(i).dep_srl_num := gptd_tab_data(i).id;
            SELECT
                ppf_cust_id,
                ppf_guard_id
            INTO
                v_ppf_cust_id,
                v_ppf_guard_id
            FROM
                miggbm2.gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = gptd_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            gptd_tab_data(i).ppf_cust_id := v_ppf_cust_id;
            gptd_tab_data(i).ppf_guard_id := v_ppf_guard_id;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || nvl(gptd_tab_data(i).ppf_acct_num, '<NULL>')
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(gptd_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'msp_gbm_ppf_transaction_details_lookup'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..gptd_tab_data.count SAVE EXCEPTIONS
                INSERT INTO gbm_ppf_transaction_details (
                    cbs_tran_id,
                    created_by,
                    created_date,
                    curr_balance,
                    deposit_branch_id,
                    dep_srl_num,
                    fin_year_end,
                    fin_year_start,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    id,
                    inet_ref_num,
                    inter_deposit_branch_id,
                    int_eligible_balance,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    payment_thru,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    remarks,
                    scheme_code,
                    tran_amount,
                    tran_date,
                    tran_mode,
                    tran_particulars,
                    tran_type,
                    value_date,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    gptd_tab_data(i).cbs_tran_id,
                    gptd_tab_data(i).created_by,
                    gptd_tab_data(i).created_date,
                    gptd_tab_data(i).curr_balance,
                    gptd_tab_data(i).deposit_branch_id,
                    gptd_tab_data(i).dep_srl_num,
                    gptd_tab_data(i).fin_year_end,
                    gptd_tab_data(i).fin_year_start,
                    gptd_tab_data(i).gbm_tran_id,
                    gptd_tab_data(i).gbm_tran_ref_id,
                    gptd_tab_data(i).id,
                    gptd_tab_data(i).inet_ref_num,
                    gptd_tab_data(i).inter_deposit_branch_id,
                    gptd_tab_data(i).int_eligible_balance,
                    gptd_tab_data(i).is_deleted,
                    gptd_tab_data(i).last_mod_by,
                    gptd_tab_data(i).last_mod_date,
                    gptd_tab_data(i).payment_thru,
                    gptd_tab_data(i).ppf_acct_num,
                    gptd_tab_data(i).ppf_cust_id,
                    gptd_tab_data(i).ppf_guard_id,
                    gptd_tab_data(i).remarks,
                    gptd_tab_data(i).scheme_code,
                    gptd_tab_data(i).tran_amount,
                    gptd_tab_data(i).tran_date,
                    gptd_tab_data(i).tran_mode,
                    gptd_tab_data(i).tran_particulars,
                    gptd_tab_data(i).tran_type,
                    gptd_tab_data(i).value_date,
                    gptd_tab_data(i).verified_by,
                    gptd_tab_data(i).verified_date,
                    gptd_tab_data(i).verified_status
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
                    log_mig_ppf_error(gptd_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_transaction_details')
                    ;
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_transaction_details', v_records_count, 'COMPLETED');
        gptd_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gptd_cur;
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
END msp_gbm_ppf_transaction_details;
