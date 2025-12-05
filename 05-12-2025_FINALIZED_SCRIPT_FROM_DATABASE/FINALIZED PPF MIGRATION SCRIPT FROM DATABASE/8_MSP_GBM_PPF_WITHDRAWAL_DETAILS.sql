create or replace PROCEDURE         msp_gbm_ppf_withdrawal_details (
    msg_out OUT VARCHAR2
) AS

    TYPE gpwd_ref_cur IS REF CURSOR;
    gpwd_cur                  gpwd_ref_cur;
    l_batch_size              CONSTANT PLS_INTEGER := 500;
    TYPE gpwd_rec IS RECORD (
        acct_branch_id          gbm_ppf_withdrawal_details.acct_branch_id%TYPE,
        cbs_tran_id             gbm_ppf_withdrawal_details.cbs_tran_id%TYPE,
        created_by              gbm_ppf_withdrawal_details.created_by%TYPE,
        created_date            gbm_ppf_withdrawal_details.created_date%TYPE,
        credit_acct_number      gbm_ppf_withdrawal_details.credit_acct_number%TYPE,
        curr_wdl_amount         gbm_ppf_withdrawal_details.curr_wdl_amount%TYPE,
        deposit_branch_id       gbm_ppf_withdrawal_details.deposit_branch_id%TYPE,
        elig_wdl_amount         gbm_ppf_withdrawal_details.elig_wdl_amount%TYPE,
        fin_year_end            gbm_ppf_withdrawal_details.fin_year_end%TYPE,
        fin_year_start          gbm_ppf_withdrawal_details.fin_year_start%TYPE,
        gbm_tran_id             gbm_ppf_withdrawal_details.gbm_tran_id%TYPE,
        gbm_tran_ref_id         gbm_ppf_withdrawal_details.gbm_tran_ref_id%TYPE,
        hldr_oper_acct_number   gbm_ppf_withdrawal_details.hldr_oper_acct_number%TYPE,
        id                      gbm_ppf_withdrawal_details.id%TYPE,
        is_deleted              gbm_ppf_withdrawal_details.is_deleted%TYPE,
        last_mod_by             gbm_ppf_withdrawal_details.last_mod_by%TYPE,
        last_mod_date           gbm_ppf_withdrawal_details.last_mod_date%TYPE,
        payment_thru            gbm_ppf_withdrawal_details.payment_thru%TYPE,
        ppf_acct_num            gbm_ppf_withdrawal_details.ppf_acct_num%TYPE,
        ppf_cust_id             gbm_ppf_withdrawal_details.ppf_cust_id%TYPE,
        ppf_guard_id            gbm_ppf_withdrawal_details.ppf_guard_id%TYPE,
        remarks                 gbm_ppf_withdrawal_details.remarks%TYPE,
        scheme_code             gbm_ppf_withdrawal_details.scheme_code%TYPE,
        tran_date               gbm_ppf_withdrawal_details.tran_date%TYPE,
        tran_mode               gbm_ppf_withdrawal_details.tran_mode%TYPE,
        tran_type               gbm_ppf_withdrawal_details.tran_type%TYPE,
        value_date              gbm_ppf_withdrawal_details.value_date%TYPE,
        verified_by             gbm_ppf_withdrawal_details.verified_by%TYPE,
        verified_date           gbm_ppf_withdrawal_details.verified_date%TYPE,
        verified_status         gbm_ppf_withdrawal_details.verified_status%TYPE,
        wdl_rule                gbm_ppf_withdrawal_details.wdl_rule%TYPE,
        wdl_srl_num             gbm_ppf_withdrawal_details.wdl_srl_num%TYPE,
        wdl_type                gbm_ppf_withdrawal_details.wdl_type%TYPE,
        wth_rule_1              gbm_ppf_withdrawal_details.wth_rule_1%TYPE,
        wth_rule_2              gbm_ppf_withdrawal_details.wth_rule_2%TYPE
    );
    TYPE gpwd_tab IS
        TABLE OF gpwd_rec INDEX BY PLS_INTEGER;
    gpwd_tab_data             gpwd_tab;
    v_batch_no                NUMBER := 0;
    v_records_count           NUMBER;
    v_idx                     NUMBER;
    v_code                    NUMBER;
    v_msg                     VARCHAR2(2000);
    v_cbs_tran_id             gbm_ppf_withdrawal_details.cbs_tran_id%TYPE;
    v_gbm_tran_id             gbm_ppf_withdrawal_details.gbm_tran_id%TYPE;
    v_ppf_guard_id            gbm_ppf_withdrawal_details.ppf_guard_id%TYPE;
    v_ppf_cust_id             gbm_ppf_withdrawal_details.ppf_cust_id%TYPE;
    v_hldr_oper_acct_number   gbm_ppf_withdrawal_details.hldr_oper_acct_number%TYPE;
    v_fin_gbm_tran_id         NUMBER;
    v_ppf_cust_guard_id       NUMBER;
BEGIN
    OPEN gpwd_cur FOR SELECT
                          sol_id            acct_branch_id,
                          NULL cbs_tran_id,
                          created_by        created_by,
                          to_date(created_date, 'DD/MM/RRRR') created_date,
                          NULL credit_acct_number,
                          tran_amount       curr_wdl_amount,
                          sol_id            deposit_branch_id,
                          tran_amount       elig_wdl_amount,
                          fin_year_end      fin_year_end,
                          fin_year_start    fin_year_start,
                          NULL gbm_tran_id,
                          gbm_tran_ref_id   gbm_tran_ref_id,
                          NULL hldr_oper_acct_number,
                          NULL id,
                          is_deleted        is_deleted,
                          last_mod_by       last_mod_by,
                          to_date(last_mod_date, 'DD/MM/RRRR') last_mod_date,
                          nvl(payment_through, 'NA') payment_thru,
                          ppf_acct_num      ppf_acct_num,
                          NULL ppf_cust_id,
                          NULL ppf_guard_id,
                          substr(remarks, 1, 100) remarks,
                          '0900' scheme_code,
                          to_date(tran_date, 'DD/MM/RRRR') tran_date,
                          nvl(tran_mode, 'T') tran_mode,
                          tran_type         tran_type,
                          nvl(to_date(value_date, 'DD/MM/RRRR'), to_date(tran_date, 'DD/MM/RRRR')) value_date,
                          nvl(last_mod_by, 'SYSTEM') verified_by,
                          to_date(last_mod_date, 'DD/MM/RRRR') verified_date,
                          verified_status   verified_status,
                          NULL wdl_rule,
                          NULL wdl_srl_num,
                          NULL wdl_type,
                          NULL wth_rule_1,
                          NULL wth_rule_2
                      FROM
                          miggbm2.mig_gbm_ppf_transaction_details
                      WHERE
                          tran_type = 'W'
                      ORDER BY
                          ppf_acct_num;

    LOOP
        FETCH gpwd_cur BULK COLLECT INTO gpwd_tab_data LIMIT l_batch_size;
        EXIT WHEN gpwd_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gpwd_tab_data.count;
        FOR i IN 1..gpwd_tab_data.count LOOP BEGIN
            v_cbs_tran_id := NULL;
            v_gbm_tran_id := NULL;
            v_ppf_guard_id := NULL;
            v_ppf_cust_id := NULL;
            v_hldr_oper_acct_number := NULL;
            v_fin_gbm_tran_id := NULL;
            v_ppf_cust_guard_id := NULL;
            SELECT
                COUNT(*)
            INTO v_fin_gbm_tran_id
            FROM
                miggbm2.mig_gbm_transaction_table
            WHERE
                gbm_tran_ref_id = gpwd_tab_data(i).gbm_tran_ref_id;

            IF v_fin_gbm_tran_id > 0 THEN
                BEGIN
                    SELECT
                        finacle_tran_id,
                        gbm_tran_id
--                        acct_num
                    INTO
                        v_cbs_tran_id,
                        v_gbm_tran_id
--                        v_hldr_oper_acct_number
                    FROM
                        miggbm2.mig_gbm_transaction_table
                    WHERE
                        gbm_tran_ref_id = gpwd_tab_data(i).gbm_tran_ref_id
                        AND ROWNUM = 1;

                EXCEPTION
                    WHEN OTHERS THEN
                        gpwd_tab_data(i).gbm_tran_ref_id := 'MIG GBM_TRAN_REF_ID';
                        gpwd_tab_data(i).cbs_tran_id := 'MIG finacle_tran_id';
--                        gpwd_tab_data(i).gbm_tran_ref_id := null;
--                        gpwd_tab_data(i).cbs_tran_id := null;
                END;
--            ELSE
--                gpwd_tab_data.DELETE(i);
--                CONTINUE;
            END IF;

--            SELECT
--                COUNT(*)
--            INTO v_ppf_cust_guard_id
--            FROM
--                miggbm2.gbm_ppf_acct_maintenance
--            WHERE
--                ppf_acct_num = gpwd_tab_data(i).ppf_acct_num;
--
--            IF v_ppf_cust_guard_id > 0 THEN
--                BEGIN

            SELECT
                ppf_cust_id,
                ppf_guard_id
            INTO
                v_ppf_cust_id,
                v_ppf_guard_id
            FROM
                miggbm2.gbm_ppf_acct_maintenance
            WHERE
                ppf_acct_num = gpwd_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

--                EXCEPTION
--                    WHEN OTHERS THEN
--                        dbms_output.put_like('ppf_acct_num : '
--                                             || gpwd_tab_data(i).ppf_acct_num
--                                             || ' ppf_guard_id : '
--                                             || gpwd_tab_data(i).ppf_guard_id);
--
--                        gpwd_tab_data(i).ppf_acct_num := NULL;
--                        gpwd_tab_data(i).ppf_guard_id := NULL;
--                END;
----            ELSE
----                gpwd_tab_data.DELETE(i);
----                CONTINUE;
--            END IF;

--            v_cbs_tran_id := 'FIN123';
--            v_gbm_tran_id := 'GBMARUN123';

            SELECT
                sb_account
            INTO v_hldr_oper_acct_number
            FROM
                miggbm2.mig_gbm_ppf_acct_holder
            WHERE
                ppf_acct_num = gpwd_tab_data(i).ppf_acct_num
                AND ROWNUM = 1;

            gpwd_tab_data(i).cbs_tran_id := v_cbs_tran_id;
            gpwd_tab_data(i).gbm_tran_id := v_gbm_tran_id;
            gpwd_tab_data(i).hldr_oper_acct_number := v_hldr_oper_acct_number;
            gpwd_tab_data(i).ppf_cust_id := v_ppf_cust_id;
            gpwd_tab_data(i).ppf_guard_id := v_ppf_guard_id;
            gpwd_tab_data(i).id := seq_ppf_withdrawal_details.nextval;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(gpwd_tab_data(i).ppf_acct_num, '<NULL>'), v_msg, i, v_batch_no, 'MSP_GBM_PPF_WITHDRAWAL_DETAILS_lookup'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..gpwd_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_withdrawal_details (
                    acct_branch_id,
                    cbs_tran_id,
                    created_by,
                    created_date,
                    credit_acct_number,
                    curr_wdl_amount,
                    deposit_branch_id,
                    elig_wdl_amount,
                    fin_year_end,
                    fin_year_start,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    hldr_oper_acct_number,
                    id,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    payment_thru,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    remarks,
                    scheme_code,
                    tran_date,
                    tran_mode,
                    tran_type,
                    value_date,
                    verified_by,
                    verified_date,
                    verified_status,
                    wdl_rule,
                    wdl_srl_num,
                    wdl_type,
                    wth_rule_1,
                    wth_rule_2
                ) VALUES (
                    gpwd_tab_data(i).acct_branch_id,
                    gpwd_tab_data(i).cbs_tran_id,
                    gpwd_tab_data(i).created_by,
                    gpwd_tab_data(i).created_date,
                    gpwd_tab_data(i).credit_acct_number,
                    gpwd_tab_data(i).curr_wdl_amount,
                    gpwd_tab_data(i).deposit_branch_id,
                    gpwd_tab_data(i).elig_wdl_amount,
                    gpwd_tab_data(i).fin_year_end,
                    gpwd_tab_data(i).fin_year_start,
                    gpwd_tab_data(i).gbm_tran_id,
                    gpwd_tab_data(i).gbm_tran_ref_id,
                    gpwd_tab_data(i).hldr_oper_acct_number,
                    gpwd_tab_data(i).id,
                    gpwd_tab_data(i).is_deleted,
                    gpwd_tab_data(i).last_mod_by,
                    gpwd_tab_data(i).last_mod_date,
                    gpwd_tab_data(i).payment_thru,
                    gpwd_tab_data(i).ppf_acct_num,
                    gpwd_tab_data(i).ppf_cust_id,
                    gpwd_tab_data(i).ppf_guard_id,
                    gpwd_tab_data(i).remarks,
                    gpwd_tab_data(i).scheme_code,
                    gpwd_tab_data(i).tran_date,
                    gpwd_tab_data(i).tran_mode,
                    gpwd_tab_data(i).tran_type,
                    gpwd_tab_data(i).value_date,
                    gpwd_tab_data(i).verified_by,
                    gpwd_tab_data(i).verified_date,
                    gpwd_tab_data(i).verified_status,
                    gpwd_tab_data(i).wdl_rule,
                    gpwd_tab_data(i).wdl_srl_num,
                    gpwd_tab_data(i).wdl_type,
                    gpwd_tab_data(i).wth_rule_1,
                    gpwd_tab_data(i).wth_rule_2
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

                    log_mig_ppf_error(gpwd_tab_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_withdrawal_details')
                    ;
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_withdrawal_details', v_records_count, 'COMPLETED');
        gpwd_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpwd_cur;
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
END msp_gbm_ppf_withdrawal_details;
