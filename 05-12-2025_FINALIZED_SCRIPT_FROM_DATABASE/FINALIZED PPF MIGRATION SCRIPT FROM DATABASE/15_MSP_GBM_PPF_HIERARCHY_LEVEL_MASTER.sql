CREATE OR REPLACE PROCEDURE msp_gbm_ppf_hierarchy_level_master (
    msg_out OUT VARCHAR2
) AS

    TYPE hierar_lvl_mas_ref_cur IS REF CURSOR;
    hierar_lvl_mas_cur        hierar_lvl_mas_ref_cur;
    l_batch_size              CONSTANT PLS_INTEGER := 500;
    TYPE hierar_lvl_mas_rec IS RECORD (
        audit_cre_flg      gbm_ppf_hierarchy_level_master.audit_cre_flg%TYPE,
        branch_id          gbm_ppf_hierarchy_level_master.branch_id%TYPE,
        created_by         gbm_ppf_hierarchy_level_master.created_by%TYPE,
        created_date       gbm_ppf_hierarchy_level_master.created_date%TYPE,
        id                 gbm_ppf_hierarchy_level_master.id%TYPE,
        is_active          gbm_ppf_hierarchy_level_master.is_active%TYPE,
        is_deleted         gbm_ppf_hierarchy_level_master.is_deleted%TYPE,
        last_mod_by        gbm_ppf_hierarchy_level_master.last_mod_by%TYPE,
        last_mod_date      gbm_ppf_hierarchy_level_master.last_mod_date%TYPE,
        level_id           gbm_ppf_hierarchy_level_master.level_id%TYPE,
        parent_branch_id   gbm_ppf_hierarchy_level_master.parent_branch_id%TYPE,
        parent_level_id    gbm_ppf_hierarchy_level_master.parent_level_id%TYPE,
        sch_code           gbm_ppf_hierarchy_level_master.sch_code%TYPE,
        verified_by        gbm_ppf_hierarchy_level_master.verified_by%TYPE,
        verified_date      gbm_ppf_hierarchy_level_master.verified_date%TYPE,
        verified_status    gbm_ppf_hierarchy_level_master.verified_status%TYPE
    );
    TYPE hierar_lvl_mas_tab IS
        TABLE OF hierar_lvl_mas_rec INDEX BY PLS_INTEGER;
    hierar_lvl_mas_tab_data   hierar_lvl_mas_tab;
    v_batch_no                NUMBER := 0;
    v_records_count           NUMBER;
    v_idx                     NUMBER;
    v_code                    NUMBER;
    v_msg                     VARCHAR2(2000);
BEGIN
    OPEN hierar_lvl_mas_cur FOR SELECT
                                    1 audit_cre_flg,
                                    sol_id            branch_id,
                                    created_by        created_by,
                                    to_date(created_date, 'DD/MM/RRRR') created_date,
                                    NULL id,
                                    'Y' is_active,
                                    is_deleted        is_deleted,
                                    last_mod_by       last_mod_by,
                                    to_date(last_mod_date, 'DD/MM/RRRR') last_mod_date,
                                    bank_level_code   level_id,
                                    parent_sol_id     parent_branch_id,
                                    NULL parent_level_id,
                                    '0900' sch_code,
                                    last_mod_by       verified_by,
                                    last_mod_date     verified_date,
                                    'Y' verified_status
                                FROM
                                    miggbm2.mig_gbm_hierarchy_master
                                WHERE
                                    sch_code = '0311';

    LOOP
        FETCH hierar_lvl_mas_cur BULK COLLECT INTO hierar_lvl_mas_tab_data LIMIT l_batch_size;
        EXIT WHEN hierar_lvl_mas_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := hierar_lvl_mas_tab_data.count;
        FOR i IN 1..hierar_lvl_mas_tab_data.count LOOP BEGIN
            hierar_lvl_mas_tab_data(i).id := seq_gbm_ppf_hie_level_mst.nextval;
            IF hierar_lvl_mas_tab_data(i).level_id = '0010' THEN
                hierar_lvl_mas_tab_data(i).level_id := '0010';
                hierar_lvl_mas_tab_data(i).parent_level_id := '0010';
            END IF;

        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || ' - '
                         || sqlerrm
                         || ' Error Line no : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(hierar_lvl_mas_tab_data(i).branch_id, '<NULL>'), v_msg, i, v_batch_no, 'gbm_ppf_hierarchy_level_master'
                );

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..hierar_lvl_mas_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_hierarchy_level_master (
                    audit_cre_flg,
                    branch_id,
                    created_by,
                    created_date,
                    id,
                    is_active,
                    is_deleted,
                    last_mod_by,
                    last_mod_date,
                    level_id,
                    parent_branch_id,
                    parent_level_id,
                    sch_code,
                    verified_by,
                    verified_date,
                    verified_status
                ) VALUES (
                    hierar_lvl_mas_tab_data(i).audit_cre_flg,
                    hierar_lvl_mas_tab_data(i).branch_id,
                    hierar_lvl_mas_tab_data(i).created_by,
                    hierar_lvl_mas_tab_data(i).created_date,
                    hierar_lvl_mas_tab_data(i).id,
                    hierar_lvl_mas_tab_data(i).is_active,
                    hierar_lvl_mas_tab_data(i).is_deleted,
                    hierar_lvl_mas_tab_data(i).last_mod_by,
                    hierar_lvl_mas_tab_data(i).last_mod_date,
                    hierar_lvl_mas_tab_data(i).level_id,
                    hierar_lvl_mas_tab_data(i).parent_branch_id,
                    hierar_lvl_mas_tab_data(i).parent_level_id,
                    hierar_lvl_mas_tab_data(i).sch_code,
                    hierar_lvl_mas_tab_data(i).verified_by,
                    hierar_lvl_mas_tab_data(i).verified_date,
                    hierar_lvl_mas_tab_data(i).verified_status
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

                    log_mig_ppf_error(hierar_lvl_mas_tab_data(v_idx).branch_id, v_msg, v_idx, v_batch_no, 'gbm_ppf_hierarchy_level_master'
                    );
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'gbm_ppf_hierarchy_level_master', v_records_count, 'COMPLETED');
        hierar_lvl_mas_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE hierar_lvl_mas_cur;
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
END msp_gbm_ppf_hierarchy_level_master;