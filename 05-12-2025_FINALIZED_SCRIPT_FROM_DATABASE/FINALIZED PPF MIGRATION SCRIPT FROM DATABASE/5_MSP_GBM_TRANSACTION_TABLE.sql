create or replace PROCEDURE         msp_gbm_transaction_table (
    msg_out OUT VARCHAR2
) AS

    TYPE gtt_ref_cur IS REF CURSOR;
    gtt_cur           gtt_ref_cur;
    l_batch_size      CONSTANT PLS_INTEGER := 500;
    TYPE tran_table_rec IS RECORD (
        acct_num                    gbm_transaction_table.acct_num%TYPE,
        amt                         gbm_transaction_table.amt%TYPE,
        bank_level_code             gbm_transaction_table.bank_level_code%TYPE,
        challan_status              gbm_transaction_table.challan_status%TYPE,
        channel_type                gbm_transaction_table.channel_type%TYPE,
        created_by                  gbm_transaction_table.created_by%TYPE,
        created_date                gbm_transaction_table.created_date%TYPE,
        exception_type              gbm_transaction_table.exception_type%TYPE,
        finacle_part_tran_srl_num   gbm_transaction_table.finacle_part_tran_srl_num%TYPE,
        finacle_tran_id             gbm_transaction_table.finacle_tran_id%TYPE,
        gbm_tran_id                 gbm_transaction_table.gbm_tran_id%TYPE,
        gbm_tran_ref_id             gbm_transaction_table.gbm_tran_ref_id%TYPE,
        inter_sol_id                gbm_transaction_table.inter_sol_id%TYPE,
        is_deleted                  gbm_transaction_table.is_deleted%TYPE,
        last_mod_by                 gbm_transaction_table.last_mod_by%TYPE,
        last_mod_date               gbm_transaction_table.last_mod_date%TYPE,
        navigation_flg              gbm_transaction_table.navigation_flg%TYPE,
        part_tran_num               gbm_transaction_table.part_tran_num%TYPE,
        remarks                     gbm_transaction_table.remarks%TYPE,
        revised_amt                 gbm_transaction_table.revised_amt%TYPE,
        schm_acc_num                gbm_transaction_table.schm_acc_num%TYPE,
        schm_type                   gbm_transaction_table.schm_type%TYPE,
        sch_code                    gbm_transaction_table.sch_code%TYPE,
        sch_sub_code                gbm_transaction_table.sch_sub_code%TYPE,
        screen_tran_code            gbm_transaction_table.screen_tran_code%TYPE,
        set_num                     gbm_transaction_table.set_num%TYPE,
        sol_id                      gbm_transaction_table.sol_id%TYPE,
        tran_date                   gbm_transaction_table.tran_date%TYPE,
        tran_leg                    gbm_transaction_table.tran_leg%TYPE,
        tran_mode                   gbm_transaction_table.tran_mode%TYPE,
        tran_posted_date            gbm_transaction_table.tran_posted_date%TYPE,
        tran_time                   gbm_transaction_table.tran_time%TYPE,
        tran_type                   gbm_transaction_table.tran_type%TYPE,
        verified_status             gbm_transaction_table.verified_status%TYPE
    );
    TYPE tran_table_tab IS
        TABLE OF tran_table_rec INDEX BY PLS_INTEGER;
    tran_table_data   tran_table_tab;
    v_schm_acc_num    gbm_transaction_table.schm_acc_num%TYPE;
    v_batch_no        NUMBER := 0;
    v_records_count   NUMBER;
    v_idx             NUMBER;
    v_code            NUMBER;
    v_msg             VARCHAR2(2000);
BEGIN
    OPEN gtt_cur FOR SELECT
                         nvl(acct_num, 'GBM_MIG'),
                         nvl(amt, 0),
                         bank_level_code,
                         challan_status,
                         NULL channel_type,
                         nvl(created_by, 'GBM_MIG'),
                         to_date(created_date, 'DD/MM/RRRR'),
                         NULL exception_type,
                         substr(finacle_part_tran_srl_num, 1, 4),
                         substr(finacle_tran_id, 1, 9),
                         nvl(substr(gbm_tran_id, 1, 50), 'GBM_MIG'),
                         nvl(substr(gbm_tran_ref_id, 1, 40), 'GBM_MIG'),
                         substr(inter_sol_id, 1, 8),
                         is_deleted,
                         substr(last_mod_by, 1, 100),
                         to_date(last_mod_date, 'DD/MM/RRRR'),
                         navigation_flg,
                         nvl(substr(part_tran_num, 1, 4), 0),
                         substr(remarks, 1, 200),
                         NULL revised_amt,
                         NULL schm_acc_num,
                         NULL schm_type,
                         '009' sch_code,
                         '0900' sch_sub_code,
                         NULL screen_tran_code,
                         substr(set_num, 1, 6),
                         substr(sol_id, 1, 8),
                         to_date(tran_date, 'DD/MM/RRRR'),
                         substr(tran_leg, 0, 1),
                         substr(tran_mode, 1, 2),
                         to_date(tran_posted_date, 'DD/MM/RRRR'),
                                                      --SUBSTR (TO_TIMESTAMP (tran_date), 1, 6)
                         NULL tran_time,
                         nvl(substr(tran_type, 1, 2), 'NA'),
                         substr(verified_status, 0, 1)
                     FROM
                         mig_gbm_transaction_table
                     WHERE
                         sch_code = '0311';

    LOOP
        FETCH gtt_cur BULK COLLECT INTO tran_table_data LIMIT l_batch_size;
        EXIT WHEN tran_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := tran_table_data.count;
        FOR i IN 1..tran_table_data.count LOOP BEGIN
            SELECT
                ppf_acct_num
            INTO v_schm_acc_num
            FROM
                mig_gbm_ppf_transaction_details
            WHERE
                gbm_tran_ref_id = tran_table_data(i).gbm_tran_ref_id
                AND ROWNUM = 1;

            tran_table_data(i).schm_acc_num := v_schm_acc_num;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || nvl(tran_table_data(i).schm_acc_num, '<NULL>')
                         || ' - '
                         || sqlerrm
                         || ' error at line : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(tran_table_data(i).schm_acc_num, '<NULL>'), v_msg, i, v_batch_no, 'msp_gpcm_lookup');

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..tran_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_transaction_table (
                    acct_num,
                    amt,
                    bank_level_code,
                    challan_status,
                    channel_type,
                    created_by,
                    created_date,
                    exception_type,
                    finacle_part_tran_srl_num,
                    finacle_tran_id,
                    gbm_tran_id,
                    gbm_tran_ref_id,
                    inter_sol_id,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    navigation_flg,
                    part_tran_num,
                    remarks,
                    revised_amt,
                    schm_acc_num,
                    schm_type,
                    sch_code,
                    sch_sub_code,
                    screen_tran_code,
                    set_num,
                    sol_id,
                    tran_date,
                    tran_leg,
                    tran_mode,
                    tran_posted_date,
                    tran_time,
                    tran_type,
                    verified_status
                ) VALUES (
                    tran_table_data(i).acct_num,
                    tran_table_data(i).amt,
                    tran_table_data(i).bank_level_code,
                    tran_table_data(i).challan_status,
                    tran_table_data(i).channel_type,
                    tran_table_data(i).created_by,
                    tran_table_data(i).created_date,
                    tran_table_data(i).exception_type,
                    tran_table_data(i).finacle_part_tran_srl_num,
                    tran_table_data(i).finacle_tran_id,
                    tran_table_data(i).gbm_tran_id,
                    tran_table_data(i).gbm_tran_ref_id,
                    tran_table_data(i).inter_sol_id,
                    tran_table_data(i).is_deleted,
                    tran_table_data(i).last_mod_by,
                    tran_table_data(i).last_mod_date,
                    tran_table_data(i).navigation_flg,
                    tran_table_data(i).part_tran_num,
                    tran_table_data(i).remarks,
                    tran_table_data(i).revised_amt,
                    tran_table_data(i).schm_acc_num,
                    tran_table_data(i).schm_type,
                    tran_table_data(i).sch_code,
                    tran_table_data(i).sch_sub_code,
                    tran_table_data(i).screen_tran_code,
                    tran_table_data(i).set_num,
                    tran_table_data(i).sol_id,
                    tran_table_data(i).tran_date,
                    tran_table_data(i).tran_leg,
                    tran_table_data(i).tran_mode,
                    tran_table_data(i).tran_posted_date,
                    tran_table_data(i).tran_time,
                    tran_table_data(i).tran_type,
                    tran_table_data(i).verified_status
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
                    log_mig_ppf_error(tran_table_data(v_idx).schm_acc_num, v_msg, v_idx, v_batch_no, 'gbm_transaction_table');
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        tran_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gtt_cur;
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
END msp_gbm_transaction_table;
