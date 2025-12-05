create or replace PROCEDURE         msp_gbm_ppf_customer_master (
   msg_out   OUT   VARCHAR2
)
AS
   TYPE gpah_ref_cur IS REF CURSOR;

   gpah_cur                gpah_ref_cur;
   l_batch_size   CONSTANT PLS_INTEGER                                 := 500;

   TYPE ppf_holder_rec IS RECORD (
      gbm_ppf_acct_num                gbm_ppf_acct_maintenance.ppf_acct_num%TYPE,
      aadhaar_applied_date            gbm_ppf_customer_master.aadhaar_applied_date%TYPE,
      aadhaar_enr_num                 gbm_ppf_customer_master.aadhaar_enr_num%TYPE,
      acct_branch_id                  gbm_ppf_customer_master.acct_branch_id%TYPE,
      application_date                gbm_ppf_customer_master.application_date%TYPE,
      auditable                       gbm_ppf_customer_master.auditable%TYPE,
      cbs_cust_id                     gbm_ppf_customer_master.cbs_cust_id%TYPE,
      created_by                      gbm_ppf_customer_master.created_by%TYPE,
      created_date                    gbm_ppf_customer_master.created_date%TYPE,
      created_sol_id                  gbm_ppf_customer_master.created_sol_id%TYPE,
      date_becoming_foreign_citizen   gbm_ppf_customer_master.date_becoming_foreign_citizen%TYPE,
      date_becoming_nri               gbm_ppf_customer_master.date_becoming_nri%TYPE,
      date_of_nri                     gbm_ppf_customer_master.date_of_nri%TYPE,
      death_cert_receive              gbm_ppf_customer_master.death_cert_receive%TYPE,
      docs_obtained_yesno             gbm_ppf_customer_master.docs_obtained_yesno%TYPE,
      form_60_submit_yesno            gbm_ppf_customer_master.form_60_submit_yesno%TYPE,
      freezed_date                    gbm_ppf_customer_master.freezed_date%TYPE,
      gbm_reference_id                gbm_ppf_customer_master.gbm_reference_id%TYPE,
      guard_id                        gbm_ppf_customer_master.guard_id%TYPE,
      hldr_aadhaar_no                 gbm_ppf_customer_master.hldr_aadhaar_no%TYPE,
      hldr_address1                   gbm_ppf_customer_master.hldr_address1%TYPE,
      hldr_address2                   gbm_ppf_customer_master.hldr_address2%TYPE,
      hldr_address3                   gbm_ppf_customer_master.hldr_address3%TYPE,
      hldr_city                       gbm_ppf_customer_master.hldr_city%TYPE,
      hldr_date_of_birth              gbm_ppf_customer_master.hldr_date_of_birth%TYPE,
      hldr_date_of_death              gbm_ppf_customer_master.hldr_date_of_death%TYPE,
      hldr_email                      gbm_ppf_customer_master.hldr_email%TYPE,
      hldr_first_name                 gbm_ppf_customer_master.hldr_first_name%TYPE,
      hldr_last_name                  gbm_ppf_customer_master.hldr_last_name%TYPE,
      hldr_middle_name                gbm_ppf_customer_master.hldr_middle_name%TYPE,
      hldr_num                        gbm_ppf_customer_master.hldr_num%TYPE,
      hldr_open_date                  gbm_ppf_customer_master.hldr_open_date%TYPE,
      hldr_oper_acct_number           gbm_ppf_customer_master.hldr_oper_acct_number%TYPE,
      hldr_pan_num                    gbm_ppf_customer_master.hldr_pan_num%TYPE,
      hldr_phone_number               gbm_ppf_customer_master.hldr_phone_number%TYPE,
      hldr_pincode                    gbm_ppf_customer_master.hldr_pincode%TYPE,
      hldr_state                      gbm_ppf_customer_master.hldr_state%TYPE,
      hldr_status                     gbm_ppf_customer_master.hldr_status%TYPE,
      hldr_type                       gbm_ppf_customer_master.hldr_type%TYPE,
      hub_dad_mom_name                gbm_ppf_customer_master.hub_dad_mom_name%TYPE,
      ID                              gbm_ppf_customer_master.ID%TYPE,
      is_cus_forgn_citizenship_hldr   gbm_ppf_customer_master.is_cus_forgn_citizenship_hldr%TYPE,
      is_deleted                      gbm_ppf_customer_master.is_deleted%TYPE,
      is_exist_guardian               gbm_ppf_customer_master.is_exist_guardian%TYPE,
      is_freeze_status                gbm_ppf_customer_master.is_freeze_status%TYPE,
      is_nri                          gbm_ppf_customer_master.is_nri%TYPE,
      last_mod_by                     gbm_ppf_customer_master.last_mod_by%TYPE,
      last_mod_date                   gbm_ppf_customer_master.last_mod_date%TYPE,
      major_cert_obtained             gbm_ppf_customer_master.major_cert_obtained%TYPE,
      major_cert_sub_date             gbm_ppf_customer_master.major_cert_sub_date%TYPE,
      pan_ack_num                     gbm_ppf_customer_master.pan_ack_num%TYPE,
      pan_applied_date                gbm_ppf_customer_master.pan_applied_date%TYPE,
      ppf_cust_id                     gbm_ppf_customer_master.ppf_cust_id%TYPE,
      ppf_guard_id                    gbm_ppf_customer_master.ppf_guard_id%TYPE,
      remarks                         gbm_ppf_customer_master.remarks%TYPE,
      scheme_code                     gbm_ppf_customer_master.scheme_code%TYPE,
      verified_by                     gbm_ppf_customer_master.verified_by%TYPE,
      verified_date                   gbm_ppf_customer_master.verified_date%TYPE,
      verified_status                 gbm_ppf_customer_master.verified_status%TYPE
   );

   TYPE ppf_holder_tab IS TABLE OF ppf_holder_rec
      INDEX BY PLS_INTEGER;

   ppf_holder_data         ppf_holder_tab;

   TYPE ppf_kyc_rec IS RECORD (
      ID                gbm_ppf_customer_kyc_master.ID%TYPE,
      ppf_guard_id      gbm_ppf_customer_kyc_master.ppf_guard_id%TYPE,
      ppf_cust_id       gbm_ppf_customer_kyc_master.ppf_cust_id%TYPE,
      hldr_num          gbm_ppf_customer_kyc_master.hldr_num%TYPE,
      kyc_doc_id        gbm_ppf_customer_kyc_master.kyc_doc_id%TYPE,
      other_kyc         gbm_ppf_customer_kyc_master.other_kyc%TYPE,
      created_by        gbm_ppf_customer_kyc_master.created_by%TYPE,
      created_date      gbm_ppf_customer_kyc_master.created_date%TYPE,
      last_mod_by       gbm_ppf_customer_kyc_master.last_mod_by%TYPE,
      last_mod_date     gbm_ppf_customer_kyc_master.last_mod_date%TYPE,
      verified_by       gbm_ppf_customer_kyc_master.verified_by%TYPE,
      verified_date     gbm_ppf_customer_kyc_master.verified_date%TYPE,
      verified_status   gbm_ppf_customer_kyc_master.verified_status%TYPE,
      is_deleted        gbm_ppf_customer_kyc_master.is_deleted%TYPE,
      auditable         gbm_ppf_customer_kyc_master.auditable%TYPE
   );

   TYPE ppf_kyc_tab IS TABLE OF ppf_kyc_rec
      INDEX BY PLS_INTEGER;

   ppf_kyc_data            ppf_kyc_tab;
   v_batch_no              NUMBER                                         := 0;
   v_records_count         NUMBER;
   v_idx                   NUMBER;
   v_code                  NUMBER;
   v_msg                   VARCHAR2 (2000);
   count_l                 NUMBER;
   v_gbm_tran_ref_id       mig_gbm_ppf_transaction_details.gbm_tran_ref_id%TYPE;
   v_is_minor              mig_gbm_ppf_acct_holder.is_minor%TYPE;
   v_acct_status           mig_gbm_ppf_acct_holder.acct_status%TYPE;
   v_is_nri                mig_gbm_ppf_acct_holder.is_nri%TYPE;
   v_pan_applied_date      mig_gbm_ppf_acct_holder.pan_applied_date%TYPE;
   v_cert_received         mig_gbm_ppf_acct_preclosure.cert_received%TYPE;
   v_preclosure_date       mig_gbm_ppf_acct_preclosure.preclosure_date%TYPE;
   v_reason_preclosure     mig_gbm_ppf_acct_preclosure.reason_preclosure%TYPE;
   v_ppf_guard_id          gbm_ppf_customer_master.ppf_guard_id%TYPE;
   v_guard_id              gbm_ppf_customer_master.guard_id%TYPE;
   v_ppf_cust_id           gbm_ppf_customer_master.ppf_cust_id%TYPE;
BEGIN
   OPEN gpah_cur FOR
      SELECT   a.ppf_acct_num gbm_ppf_acct_num,
               TO_DATE (aadhar_applied_date, 'DD/MM/RRRR'),
               enrollment_no aadhaar_enr_num, sol_id acct_branch_id,
               TO_DATE (acct_open_date, 'DD/MM/RRRR') application_date,
               '1' auditable, cust_id cbs_cust_id, a.created_by,
               TO_DATE (a.created_date, 'DD/MM/RRRR'), sol_id created_sol_id,
               NULL date_becoming_foreign_citizen, NULL date_becoming_nri,
               NULL date_of_nri,
               TO_DATE (dod, 'DD/MM/RRRR') death_cert_receive,
               NVL (SUBSTR (is_cert_rcvd, 0, 1), 'N') docs_obtained_yesno,
               NULL form_60_submit_yesno,
               TO_DATE (acct_freezed_date, 'DD/MM/RRRR') freezed_date,
               NULL gbm_reference_id,
--    to_number(regexp_substr(b.ppf_guard_id, '\d+')) guard_id,
               NULL guard_id, aadhar_no hldr_aadhaar_no,
               NVL (applicant_address, ' ') hldr_address1,
               NULL hldr_address2, NULL hldr_address3, 'MIG_CITY' hldr_city,
               TO_DATE (dob, 'DD/MM/RRRR') hldr_date_of_birth,
               TO_DATE (dod, 'DD/MM/RRRR') hldr_date_of_death,
               SUBSTR (email_id, 1, 50) hldr_email,
               NVL (SUBSTR (applicant_first_name, 1, 50),
                    ' ') hldr_first_name,
               SUBSTR (applicant_last_name, 1, 50) hldr_last_name,
               SUBSTR (applicant_middle_name, 1, 50) hldr_middle_name,
               '1' hldr_num,
               NVL (TO_DATE (acct_open_date, 'DD/MM/RRRR'),
                    TO_DATE (SYSDATE, 'DD/MM/RRRR')
                   ) hldr_open_date,
               SUBSTR (sb_account, 1, 16) hldr_oper_acct_number,
               SUBSTR (pan_gir_num, 1, 10) hldr_pan_num,
               SUBSTR (phone_num, 1, 20) hldr_phone_number,
               'MIG_PIN' hldr_pincode, 'MIG_S' hldr_state, NULL hldr_status,
               NULL hldr_type, SUBSTR (father_name, 1, 75) hub_dad_mom_name,
               NULL ID, NULL is_cus_forgn_citizenship_hldr,
               NVL (a.is_deleted, 'N'), NULL is_exist_guardian,
               NULL is_freeze_status, is_nri, SUBSTR (a.last_mod_by, 1, 15),
               TO_DATE (a.last_mod_date, 'DD/MM/RRRR'),
               SUBSTR (is_cert_rcvd, 0, 1) major_cert_obtained,
               TO_DATE (cert_rcvd_date, 'DD/MM/RRRR') major_cert_sub_date,
               NULL pan_ack_num, pan_applied_date, NULL ppf_cust_id,
               NULL ppf_guard_id, SUBSTR (a.remarks, 1, 100),
               '0900' scheme_code, SUBSTR (a.last_mod_by, 1, 15) verified_by,
               a.last_mod_date verified_date, NVL (a.verified_status, 'Y')
          FROM mig_gbm_ppf_acct_holder a
--         WHERE a.ppf_acct_num = '00012PPF000000000009'
      ORDER BY a.ppf_acct_num;

   LOOP
      FETCH gpah_cur
      BULK COLLECT INTO ppf_holder_data LIMIT l_batch_size;

      EXIT WHEN ppf_holder_data.COUNT = 0;
      v_batch_no := v_batch_no + 1;
      v_records_count := ppf_holder_data.COUNT;

      --gbm_ppf_customer_master--
      FOR i IN 1 .. ppf_holder_data.COUNT
      LOOP
         BEGIN
            SELECT COUNT (*)
              INTO count_l
              FROM mig_gbm_ppf_acct_holder
             WHERE ppf_acct_num = ppf_holder_data (i).gbm_ppf_acct_num
               AND pan_gir_num = 'FORM60';

            IF count_l > 0
            THEN
               ppf_holder_data (i).form_60_submit_yesno := 'Y';
            ELSE
               ppf_holder_data (i).form_60_submit_yesno := 'N';
            END IF;

            SELECT COALESCE
                          ((SELECT SUBSTR (gbm_tran_ref_id, 1, 20)
                              FROM (SELECT   gbm_tran_ref_id
                                        FROM mig_gbm_ppf_transaction_details
                                       WHERE tran_type = 'D'
                                         AND ppf_acct_num =
                                                ppf_holder_data (i).gbm_ppf_acct_num
                                    ORDER BY tran_date ASC)
                             WHERE ROWNUM = 1),
                           'GBM_MIG'
                          )
              INTO v_gbm_tran_ref_id
              FROM DUAL;

            ppf_holder_data (i).gbm_reference_id := v_gbm_tran_ref_id;

            SELECT is_minor, acct_status, is_nri, pan_applied_date
              INTO v_is_minor, v_acct_status, v_is_nri, v_pan_applied_date
              FROM mig_gbm_ppf_acct_holder
             WHERE ppf_acct_num = ppf_holder_data (i).gbm_ppf_acct_num
               AND ROWNUM = 1;

            SELECT ppf_cust_id,
                   CASE
                      WHEN hldr_type = 'M'
                         THEN ppf_guard_id
                      ELSE NULL
                   END AS guard_id
              INTO v_ppf_cust_id,
                   v_ppf_guard_id
              FROM miggbm2.gbm_ppf_acct_maintenance
             WHERE ppf_acct_num = ppf_holder_data (i).gbm_ppf_acct_num
               AND ROWNUM = 1;

            IF v_is_minor = 'Y'
            THEN
                v_guard_id := TO_NUMBER (REGEXP_SUBSTR (v_ppf_guard_id, '\d+'));
               ppf_holder_data (i).guard_id := v_guard_id;
               ppf_holder_data (i).ppf_guard_id := v_ppf_guard_id;
               ppf_holder_data (i).hldr_type := 'M';
               ppf_holder_data (i).is_exist_guardian := 'Y';
            
            ELSE
               ppf_holder_data (i).hldr_type := 'I';
               ppf_holder_data (i).is_exist_guardian := 'N';
            END IF;

            IF v_acct_status = 'A'
            THEN
               ppf_holder_data (i).hldr_status := 'Y';
            -- ppf_holder_data (i).ppf_acct_status := 'A';
            ELSE
               ppf_holder_data (i).hldr_status := 'N';
            END IF;

            IF v_acct_status = 'F'
            THEN
               ppf_holder_data (i).is_freeze_status := 'Y';
            --ppf_holder_data (i).ppf_acct_status := 'F';
            ELSE
               ppf_holder_data (i).is_freeze_status := 'N';
            END IF;

            /*IF v_acct_status = 'T'
            THEN
               ppf_holder_data (i).ppf_acct_status := 'T';
            END IF;*/

            /*IF v_acct_status = 'I'
            THEN
               ppf_holder_data (i).ppf_acct_status := 'I';
            END IF;*/
            IF v_acct_status = 'X'
            THEN
               SELECT COALESCE
                             ((SELECT gbm_tran_ref_id
                                 FROM mig_gbm_ppf_transaction_details
                                WHERE tran_type = 'C'
                                  AND ppf_acct_num =
                                          ppf_holder_data (i).gbm_ppf_acct_num
                                  AND ROWNUM = 1),
                              'GBM_MIG'
                             ) AS gbm_ref
                 INTO v_gbm_tran_ref_id
                 FROM DUAL;

                --ppf_holder_data (i).closure_tran_ref_id := v_gbm_tran_ref_id;
                --ppf_holder_data (i).is_closed := 'Y';
               -- ppf_holder_data (i).ppf_acct_status := 'C';
               SELECT COUNT (*)
                 INTO count_l
                 FROM mig_gbm_ppf_acct_preclosure
                WHERE ppf_acct_num = ppf_holder_data (i).gbm_ppf_acct_num;

               IF count_l > 0
               THEN
                  SELECT NVL (cert_received, 'N'),
                         TO_DATE (preclosure_date, 'DD/MM/RRRR'),
                         SUBSTR (reason_preclosure, 1, 2)
                    INTO v_cert_received,
                         v_preclosure_date,
                         v_reason_preclosure
                    FROM mig_gbm_ppf_acct_preclosure
                   WHERE ppf_acct_num = ppf_holder_data (i).gbm_ppf_acct_num
                     AND ROWNUM = 1;
               --ppf_holder_data (i).preclose_docs_recd := v_cert_received;
               --ppf_holder_data (i).preclose_docs_recd_date :=
                 --                                         v_preclosure_date;
               --ppf_holder_data (i).reason_preclose := v_reason_preclosure;
               END IF;
            --ELSE
              -- ppf_holder_data (i).is_closed := 'N';
            END IF;

            ppf_holder_data (i).ID := seq_ppf_customer_master.NEXTVAL;

            IF v_is_nri = 'Y'
            THEN
               ppf_holder_data (i).is_cus_forgn_citizenship_hldr := 'Y';
            ELSE
               ppf_holder_data (i).is_cus_forgn_citizenship_hldr := 'N';
            END IF;

            IF v_pan_applied_date IS NOT NULL
            THEN
               ppf_holder_data (i).pan_ack_num := '123456789123450';
            END IF;

            ppf_holder_data (i).ppf_cust_id := v_ppf_cust_id;
         /*SELECT COUNT (*)
           INTO count_l
           FROM mig_gbm_ppf_inet_acct_open
          WHERE ppf_acct_num = ppf_holder_data (i).gbm_ppf_acct_num
            AND ROWNUM = 1;

         IF count_l > 0
         THEN
            ppf_holder_data (i).inet_acct_yesno := 'Y';
         ELSE
            ppf_holder_data (i).inet_acct_yesno := 'N';
         END IF;*/
         EXCEPTION
            WHEN OTHERS
            THEN
               v_msg :=
                     'Lookup error for acct '
                  || NVL (ppf_holder_data (i).gbm_ppf_acct_num, '<NULL>')
                  || ' - '
                  || SQLERRM
                  || ' error at line : '
                  || DBMS_UTILITY.format_error_backtrace;
               log_mig_ppf_error (NVL (ppf_holder_data (i).gbm_ppf_acct_num,
                                       '<NULL>'
                                      ),
                                  v_msg,
                                  i,
                                  v_batch_no,
                                  'msp_gpcm_lookup'
                                 );
         -- Remove wrong field reference cbs_tran_id (not in this record type)
         -- Do nothing else
         END;
      END LOOP;

      BEGIN
         FORALL i IN 1 .. ppf_holder_data.COUNT SAVE EXCEPTIONS
            INSERT INTO gbm_ppf_customer_master
                        (aadhaar_applied_date,
                         aadhaar_enr_num,
                         acct_branch_id,
                         application_date,
                         auditable,
                         cbs_cust_id,
                         created_by,
                         created_date,
                         created_sol_id,
                         date_becoming_foreign_citizen,
                         date_becoming_nri,
                         date_of_nri,
                         death_cert_receive,
                         docs_obtained_yesno,
                         form_60_submit_yesno,
                         freezed_date,
                         gbm_reference_id,
                         guard_id,
                         hldr_aadhaar_no,
                         hldr_address1,
                         hldr_address2,
                         hldr_address3,
                         hldr_city,
                         hldr_date_of_birth,
                         hldr_date_of_death,
                         hldr_email,
                         hldr_first_name,
                         hldr_last_name,
                         hldr_middle_name,
                         hldr_num,
                         hldr_open_date,
                         hldr_oper_acct_number,
                         hldr_pan_num,
                         hldr_phone_number,
                         hldr_pincode,
                         hldr_state,
                         hldr_status,
                         hldr_type,
                         hub_dad_mom_name,
                         ID,
                         is_cus_forgn_citizenship_hldr,
                         is_deleted,
                         is_exist_guardian,
                         is_freeze_status,
                         is_nri,
                         last_mod_by,
                         last_mod_date,
                         major_cert_obtained,
                         major_cert_sub_date,
                         pan_ack_num,
                         pan_applied_date,
                         ppf_cust_id,
                         ppf_guard_id,
                         remarks,
                         scheme_code,
                         verified_by,
                         verified_date,
                         verified_status
                        )
                 VALUES (ppf_holder_data (i).aadhaar_applied_date,
                         ppf_holder_data (i).aadhaar_enr_num,
                         ppf_holder_data (i).acct_branch_id,
                         ppf_holder_data (i).application_date,
                         ppf_holder_data (i).auditable,
                         ppf_holder_data (i).cbs_cust_id,
                         ppf_holder_data (i).created_by,
                         ppf_holder_data (i).created_date,
                         ppf_holder_data (i).created_sol_id,
                         ppf_holder_data (i).date_becoming_foreign_citizen,
                         ppf_holder_data (i).date_becoming_nri,
                         ppf_holder_data (i).date_of_nri,
                         ppf_holder_data (i).death_cert_receive,
                         ppf_holder_data (i).docs_obtained_yesno,
                         ppf_holder_data (i).form_60_submit_yesno,
                         ppf_holder_data (i).freezed_date,
                         ppf_holder_data (i).gbm_reference_id,
                         ppf_holder_data (i).guard_id,
                         ppf_holder_data (i).hldr_aadhaar_no,
                         ppf_holder_data (i).hldr_address1,
                         ppf_holder_data (i).hldr_address2,
                         ppf_holder_data (i).hldr_address3,
                         ppf_holder_data (i).hldr_city,
                         ppf_holder_data (i).hldr_date_of_birth,
                         ppf_holder_data (i).hldr_date_of_death,
                         ppf_holder_data (i).hldr_email,
                         ppf_holder_data (i).hldr_first_name,
                         ppf_holder_data (i).hldr_last_name,
                         ppf_holder_data (i).hldr_middle_name,
                         ppf_holder_data (i).hldr_num,
                         ppf_holder_data (i).hldr_open_date,
                         ppf_holder_data (i).hldr_oper_acct_number,
                         ppf_holder_data (i).hldr_pan_num,
                         ppf_holder_data (i).hldr_phone_number,
                         ppf_holder_data (i).hldr_pincode,
                         ppf_holder_data (i).hldr_state,
                         ppf_holder_data (i).hldr_status,
                         ppf_holder_data (i).hldr_type,
                         ppf_holder_data (i).hub_dad_mom_name,
                         ppf_holder_data (i).ID,
                         ppf_holder_data (i).is_cus_forgn_citizenship_hldr,
                         ppf_holder_data (i).is_deleted,
                         ppf_holder_data (i).is_exist_guardian,
                         ppf_holder_data (i).is_freeze_status,
                         ppf_holder_data (i).is_nri,
                         ppf_holder_data (i).last_mod_by,
                         ppf_holder_data (i).last_mod_date,
                         ppf_holder_data (i).major_cert_obtained,
                         ppf_holder_data (i).major_cert_sub_date,
                         ppf_holder_data (i).pan_ack_num,
                         ppf_holder_data (i).pan_applied_date,
                         ppf_holder_data (i).ppf_cust_id,
                         ppf_holder_data (i).ppf_guard_id,
                         ppf_holder_data (i).remarks,
                         ppf_holder_data (i).scheme_code,
                         ppf_holder_data (i).verified_by,
                         ppf_holder_data (i).verified_date,
                         ppf_holder_data (i).verified_status
                        );
      EXCEPTION
         WHEN OTHERS
         THEN
            v_records_count := v_records_count - SQL%BULK_EXCEPTIONS.COUNT;

            FOR j IN 1 .. SQL%BULK_EXCEPTIONS.COUNT
            LOOP
               BEGIN
                  v_idx := SQL%BULK_EXCEPTIONS (j).ERROR_INDEX;
                  v_code := SQL%BULK_EXCEPTIONS (j).ERROR_CODE;
                  v_msg :=
                       'Error Code: ' || v_code || ' - ' || SQLERRM (-v_code);
                  log_mig_ppf_error (ppf_holder_data (v_idx).gbm_ppf_acct_num,
                                     v_msg,
                                     v_idx,
                                     v_batch_no,
                                     'gbm_ppf_customer_master'
                                    );
               END;
            END LOOP;
      END;

      log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_customer_master',
                         v_records_count,
                         'COMPLETED'
                        );

      --gbm_ppf_customer_kyc_master--
      FOR i IN 1 .. ppf_holder_data.COUNT
      LOOP
         IF (ppf_holder_data (i).hldr_pan_num IS NOT NULL)
         THEN
            ppf_kyc_data (i).kyc_doc_id := 'KD005';
         ELSE
            ppf_kyc_data (i).kyc_doc_id := 'KD009';
         END IF;

         ppf_kyc_data (i).ID := seq_ppf_customer_kyc_master.NEXTVAL;
         ppf_kyc_data (i).ppf_guard_id := ppf_holder_data (i).ppf_guard_id;
         ppf_kyc_data (i).ppf_cust_id := ppf_holder_data (i).ppf_cust_id;
         ppf_kyc_data (i).hldr_num := '1';
         ppf_kyc_data (i).other_kyc := NULL;
         ppf_kyc_data (i).created_by := ppf_holder_data (i).created_by;
         ppf_kyc_data (i).created_date := ppf_holder_data (i).created_date;
         ppf_kyc_data (i).last_mod_by := ppf_holder_data (i).last_mod_by;
         ppf_kyc_data (i).last_mod_date := ppf_holder_data (i).last_mod_date;
         ppf_kyc_data (i).verified_by := ppf_holder_data (i).verified_by;
         ppf_kyc_data (i).verified_date := SYSDATE;
         ppf_kyc_data (i).verified_status :=
                                           ppf_holder_data (i).verified_status;
         ppf_kyc_data (i).is_deleted := ppf_holder_data (i).is_deleted;
         ppf_kyc_data (i).auditable :=
              CASE
                 WHEN ppf_holder_data (i).verified_status = 'Y'
                    THEN '1'
                 ELSE '0'
              END;
      END LOOP;

      BEGIN
         FORALL i IN 1 .. ppf_kyc_data.COUNT SAVE EXCEPTIONS
            INSERT INTO gbm_ppf_customer_kyc_master
                        (ID, ppf_guard_id,
                         ppf_cust_id,
                         hldr_num,
                         kyc_doc_id,
                         other_kyc,
                         created_by,
                         created_date,
                         last_mod_by,
                         last_mod_date,
                         verified_by,
                         verified_date,
                         verified_status,
                         is_deleted,
                         auditable
                        )
                 VALUES (ppf_kyc_data (i).ID, ppf_kyc_data (i).ppf_guard_id,
                         ppf_kyc_data (i).ppf_cust_id,
                         ppf_kyc_data (i).hldr_num,
                         ppf_kyc_data (i).kyc_doc_id,
                         ppf_kyc_data (i).other_kyc,
                         ppf_kyc_data (i).created_by,
                         ppf_kyc_data (i).created_date,
                         ppf_kyc_data (i).last_mod_by,
                         ppf_kyc_data (i).last_mod_date,
                         ppf_kyc_data (i).verified_by,
                         ppf_kyc_data (i).verified_date,
                         ppf_kyc_data (i).verified_status,
                         ppf_kyc_data (i).is_deleted,
                         ppf_kyc_data (i).auditable
                        );
      EXCEPTION
         WHEN OTHERS
         THEN
            v_records_count := v_records_count - SQL%BULK_EXCEPTIONS.COUNT;

            FOR j IN 1 .. SQL%BULK_EXCEPTIONS.COUNT
            LOOP
               BEGIN
                  v_idx := SQL%BULK_EXCEPTIONS (j).ERROR_INDEX;
                  v_code := SQL%BULK_EXCEPTIONS (j).ERROR_CODE;
                  v_msg :=
                       'Error Code: ' || v_code || ' - ' || SQLERRM (-v_code);
                  log_mig_ppf_error (ppf_holder_data (v_idx).gbm_ppf_acct_num,
                                     v_msg,
                                     v_idx,
                                     v_batch_no,
                                     'gbm_ppf_customer_kyc_master'
                                    );
               END;
            END LOOP;
      END;

      log_mig_ppf_batch (v_batch_no,
                         'gbm_ppf_kyc_master',
                         v_records_count,
                         'COMPLETED'
                        );
      ppf_holder_data.DELETE;
      ppf_kyc_data.DELETE;
      COMMIT;
   END LOOP;

   CLOSE gpah_cur;

   msg_out := 'SUCCESS';
EXCEPTION
   WHEN OTHERS
   THEN
      ROLLBACK;
      DBMS_OUTPUT.put_line (   'Error : '
                            || SQLERRM
                            || 'err line : '
                            || DBMS_UTILITY.format_error_backtrace
                           );
      msg_out := SQLERRM || ' ' || DBMS_UTILITY.format_error_backtrace;
--log_ins_count :=
  -- mig_fn_gbm_scss_log ('PPF', 'GBM_PPF_CUSTOMER_MASTER', NULL,
               --         msg_out);
END msp_gbm_ppf_customer_master; 