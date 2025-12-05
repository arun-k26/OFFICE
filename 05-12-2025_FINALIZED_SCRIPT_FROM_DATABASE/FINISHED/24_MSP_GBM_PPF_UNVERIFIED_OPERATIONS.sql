CREATE OR REPLACE PROCEDURE miggbm2.msp_gbm_ppf_unverified_operations (
    msg_out OUT VARCHAR2
) AS

    TYPE unveri_ref_cur IS REF CURSOR;
    unveri_cur        unveri_ref_cur;
    l_batch_size      CONSTANT PLS_INTEGER := 100;
    TYPE unveri_rec IS RECORD (
        entered_date        gbm_unverified_operations.entered_date%TYPE,
        id                  gbm_unverified_operations.id%TYPE,
        is_tran_financial   gbm_unverified_operations.is_tran_financial%TYPE,
        operation           gbm_unverified_operations.operation%TYPE,
        operation_id        gbm_unverified_operations.operation_id%TYPE,
        sch_code            gbm_unverified_operations.sch_code%TYPE,
        sol_id              gbm_unverified_operations.sol_id%TYPE,
        verified_status     gbm_unverified_operations.verified_status%TYPE
    );
    TYPE unveri_tab IS
        TABLE OF unveri_rec INDEX BY PLS_INTEGER;
    unveri_tab_data   unveri_tab;
    v_batch_no        NUMBER := 0;
    v_records_count   NUMBER;
    v_idx             NUMBER;
    v_code            NUMBER;
    v_msg             VARCHAR2(2000);
BEGIN
    OPEN unveri_cur FOR SELECT
                            to_date(entered_date, 'DD/MM/RRRR') entered_date,
                            NULL id,
                            is_tran_financial   is_tran_financial,
                            operation           operation,
                            operation_id        operation_id,
                            '0900' sch_code,
                            sol_id              sol_id,
                            verified_status     verified_status
                        FROM
                            miggbm2.mig_gbm_unverified_operations
                        WHERE
                            sch_code = '0311'
                        ORDER BY
                            operation_id;

    LOOP
        FETCH unveri_cur BULK COLLECT INTO unveri_tab_data LIMIT l_batch_size;
        EXIT WHEN unveri_tab_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := unveri_tab_data.count;
        FOR i IN 1..unveri_tab_data.count LOOP BEGIN
            unveri_tab_data(i).id := seq_gbm_unv_op_id_gen.nextval;
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := 'Lookup error for acct '
                         || nvl(unveri_tab_data(i).operation_id, '<NULL>')
                         || ' - '
                         || sqlerrm
                         || ' error at line : '
                         || dbms_utility.format_error_backtrace;

                log_mig_ppf_error(nvl(unveri_tab_data(i).operation_id, '<NULL>'), v_msg, i, v_batch_no, 'msp_gpcm_lookup');

        END;
        END LOOP;

        BEGIN
            FORALL i IN 1..unveri_tab_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_unverified_operations (
                    entered_date,
                    id,
                    is_tran_financial,
                    operation,
                    operation_id,
                    sch_code,
                    sol_id,
                    verified_status
                ) VALUES (
                    unveri_tab_data(i).entered_date,
                    unveri_tab_data(i).id,
                    unveri_tab_data(i).is_tran_financial,
                    unveri_tab_data(i).operation,
                    unveri_tab_data(i).operation_id,
                    unveri_tab_data(i).sch_code,
                    unveri_tab_data(i).sol_id,
                    unveri_tab_data(i).verified_status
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
                    log_mig_ppf_error(unveri_tab_data(v_idx).operation_id, v_msg, v_idx, v_batch_no, 'GBM_UNVERIFIED_OPERATIONS')
                    ;
                END;
                END LOOP;

        END;

        log_mig_ppf_batch(v_batch_no, 'GBM_UNVERIFIED_OPERATIONS', v_records_count, 'COMPLETED');
        unveri_tab_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE unveri_cur;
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
END msp_gbm_ppf_unverified_operations;
/