DECLARE
    v_seq NUMBER;
BEGIN
    SELECT
        seq_ppf_loan_scheme_details.NEXTVAL
    INTO v_seq
    FROM
        dual;

    INSERT INTO gbm_ppf_loan_scheme_details (
        audit_cre_flg,
        created_by,
        created_date,
        eff_from_date,
        eff_to_date,
        id,
        is_active,
        is_deleted,
        is_ppf_lc_ln_rec_acct_cent,
        is_ppf_ln_disb_acct_cent,
        is_ppf_ln_rec_acct_cent,
        last_mod_by,
        last_mod_date,
        lnint_calc_freq,
        lnint_penal_rate_code,
        lnint_rate_code,
        ln_eligible_after,
        ln_eligible_percent,
        ln_eligible_period,
        ln_eligible_till,
        ln_interest_repay_prd,
        ln_principal_repay_prd,
        no_of_loan_in_year,
        ppf_lc_ln_rec_acct,
        ppf_ln_disb_acct,
        ppf_ln_rec_acct,
        sch_code,
        srl_num,
        type_of_loanint_calc,
        verified_by,
        verified_date,
        verified_status,
        version_no
    )
        ( SELECT
            '1',
            created_by,
            to_date(created_date, 'DD/MM/RRRR'),
            to_date(eff_from_date, 'DD/MM/RRRR'),
            to_date(eff_to_date, 'DD/MM/RRRR'),
            v_seq,
            is_active,
            'N',
            'N',
            'N',
            'N',
            last_mod_by,
            to_date(last_mod_date, 'DD/MM/RRRR'),
            'PM003',
            'LPINT',
            'LNINT',
            '12',
            '25',
            '12',
            (
                SELECT
                    param_value
                FROM
                    miggbm2.mig_gbm_scheme_parameter_table
                WHERE
                    is_active = 'Y'
                    AND sch_code = '0311'
                    AND param_name LIKE 'LN_LOAN_NOT_ELIGIBLE_AFTER%'
            ) AS ln_eligible_till,
            (
                SELECT
                    param_value
                FROM
                    miggbm2.mig_gbm_scheme_parameter_table
                WHERE
                    is_active = 'Y'
                    AND sch_code = '0311'
                    AND param_name LIKE 'LN_INT_PAYMENT_INSTALLMENTS%'
            ) AS ln_interest_repay_prd,
            (
                SELECT
                    param_value
                FROM
                    miggbm2.mig_gbm_scheme_parameter_table
                WHERE
                    is_active = 'Y'
                    AND sch_code = '0311'
                    AND param_name LIKE 'LN_INSTALMENT_PERIOD%'
            ) AS ln_principal_repay_prd,
            '1',
            '1',
            '1',
            '1',
            '0900',
            v_seq,
            'C',
            verified_by,
            verified_date,
            nvl(is_verified, 'Y'),
            '00001'
        FROM
            miggbm2.mig_gbm_scheme_parameter_table
        WHERE
            is_active = 'Y'
            AND sch_code = '0311'
            AND param_name LIKE 'LN%'
            AND ROWNUM = 1
        );

END;