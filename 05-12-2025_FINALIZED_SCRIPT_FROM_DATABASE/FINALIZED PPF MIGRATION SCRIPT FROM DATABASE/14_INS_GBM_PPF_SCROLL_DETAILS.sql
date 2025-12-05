INSERT INTO miggbm2.gbm_ppf_scroll_details (
    branch_id,
    fin_year,
    id,
    level_id,
    remarks,
    sch_code,
    scroll_code,
    scroll_date
--        scroll_srl_num
--        start_srl_num
)
    ( SELECT
        sol_id,
        fin_year,
        seq_gbm_instrument_details_id.NEXTVAL,
        level_code,
        remarks,
        '0911' sch_code,
        scroll_code,
        to_date(scroll_date, 'DD/MM/RRRR')
--    scroll_srl_num
--    start_srl_num 
    FROM
        miggbm2.mig_gbm_scroll_details
    WHERE
        sch_code = '0311'
    );