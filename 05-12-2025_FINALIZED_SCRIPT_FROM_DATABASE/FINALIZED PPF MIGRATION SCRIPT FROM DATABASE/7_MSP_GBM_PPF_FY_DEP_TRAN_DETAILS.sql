CREATE OR REPLACE PROCEDURE msp_gbm_ppf_fy_dep_tran_details (
    msg_out OUT VARCHAR2
) AS

    TYPE gpfdtd_ref_cur IS REF CURSOR;
    gpfdtd_cur           gpfdtd_ref_cur;
    l_batch_size         CONSTANT PLS_INTEGER := 500;
    TYPE gpfdtd_table_rec IS RECORD (
        fin_year_end          gbm_ppf_fy_dep_tran_details.fin_year_end%TYPE,
        fin_year_end_date     gbm_ppf_fy_dep_tran_details.fin_year_end_date%TYPE,
        fin_year_start        gbm_ppf_fy_dep_tran_details.fin_year_start%TYPE,
        fin_year_start_date   gbm_ppf_fy_dep_tran_details.fin_year_start_date%TYPE,
        no_of_deposits        gbm_ppf_fy_dep_tran_details.no_of_deposits%TYPE,
        ppf_acct_num          gbm_ppf_fy_dep_tran_details.ppf_acct_num%TYPE,
        ppf_cust_id           gbm_ppf_fy_dep_tran_details.ppf_cust_id%TYPE,
        ppf_guard_id          gbm_ppf_fy_dep_tran_details.ppf_guard_id%TYPE,
        tot_deposit_amount    gbm_ppf_fy_dep_tran_details.tot_deposit_amount%TYPE
    );
    TYPE gpfdtd_table_tab IS
        TABLE OF gpfdtd_table_rec INDEX BY PLS_INTEGER;
    gpfdtd_table_data    gpfdtd_table_tab;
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
    OPEN gpfdtd_cur FOR SELECT
                            fin_year_end,
                            '31/03/'
                            || ''
                            || fin_year_end fin_year_end_date,
                            fin_year_start,
                            '01/04/'
                            || ''
                            || fin_year_start fin_year_start_date,
                            COUNT(*) no_of_deposits,
                            ppf_acct_num,
                            NULL ppf_cust_id,
                            NULL ppf_guard_id,
                            nvl(SUM(tran_amount), 0) tot_deposit_amount
                        FROM
                            mig_gbm_ppf_transaction_details
                        WHERE
                            tran_type = 'D'
                        GROUP BY
                            ppf_acct_num,
                            fin_year_start,
                            fin_year_end;

   --mig_gbm_reversal_tran_details

    LOOP
        FETCH gpfdtd_cur BULK COLLECT INTO gpfdtd_table_data LIMIT l_batch_size;
        EXIT WHEN gpfdtd_table_data.count = 0;
        v_batch_no := v_batch_no + 1;
        v_records_count := gpfdtd_table_data.count;
        FOR i IN 1..gpfdtd_table_data.count LOOP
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
                    ppf_acct_num = gpfdtd_table_data(i).ppf_acct_num
                    AND ROWNUM = 1;

            EXCEPTION
                WHEN no_data_found THEN
                    v_ppf_cust_id := NULL;
                    v_ppf_guard_id := NULL;
            END;

            gpfdtd_table_data(i).ppf_cust_id := v_ppf_cust_id;
            gpfdtd_table_data(i).ppf_guard_id := v_ppf_guard_id;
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
            FORALL i IN 1..gpfdtd_table_data.count SAVE EXCEPTIONS
                INSERT INTO miggbm2.gbm_ppf_fy_dep_tran_details (
                    fin_year_end,
                    fin_year_end_date,
                    fin_year_start,
                    fin_year_start_date,
                    no_of_deposits,
                    ppf_acct_num,
                    ppf_cust_id,
                    ppf_guard_id,
                    tot_deposit_amount
                ) VALUES (
                    gpfdtd_table_data(i).fin_year_end,
                    gpfdtd_table_data(i).fin_year_end_date,
                    gpfdtd_table_data(i).fin_year_start,
                    gpfdtd_table_data(i).fin_year_start_date,
                    gpfdtd_table_data(i).no_of_deposits,
                    gpfdtd_table_data(i).ppf_acct_num,
                    gpfdtd_table_data(i).ppf_cust_id,
                    gpfdtd_table_data(i).ppf_guard_id,
                    gpfdtd_table_data(i).tot_deposit_amount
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
                    log_mig_ppf_error(gpfdtd_table_data(v_idx).ppf_acct_num, v_msg, v_idx, v_batch_no, 'gbm_ppf_fy_dep_tran_details'
                    );
                END;
                END LOOP;

        END;

      /*log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_acct_maintenance',
                         v_records_count,
                         'COMPLETED'
                        );*/

        gpfdtd_table_data.DELETE;
        COMMIT;
    END LOOP;

    CLOSE gpfdtd_cur;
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
END msp_gbm_ppf_fy_dep_tran_details;