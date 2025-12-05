INSERT INTO miggbm2.gbm_ppf_scroll_master (
    is_deleted,
    level_id,
    sch_code,
    scroll_code,
    scroll_desc,
    scroll_name
)
    ( SELECT
        is_deleted,
        level_code,
        '0900',
        scroll_code,
        scroll_desc,
        scroll_name
    FROM
        miggbm2.mig_gbm_scroll_master
    WHERE
        sch_code = '0311'
    );