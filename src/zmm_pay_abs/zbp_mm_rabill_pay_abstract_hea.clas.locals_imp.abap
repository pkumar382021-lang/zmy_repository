CLASS lhc_buffer DEFINITION.
* 1) define the data buffer
  PUBLIC SECTION.

    TYPES: BEGIN OF ty_buffer,
             rabillno TYPE zmmt_scp_pa_h1-ra_bill_no,
             flag     TYPE c LENGTH 1,
           END OF ty_buffer.

    TYPES tt_posting TYPE TABLE OF ty_buffer.
    CLASS-DATA mt_buffer TYPE tt_posting.

ENDCLASS.

CLASS lhc_zmm_rabill_pay_abstract_he DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zmm_payabstract RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zmm_payabstract.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zmm_payabstract.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zmm_payabstract.

    METHODS read FOR READ
      IMPORTING keys FOR READ zmm_payabstract RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zmm_payabstract.

ENDCLASS.

CLASS lhc_zmm_rabill_pay_abstract_he IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.

    DATA:ls_rabill_abst_h  TYPE zmmt_scp_pa_h1,
         ls_rabill_abst_h1 TYPE zmmt_scp_pa_h1,
         ls_rabill_abst_i  TYPE zmmt_scp_pa1,
         ls_rabillmas_i    TYPE zmmt_scp_ra_payi,
         msg               TYPE string.

    DATA:year  TYPE n LENGTH 4,
         month TYPE n LENGTH 2,
         day   TYPE n LENGTH 2.

    DATA:  lv_date TYPE c LENGTH 10.
    DATA:  w_date TYPE c LENGTH 14.

    DATA: lv_flag TYPE c LENGTH 1.

    DATA:it_aprl TYPE TABLE OF zmmt_scp_pa_aprl,
         wa_aprl TYPE zmmt_scp_pa_aprl.

    DATA: wa_syname TYPE sy-uname,
          lv_poval  TYPE zchar5,
          lv_ct     TYPE zmmt_scp_pa_aprl-app_level.

    DATA : lv_r     TYPE c LENGTH 1.
    DATA: lv_bill_type TYPE c LENGTH 6.

    DATA(sydatum1) = xco_cp=>sy->date( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.
    DATA(syuzeit1) = xco_cp=>sy->time( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.

    DATA sydatum TYPE c LENGTH 8.
    DATA syuzeit TYPE c LENGTH 8.

    CONCATENATE sydatum1+0(4) sydatum1+5(2) sydatum1+8(2) INTO sydatum.
    CONCATENATE syuzeit1+0(2) syuzeit1+3(2) syuzeit1+6(2) INTO syuzeit.


    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_rabill_abst_h>).

      lv_flag = <ls_rabill_abst_h>-flag.
      ls_rabill_abst_h-ra_bill_no = <ls_rabill_abst_h>-rabillno.
      lv_poval = ls_rabill_abst_h-ra_bill_no+0(5).

      IF  lv_poval CA '/'.
        lv_r = ls_rabill_abst_h-ra_bill_no+0(1).
        SPLIT ls_rabill_abst_h-ra_bill_no AT '/' INTO DATA(l_blnk) DATA(l_ponum).
        lv_bill_type = 'ADV'.
      ELSE.
        lv_r = '0'.
        lv_bill_type = 'RABILL'.
      ENDIF.

      wa_syname = sy-uname.
      IF lv_flag = 'A' OR lv_flag = 'R'.
        SELECT SINGLE ra_bill_no,app_level FROM zmmt_scp_pa_aprl "#EC WARNOK
        WHERE user_name  = @wa_syname  "@sy-uname
        AND appr_status = 'INPROCESS'
        AND ra_bill_no = @ls_rabill_abst_h-ra_bill_no
        INTO  @DATA(wa_approver_d).                     "#EC CI_NOORDER
        IF lv_flag = 'A'.
          UPDATE zmmt_scp_pa_aprl SET appr_status = 'APPROVE',
                                      remark      = @<ls_rabill_abst_h>-remarks
          WHERE user_name  = @wa_syname "sy-uname
          AND appr_status = 'INPROCESS'
          AND ra_bill_no = @ls_rabill_abst_h-ra_bill_no.
          lv_ct = wa_approver_d-app_level + 1.
          CONDENSE lv_ct NO-GAPS.
          CONDENSE ls_rabill_abst_h-ra_bill_no NO-GAPS.
          .
          SELECT SINGLE ra_bill_no FROM zmmt_scp_pa_aprl
            WHERE  ra_bill_no = @ls_rabill_abst_h-ra_bill_no
            AND app_level = @lv_ct
            INTO  @DATA(wa_approver).
          IF sy-subrc EQ 0.
            UPDATE zmmt_scp_pa_aprl SET appr_status = 'INPROCESS',
                                        zdate = @sydatum,
                                        ztime = @syuzeit
            WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no
            AND app_level EQ @lv_ct.

          ELSE.
            lv_flag = 'P'.

            SELECT SINGLE * FROM zmmt_scp_pa_h1             "#EC WARNOK
             WHERE  ra_bill_no = @ls_rabill_abst_h-ra_bill_no
             INTO @DATA(wa_finalapprover).
            IF wa_finalapprover IS NOT INITIAL.
              wa_finalapprover-appr5 = 'A'.
              MODIFY zmmt_scp_pa_h1 FROM @wa_finalapprover.
            ENDIF.

          ENDIF.
        ELSEIF lv_flag = 'R' .
          UPDATE zmmt_scp_pa_aprl SET appr_status = 'REJECT',
                                      remark      = @<ls_rabill_abst_h>-remarks
         WHERE user_name  = @wa_syname "sy-uname
         AND appr_status = 'INPROCESS'
         AND ra_bill_no = @ls_rabill_abst_h-ra_bill_no.

        ENDIF.
      ENDIF.

      IF lv_flag = 'C'.
        ls_rabill_abst_h-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        IF lv_r = '0'.
          ls_rabill_abst_h-ebeln      = <ls_rabill_abst_h>-ebeln.
        ELSEIF lv_r NE '0'.
          ls_rabill_abst_h-ebeln  = l_ponum."<ls_rabill_abst_h>-rabillno.
        ENDIF.
        ls_rabill_abst_h-gl_acc     = <ls_rabill_abst_h>-glaccno.
        ls_rabill_abst_h-hbkid      = <ls_rabill_abst_h>-housebankid.
        ls_rabill_abst_h-hktid      = <ls_rabill_abst_h>-accountid.
        ls_rabill_abst_h-vendor_invoice = <ls_rabill_abst_h>-vendorinvoice.
        lv_date                    = <ls_rabill_abst_h>-billdate.
        day = lv_date+0(2).
        month = lv_date+3(2).
        year = lv_date+6(4).
        w_date = |{ year }| && |{ month }| && |{ day }|.
        CONDENSE w_date NO-GAPS.
        ls_rabill_abst_h-bill_date     = w_date.

        CLEAR:w_date,lv_date.

        lv_date = <ls_rabill_abst_h>-postingdate.
        day = lv_date+0(2).
        month = lv_date+3(2).
        year = lv_date+6(4).
        w_date = |{ year }| && |{ month }| && |{ day }|.
        CONDENSE w_date NO-GAPS.
        ls_rabill_abst_h-post_date  = w_date.

        CLEAR:w_date,lv_date.

        ls_rabill_abst_h-bukrs = <ls_rabill_abst_h>-companycode.
        ls_rabill_abst_h-wekrs = <ls_rabill_abst_h>-plant.
        ls_rabill_abst_h-zplant_name = <ls_rabill_abst_h>-plantname.
        ls_rabill_abst_h-ra_bill_from = <ls_rabill_abst_h>-rabillfrom.
        ls_rabill_abst_h-ra_bill_to  = <ls_rabill_abst_h>-rabillto.
        ls_rabill_abst_h-lifnr      = <ls_rabill_abst_h>-supplier.
        ls_rabill_abst_h-zsupplier_name = <ls_rabill_abst_h>-suppliername.
        ls_rabill_abst_h-region   = <ls_rabill_abst_h>-region.
        ls_rabill_abst_h-state_name = <ls_rabill_abst_h>-state.
        ls_rabill_abst_h-gstin = <ls_rabill_abst_h>-gstin.
        ls_rabill_abst_h-pan = <ls_rabill_abst_h>-pan.
        ls_rabill_abst_h-prctr = <ls_rabill_abst_h>-profitcenter.
        ls_rabill_abst_h-narration = <ls_rabill_abst_h>-narration.   """""""""""""""add by sandeep

*        Add By MAS
        ls_rabill_abst_h-tds_type = <ls_rabill_abst_h>-tds_type.
        ls_rabill_abst_h-tds_code = <ls_rabill_abst_h>-tds_code.
        ls_rabill_abst_h-tds_percent = <ls_rabill_abst_h>-tds_percent.
*          EOC by MAS

        ls_rabill_abst_h-created_by     = sy-uname.
        ls_rabill_abst_h-created_at     = | { syuzeit } | && | { sydatum  } |.
        ls_rabill_abst_h-last_changed_by = sy-uname.
        ls_rabill_abst_h-last_changed_at = | { syuzeit } | && | { sydatum  } |.


        SELECT SINGLE rcount FROM zmmt_scp_rabill1          "#EC WARNOK
        WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no
        INTO @ls_rabill_abst_h-rcount.

        ls_rabill_abst_h-bupla = <ls_rabill_abst_h>-businessplace.

        SELECT SINGLE FROM ztbl_companycode FIELDS sectioncode WHERE businessplace = @ls_rabill_abst_h-bupla INTO @DATA(sc).


        ls_rabill_abst_h-sectioncode = sc.   """"""""""""add by sandeep


        ls_rabill_abst_i-zcurr = 'INR'.
        ls_rabill_abst_i-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        ls_rabill_abst_i-itm_code = <ls_rabill_abst_h>-itemcode.
        ls_rabill_abst_i-thisbill = <ls_rabill_abst_h>-thisbill.
        ls_rabill_abst_i-uptodate = <ls_rabill_abst_h>-uptodate.
        ls_rabill_abst_i-uptolast = <ls_rabill_abst_h>-uptolast.
        ls_rabill_abst_i-remarks  = <ls_rabill_abst_h>-remarks.

        ls_rabill_abst_i-local_created_by     = sy-uname.
        ls_rabill_abst_i-local_created_at     = | { syuzeit } | && | { sydatum  } |.
        ls_rabill_abst_i-local_last_changed_by = sy-uname.
        ls_rabill_abst_i-local_last_changed_at = | { syuzeit } | && | { sydatum  } |.

        ls_rabillmas_i-sr_no_n = <ls_rabill_abst_h>-srno.
        ls_rabillmas_i-sr_no_c = <ls_rabill_abst_h>-srnumber.
        ls_rabillmas_i-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        IF lv_r = '0'.
          ls_rabillmas_i-ebeln = <ls_rabill_abst_h>-ebeln.
        ELSEIF lv_r NE '0'.
          ls_rabillmas_i-ebeln = l_ponum."<ls_rabill_abst_h>-ebeln.
          ls_rabillmas_i-advind = 'B'.
        ENDIF.
        ls_rabillmas_i-itm_code = <ls_rabill_abst_h>-itemcode.
        ls_rabillmas_i-description = <ls_rabill_abst_h>-pamasterdescription.
        ls_rabillmas_i-gl_code = <ls_rabill_abst_h>-glacc.
        ls_rabillmas_i-thisbill = <ls_rabill_abst_h>-thisbill.
        ls_rabillmas_i-uptodate = <ls_rabill_abst_h>-uptodate.
        ls_rabillmas_i-uptolast = <ls_rabill_abst_h>-uptolast.
        ls_rabillmas_i-remarks  = <ls_rabill_abst_h>-remarks.
        ls_rabillmas_i-zcurr = 'INR'.
        ls_rabillmas_i-tax_per = <ls_rabill_abst_h>-tax.

        ls_rabillmas_i-local_created_by = sy-uname.
        ls_rabillmas_i-local_created_at = | { syuzeit } | && | { sydatum  } |.
        ls_rabillmas_i-local_last_changed_by = sy-uname.
        ls_rabillmas_i-local_last_changed_at = | { syuzeit } | && | { sydatum  } |.

        SELECT SINGLE rcount FROM zmmt_scp_rabill1          "#EC WARNOK
          WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no
              INTO @ls_rabillmas_i-rcount.


*        "for approval level
*        IF <ls_rabill_abst_h>-itemcode EQ 'AMTP'.
*          SELECT SINGLE purchasinggroup FROM i_purchaseorderapi01 WHERE purchaseorder EQ @ls_rabill_abst_h-ebeln INTO @DATA(lv_pur_grp).
*          DATA : lv_this_bill TYPE zmmt_scp_pa_appr-amount.
*          lv_this_bill =   <ls_rabill_abst_h>-thisbill.
*          SELECT app_level,werks,username , amount , email_id FROM zmmt_scp_pa_appr
*          WHERE werks = @ls_rabill_abst_h-wekrs AND purchasegrp EQ @lv_pur_grp AND billtype EQ @lv_bill_type AND amount LE @lv_this_bill
*          INTO TABLE @DATA(it_approver).
*
*          LOOP AT it_approver INTO DATA(wa_appr).
*            IF wa_appr-app_level = '1'.
*              wa_aprl-appr_status = 'INPROCESS'.
*              wa_aprl-zdate = sydatum.
*              wa_aprl-ztime = syuzeit.
*            ENDIF.
*            wa_aprl-ra_bill_no = ls_rabill_abst_h-ra_bill_no.
*            wa_aprl-user_name = wa_appr-username.
*            wa_aprl-app_level = wa_appr-app_level.
*            wa_aprl-email_id = wa_appr-email_id.
*            APPEND:wa_aprl TO it_aprl.
*            CLEAR:wa_aprl,wa_appr.
*          ENDLOOP.
*
*          MODIFY zmmt_scp_pa_aprl FROM TABLE @it_aprl.
*        ENDIF.
        MODIFY zmmt_scp_pa_h1 FROM @ls_rabill_abst_h.
        MODIFY zmmt_scp_pa1 FROM @ls_rabill_abst_i.
        MODIFY zmmt_scp_ra_payi FROM @ls_rabillmas_i.

        CLEAR:ls_rabill_abst_h,ls_rabill_abst_i,ls_rabillmas_i.

      ELSEIF lv_flag IS NOT INITIAL AND lv_flag = 'P'.

        INSERT VALUE #( rabillno = ls_rabill_abst_h-ra_bill_no
        flag = lv_flag )
        INTO TABLE lhc_buffer=>mt_buffer.

      ELSEIF lv_flag = 'D'.

        DELETE FROM zmmt_scp_pa_aprl WHERE ra_bill_no =  @ls_rabill_abst_h-ra_bill_no.
        DELETE FROM zmmt_scp_pa_h1 WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no.
        DELETE FROM zmmt_scp_pa1 WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no.
        DELETE FROM zmmt_scp_ra_payi WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no.

      ELSEIF lv_flag = 'U'. "added on 30.08.2023
        SELECT SINGLE * FROM zmmt_scp_pa_h1             "#EC CI_NOORDER
         WHERE ra_bill_no = @<ls_rabill_abst_h>-rabillno
         INTO @ls_rabill_abst_h1.

        ls_rabill_abst_h1-gl_acc = <ls_rabill_abst_h>-glacc.
        ls_rabill_abst_h1-gl_acc = <ls_rabill_abst_h>-glaccno.

        ls_rabill_abst_h1-bupla = <ls_rabill_abst_h>-businessplace.
        SELECT SINGLE FROM ztbl_companycode FIELDS sectioncode WHERE businessplace = @ls_rabill_abst_h1-bupla INTO @DATA(sc1).
        ls_rabill_abst_h1-sectioncode = sc1.  """""""add by sandeep
        ls_rabill_abst_h1-hbkid = <ls_rabill_abst_h>-housebankid.
        ls_rabill_abst_h1-hktid = <ls_rabill_abst_h>-accountid.
        ls_rabill_abst_h1-vendor_invoice = <ls_rabill_abst_h>-vendorinvoice.
        ls_rabill_abst_h1-wekrs = <ls_rabill_abst_h>-plant.
        ls_rabill_abst_h1-prctr = <ls_rabill_abst_h>-profitcenter.
        "        ls_rabill_abst_h1-bill_date = <ls_rabill_abst_h>-InvDate.

        CLEAR:w_date,lv_date.
        lv_date                    = <ls_rabill_abst_h>-invdate.
        day = lv_date+0(2).
        month = lv_date+3(2).
        year = lv_date+6(4).
        w_date = |{ year }| && |{ month }| && |{ day }|.
        CONDENSE w_date NO-GAPS.
        ls_rabill_abst_h1-bill_date     = w_date.

        CLEAR:w_date,lv_date.

        lv_date = <ls_rabill_abst_h>-postingdate.
        day = lv_date+0(2).
        month = lv_date+3(2).
        year = lv_date+6(4).
        w_date = |{ year }| && |{ month }| && |{ day }|.
        CONDENSE w_date NO-GAPS.
        ls_rabill_abst_h1-post_date  = w_date.

        CLEAR:w_date,lv_date.
        ls_rabill_abst_h-wekrs = <ls_rabill_abst_h>-plant.
        ls_rabill_abst_i-zcurr = 'INR'.
        ls_rabill_abst_i-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        ls_rabill_abst_i-itm_code = <ls_rabill_abst_h>-itemcode.
        ls_rabill_abst_i-thisbill = <ls_rabill_abst_h>-thisbill.
        ls_rabill_abst_i-uptodate = <ls_rabill_abst_h>-uptodate.
        ls_rabill_abst_i-uptolast = <ls_rabill_abst_h>-uptolast.
        ls_rabill_abst_i-remarks  = <ls_rabill_abst_h>-remarks.

        ls_rabill_abst_i-local_created_by     = sy-uname.
        ls_rabill_abst_i-local_created_at     = | { syuzeit } | && | { sydatum  } |.
        ls_rabill_abst_i-local_last_changed_by = sy-uname.
        ls_rabill_abst_i-local_last_changed_at = | { syuzeit } | && | { sydatum  } |.

        ls_rabillmas_i-sr_no_n = <ls_rabill_abst_h>-srno.
        ls_rabillmas_i-sr_no_c = <ls_rabill_abst_h>-srnumber.
        ls_rabillmas_i-ra_bill_no = <ls_rabill_abst_h>-rabillno.
*        ls_rabillmas_i-ebeln = <ls_rabill_abst_h>-ebeln.
        IF lv_r = '0'.
          ls_rabillmas_i-ebeln = <ls_rabill_abst_h>-ebeln.
        ELSEIF lv_r NE '0'.
          ls_rabillmas_i-ebeln = l_ponum."<ls_rabill_abst_h>-ebeln.
          ls_rabillmas_i-advind = 'B'.
        ENDIF.
        ls_rabillmas_i-itm_code = <ls_rabill_abst_h>-itemcode.
        ls_rabillmas_i-description = <ls_rabill_abst_h>-pamasterdescription.
        ls_rabillmas_i-gl_code = <ls_rabill_abst_h>-glacc.
        ls_rabillmas_i-tax_per = <ls_rabill_abst_h>-tax.

        IF ls_rabillmas_i-gl_code IS INITIAL.
          SELECT SINGLE gl_code  FROM zmmt_scp_ra_payi      "#EC WARNOK
          WHERE itm_code = @ls_rabillmas_i-itm_code
          INTO @ls_rabillmas_i-gl_code.
        ENDIF.

        IF ls_rabillmas_i-tax_per IS INITIAL.
          SELECT SINGLE tax_per  FROM zmmt_scp_ra_payi      "#EC WARNOK
          WHERE itm_code = @ls_rabillmas_i-itm_code
          INTO @ls_rabillmas_i-tax_per.
        ENDIF.

        ls_rabillmas_i-thisbill = <ls_rabill_abst_h>-thisbill.
        ls_rabillmas_i-uptodate = <ls_rabill_abst_h>-uptodate.
        ls_rabillmas_i-uptolast = <ls_rabill_abst_h>-uptolast.
        ls_rabillmas_i-remarks  = <ls_rabill_abst_h>-remarks.
        ls_rabillmas_i-zcurr = 'INR'.


        ls_rabillmas_i-local_created_by = sy-uname.
        ls_rabillmas_i-local_created_at = | { syuzeit } | && | { sydatum  } |.
        ls_rabillmas_i-local_last_changed_by = sy-uname.
        ls_rabillmas_i-local_last_changed_at = | { syuzeit } | && | { sydatum  } |.

        SELECT SINGLE rcount FROM zmmt_scp_rabill1          "#EC WARNOK
          WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no
              INTO @ls_rabillmas_i-rcount.


*        "for approval level
*        IF <ls_rabill_abst_h>-itemcode EQ 'AMTP'.
*          SELECT SINGLE purchasinggroup FROM i_purchaseorderapi01 WHERE purchaseorder EQ @ls_rabillmas_i-ebeln INTO @lv_pur_grp.
*lv_this_bill =   <ls_rabill_abst_h>-thisbill.
*          SELECT app_level,werks,username , amount , email_id FROM zmmt_scp_pa_appr
*          WHERE werks = @ls_rabill_abst_h-wekrs AND purchasegrp EQ @lv_pur_grp AND billtype EQ @lv_bill_type AND amount LE @lv_this_bill
*          INTO TABLE @it_approver.
*
*          LOOP AT it_approver INTO wa_appr.
*            IF wa_appr-app_level = '1'.
*              wa_aprl-appr_status = 'INPROCESS'.
*              wa_aprl-zdate = sydatum.
*              wa_aprl-ztime = syuzeit.
*            ENDIF.
*            wa_aprl-ra_bill_no = ls_rabill_abst_h-ra_bill_no.
*            wa_aprl-user_name = wa_appr-username.
*            wa_aprl-app_level = wa_appr-app_level.
*            wa_aprl-email_id = wa_appr-email_id.
*            APPEND:wa_aprl TO it_aprl.
*            CLEAR:wa_aprl,wa_appr.
*          ENDLOOP.
*       MODIFY zmmt_scp_pa_aprl FROM TABLE @it_aprl.
*
*        ENDIF.


*        Add By MAS
        ls_rabill_abst_h1-tds_type = <ls_rabill_abst_h>-tds_type.
        ls_rabill_abst_h1-tds_code = <ls_rabill_abst_h>-tds_code.
        ls_rabill_abst_h1-tds_percent = <ls_rabill_abst_h>-tds_percent.
        ls_rabill_abst_h1-bukrs = <ls_rabill_abst_h>-companycode.
*          EOC by MAS

        MODIFY zmmt_scp_pa_h1 FROM @ls_rabill_abst_h1.
        MODIFY zmmt_scp_pa1 FROM @ls_rabill_abst_i.
        MODIFY zmmt_scp_ra_payi FROM @ls_rabillmas_i.

        CLEAR:ls_rabill_abst_i,ls_rabillmas_i.
      ELSEIF  lv_flag = 'S'.

        ls_rabill_abst_h-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        IF lv_r = '0'.
          ls_rabill_abst_h-ebeln      = <ls_rabill_abst_h>-ebeln.
        ELSEIF lv_r NE '0'.
          ls_rabill_abst_h-ebeln  = l_ponum."<ls_rabill_abst_h>-rabillno.
        ENDIF.
        ls_rabill_abst_h-gl_acc     = <ls_rabill_abst_h>-glaccno.
        ls_rabill_abst_h-hbkid      = <ls_rabill_abst_h>-housebankid.
        ls_rabill_abst_h-hktid      = <ls_rabill_abst_h>-accountid.
        ls_rabill_abst_h-vendor_invoice = <ls_rabill_abst_h>-vendorinvoice.
        lv_date                    = <ls_rabill_abst_h>-billdate.
        day = lv_date+0(2).
        month = lv_date+3(2).
        year = lv_date+6(4).
        w_date = |{ year }| && |{ month }| && |{ day }|.
        CONDENSE w_date NO-GAPS.
        ls_rabill_abst_h-bill_date     = w_date.

        CLEAR:w_date,lv_date.

        lv_date = <ls_rabill_abst_h>-postingdate.
        day = lv_date+0(2).
        month = lv_date+3(2).
        year = lv_date+6(4).
        w_date = |{ year }| && |{ month }| && |{ day }|.
        CONDENSE w_date NO-GAPS.
        ls_rabill_abst_h-post_date  = w_date.

        CLEAR:w_date,lv_date.

        ls_rabill_abst_h-bukrs = <ls_rabill_abst_h>-companycode.
        ls_rabill_abst_h-wekrs = <ls_rabill_abst_h>-plant.
        ls_rabill_abst_h-zplant_name = <ls_rabill_abst_h>-plantname.
        ls_rabill_abst_h-ra_bill_from = <ls_rabill_abst_h>-rabillfrom.
        ls_rabill_abst_h-ra_bill_to  = <ls_rabill_abst_h>-rabillto.
        ls_rabill_abst_h-lifnr      = <ls_rabill_abst_h>-supplier.
        ls_rabill_abst_h-zsupplier_name = <ls_rabill_abst_h>-suppliername.
        ls_rabill_abst_h-region   = <ls_rabill_abst_h>-region.
        ls_rabill_abst_h-state_name = <ls_rabill_abst_h>-state.
        ls_rabill_abst_h-gstin = <ls_rabill_abst_h>-gstin.
        ls_rabill_abst_h-pan = <ls_rabill_abst_h>-pan.
        ls_rabill_abst_h-prctr = <ls_rabill_abst_h>-profitcenter.
        ls_rabill_abst_h-narration = <ls_rabill_abst_h>-narration.   """""""""""""""add by sandeep

*        Add By MAS
        ls_rabill_abst_h-tds_type = <ls_rabill_abst_h>-tds_type.
        ls_rabill_abst_h-tds_code = <ls_rabill_abst_h>-tds_code.
        ls_rabill_abst_h-tds_percent = <ls_rabill_abst_h>-tds_percent.
        ls_rabill_abst_h-bukrs = <ls_rabill_abst_h>-companycode.
*          EOC by MAS

        ls_rabill_abst_h-created_by     = sy-uname.
        ls_rabill_abst_h-created_at     = | { syuzeit } | && | { sydatum  } |.
        ls_rabill_abst_h-last_changed_by = sy-uname.
        ls_rabill_abst_h-last_changed_at = | { syuzeit } | && | { sydatum  } |.


        SELECT SINGLE rcount FROM zmmt_scp_rabill1          "#EC WARNOK
        WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no
        INTO @ls_rabill_abst_h-rcount.

        ls_rabill_abst_h-bupla = <ls_rabill_abst_h>-businessplace.

        SELECT SINGLE FROM ztbl_companycode FIELDS sectioncode WHERE businessplace = @ls_rabill_abst_h-bupla INTO @DATA(sc2).


        ls_rabill_abst_h-sectioncode = sc2.   """"""""""""add by sandeep


        ls_rabill_abst_i-zcurr = 'INR'.
        ls_rabill_abst_i-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        ls_rabill_abst_i-itm_code = <ls_rabill_abst_h>-itemcode.
        ls_rabill_abst_i-thisbill = <ls_rabill_abst_h>-thisbill.
        ls_rabill_abst_i-uptodate = <ls_rabill_abst_h>-uptodate.
        ls_rabill_abst_i-uptolast = <ls_rabill_abst_h>-uptolast.
        ls_rabill_abst_i-remarks  = <ls_rabill_abst_h>-remarks.

        ls_rabill_abst_i-local_created_by     = sy-uname.
        ls_rabill_abst_i-local_created_at     = | { syuzeit } | && | { sydatum  } |.
        ls_rabill_abst_i-local_last_changed_by = sy-uname.
        ls_rabill_abst_i-local_last_changed_at = | { syuzeit } | && | { sydatum  } |.

        ls_rabillmas_i-sr_no_n = <ls_rabill_abst_h>-srno.
        ls_rabillmas_i-sr_no_c = <ls_rabill_abst_h>-srnumber.
        ls_rabillmas_i-ra_bill_no = <ls_rabill_abst_h>-rabillno.
        IF lv_r = '0'.
          ls_rabillmas_i-ebeln = <ls_rabill_abst_h>-ebeln.
        ELSEIF lv_r NE '0'.
          ls_rabillmas_i-ebeln = l_ponum."<ls_rabill_abst_h>-ebeln.
          ls_rabillmas_i-advind = 'B'.
        ENDIF.
        ls_rabillmas_i-itm_code = <ls_rabill_abst_h>-itemcode.
        ls_rabillmas_i-description = <ls_rabill_abst_h>-pamasterdescription.
        ls_rabillmas_i-gl_code = <ls_rabill_abst_h>-glacc.
        ls_rabillmas_i-thisbill = <ls_rabill_abst_h>-thisbill.
        ls_rabillmas_i-uptodate = <ls_rabill_abst_h>-uptodate.
        ls_rabillmas_i-uptolast = <ls_rabill_abst_h>-uptolast.
        ls_rabillmas_i-remarks  = <ls_rabill_abst_h>-remarks.
        ls_rabillmas_i-zcurr = 'INR'.
        ls_rabillmas_i-tax_per = <ls_rabill_abst_h>-tax.

        ls_rabillmas_i-local_created_by = sy-uname.
        ls_rabillmas_i-local_created_at = | { syuzeit } | && | { sydatum  } |.
        ls_rabillmas_i-local_last_changed_by = sy-uname.
        ls_rabillmas_i-local_last_changed_at = | { syuzeit } | && | { sydatum  } |.

        SELECT SINGLE rcount FROM zmmt_scp_rabill1          "#EC WARNOK
          WHERE ra_bill_no = @ls_rabill_abst_h-ra_bill_no
              INTO @ls_rabillmas_i-rcount.


*        "for approval level
        IF <ls_rabill_abst_h>-itemcode EQ 'AMTP'.
          SELECT SINGLE purchasinggroup FROM i_purchaseorderapi01 WHERE purchaseorder EQ @ls_rabill_abst_h-ebeln INTO @DATA(lv_pur_grp).
          DATA : lv_this_bill TYPE zmmt_scp_pa_appr-amount.
          lv_this_bill =   <ls_rabill_abst_h>-thisbill.
          SELECT app_level,werks,username , amount , email_id, department FROM zmmt_scp_pa_appr
          WHERE werks = @ls_rabill_abst_h-wekrs AND purchasegrp EQ @lv_pur_grp AND billtype EQ @lv_bill_type AND amount LE @lv_this_bill
          INTO TABLE @DATA(it_approver).

          LOOP AT it_approver INTO DATA(wa_appr).
            IF wa_appr-app_level = '1'.
              wa_aprl-appr_status = 'INPROCESS'.
              wa_aprl-zdate = sydatum.
              wa_aprl-ztime = syuzeit.
            ENDIF.
            wa_aprl-ra_bill_no = ls_rabill_abst_h-ra_bill_no.
            wa_aprl-user_name = wa_appr-username.
            wa_aprl-app_level = wa_appr-app_level.
            wa_aprl-email_id = wa_appr-email_id.
            wa_aprl-department = wa_appr-department .
            APPEND:wa_aprl TO it_aprl.
            CLEAR:wa_aprl,wa_appr.
          ENDLOOP.

          MODIFY zmmt_scp_pa_aprl FROM TABLE @it_aprl.
        ENDIF.
        MODIFY zmmt_scp_pa_h1 FROM @ls_rabill_abst_h.
        MODIFY zmmt_scp_pa1 FROM @ls_rabill_abst_i.
        MODIFY zmmt_scp_ra_payi FROM @ls_rabillmas_i.

        CLEAR:ls_rabill_abst_h,ls_rabill_abst_i,ls_rabillmas_i.



      ENDIF.
      CLEAR:lv_flag,lv_r.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.

  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zmm_rabill_pay_abstract_he DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zmm_rabill_pay_abstract_he IMPLEMENTATION.

  METHOD finalize.

    TYPES: BEGIN OF ty_buffer,
             rabillno TYPE zmmt_scp_pa_h1-ra_bill_no,
             flag     TYPE c LENGTH 1,
           END OF ty_buffer.

    TYPES tt_posting TYPE STANDARD TABLE OF ty_buffer.

    DATA: lt_data TYPE TABLE OF ty_buffer.
    DATA: wa_buffer LIKE LINE OF lt_data.

    DATA: it_post TYPE TABLE OF zmm_rabill_pay_abstract_post,
          wa_post LIKE LINE OF it_post.

    DATA: it_glpost TYPE TABLE OF zmm_rabill_pay_abstract_glpost,
          wa_glpost LIKE LINE OF it_glpost.

    DATA: it_advpost TYPE TABLE OF zmm_rabill_pay_abstract_adpost,
          wa_advpost LIKE LINE OF it_advpost.

    DATA: it_recpost TYPE TABLE OF zmm_rabill_pay_abstract_recov,
          wa_recpost LIKE LINE OF it_recpost.

    DATA: it_matdslpost TYPE TABLE OF zmm_rabill_pay_mat_dsl_post,
          wa_matdslpost LIKE LINE OF it_matdslpost.

    DATA: it_advrecpost TYPE TABLE OF zmm_rabill_pay_abstract_adrecp,
          wa_advrecpost LIKE LINE OF it_advrecpost.

    DATA: it_matdslgstpost TYPE TABLE OF zmm_rabill_pay_mat_dsl_gstpost,
          wa_matdslgstpost LIKE LINE OF it_matdslgstpost.

*    DATA: lv_r     TYPE c LENGTH 1,
*          lv_poval TYPE zchar5.


    DATA: lv_r      TYPE c LENGTH 1,
          lv_poval  TYPE zchar5,##NO_TEXT
          l_wthamt  TYPE zchar25 VALUE 'WithHeld amount',##NO_TEXT
          l_retamt  TYPE zchar25 VALUE 'Retention amount',##NO_TEXT
          l_holdrel TYPE zchar25 VALUE 'Hold amount release',##NO_TEXT
          l_advrec  TYPE zchar25 VALUE 'Advance Recovery',##NO_TEXT
          l_tdspay  TYPE zchar25 VALUE 'TDS Payable'.##NO_TEXT
    DATA : it_error_log TYPE TABLE OF zmm_pay_abs_log,
           wa_error_log TYPE zmm_pay_abs_log,
           lv_sr_no     TYPE zmm_pay_abs_log-sr_no.


    DELETE FROM zmm_pay_abs_log whERE sr_no is noT iNITIAL.
    lt_data = lhc_buffer=>mt_buffer.


    DATA(sydatum1) = xco_cp=>sy->date( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.
    DATA(syuzeit1) = xco_cp=>sy->time( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.

    DATA sydatum TYPE c LENGTH 8.
    DATA syuzeit TYPE c LENGTH 8.

    CONCATENATE sydatum1+0(4) sydatum1+5(2) sydatum1+8(2) INTO sydatum.
    CONCATENATE syuzeit1+0(2) syuzeit1+3(2) syuzeit1+6(2) INTO syuzeit.

    READ TABLE lt_data INTO DATA(wa_data) INDEX 1.



    IF sy-subrc EQ 0.
      wa_buffer-rabillno = wa_data-rabillno.
      wa_buffer-flag = wa_data-flag.
    ENDIF.
***************************************Miro Posting*********************************************************
*    lv_r = wa_buffer-rabillno+0(1).
    lv_poval = wa_buffer-rabillno+0(5).
    IF  lv_poval CA '/'.
      lv_r = wa_buffer-rabillno+0(1).
      SPLIT wa_buffer-rabillno AT '/' INTO DATA(l_blnk) DATA(l_ponum).
    ELSE.
      lv_r = '0'.
    ENDIF.

    IF sy-subrc IS INITIAL AND wa_buffer-flag IS NOT INITIAL AND wa_buffer-flag = 'P'.

      IF lv_r EQ '0'.

        DATA ls_invoice TYPE STRUCTURE FOR ACTION IMPORT i_supplierinvoicetp~create.
        DATA lt_invoice TYPE TABLE FOR ACTION IMPORT i_supplierinvoicetp~create.

        " The %cid (temporary primary key) has always to be supplied (is omitted in further examples)
        TRY.
            DATA(lv_cid) = cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ).
          CATCH cx_uuid_error.
            "Error handling
            ASSERT 1 = 0.
        ENDTRY.

        IF wa_buffer-rabillno IS NOT INITIAL AND wa_buffer-flag IS NOT INITIAL AND wa_buffer-flag = 'P'.
          SELECT * FROM zmm_rabill_pay_abstract_post
          WHERE rabillno = @wa_buffer-rabillno
          INTO TABLE @it_post.
        ENDIF.

        IF it_post IS NOT INITIAL.

          READ TABLE it_post INTO wa_post INDEX 1.
          CLEAR:wa_post-grossamount.
          DATA:counter                TYPE n LENGTH 6,
               lv_baseamount          TYPE dmbtr,
               whldgtxbaseamtindoccry TYPE dmbtr.

          LOOP AT it_post INTO DATA(wa_amt) WHERE rabillno = wa_post-rabillno.
            counter = counter + 1.
            IF wa_amt-grossamount IS INITIAL.
              wa_amt-grossamount = wa_amt-supplierinvoiceamount.
            ENDIF.
            wa_post-grossamount = wa_amt-grossamount + wa_post-grossamount.
            wa_amt-counter = counter.
            MODIFY it_post FROM wa_amt TRANSPORTING counter.
            CLEAR:wa_amt.
          ENDLOOP.

          ls_invoice-%cid                                 = lv_cid.
          ls_invoice-%param-supplierinvoiceiscreditmemo   = abap_false.
          ls_invoice-%param-companycode                   = wa_post-companycode.
          ls_invoice-%param-invoicingparty                = wa_post-supplier.
          ls_invoice-%param-postingdate                   = wa_post-postingdate.
          ls_invoice-%param-documentdate                  = wa_post-billdate.
          ls_invoice-%param-documentcurrency              = wa_post-currency.
          ls_invoice-%param-invoicegrossamount            = wa_post-grossamount.
          ls_invoice-%param-taxiscalculatedautomatically  = abap_true.
          ls_invoice-%param-supplierinvoiceidbyinvcgparty = wa_post-vendorinvoice.
          ls_invoice-%param-supplierpostinglineitemtext = wa_post-narration.             """"""""""""""add by sandeep
          ls_invoice-%param-DocumentHeaderText = wa_post-rabillno.
*          IF wa_post-vendorinvoice IS INITIAL.
*            ls_invoice-%param-supplierinvoiceidbyinvcgparty = wa_post-rabillno.
*          ENDIF.

*          IF wa_post-CompanyCode = '1000'.                                     """""""add by sandeep 06.03.25
*            ls_invoice-%param-businesssectioncode = '1829' .
*            ls_invoice-%param-businessplace = 'MH27'.
*            ELSEIF wa_post-CompanyCode = '1100'.
*                ls_invoice-%param-businesssectioncode = '1823' .
*            ls_invoice-%param-businessplace = 'HR06'.                              """"""end
*          endif.
          ls_invoice-%param-businesssectioncode = wa_post-sectioncode.
          ls_invoice-%param-businessplace = wa_post-businessplace.
          ls_invoice-%param-taxdeterminationdate =  sydatum.
          "          ls_invoice-%param-taxdeterminationdate = sy-datlo.
          ls_invoice-%param-paymentblockingreason = 'A'.
          ls_invoice-%param-_itemswithporeference = VALUE #( FOR wa_post1 IN it_post
          ( supplierinvoiceitem         = wa_post1-counter
            purchaseorder = wa_post1-ebeln
            purchaseorderitem = wa_post1-ebelp
            documentcurrency = wa_post1-currency
            supplierinvoiceitemamount   = wa_post1-supplierinvoiceamount
            purchaseorderquantityunit   = wa_post1-unit
            taxcode = wa_post1-taxcode
            serviceentrysheet = wa_post1-ses
            serviceentrysheetitem = wa_post1-sesitem
            quantityinpurchaseorderunit = wa_post1-qty
             ) ).

          """""""""""""""""""""""" Add Withholding Tax Logic by VijayM - 19.02.25 """"""""""""""""""""""""""
          SELECT withholdingtaxtype, withholdingtaxcode  FROM i_supplierwithholdingtax
          WHERE supplier = @wa_post-supplier  AND companycode = @wa_post-companycode AND iswithholdingtaxsubject = 'X'
          INTO TABLE @DATA(lt_supplierwht) .

*          SELECT SINGLE zwith, wtwithcd FROM zmm_scp_tnc_cds1 WHERE ebeln = @wa_post-ebeln
*          INTO @DATA(wa_tnc) .

          SELECT SINGLE
         SUM( CASE WHEN itm_code = 'GTBQ' THEN thisbill ELSE 0 END ) AS gtbq,
         SUM( CASE WHEN itm_code = 'REMB' THEN thisbill ELSE 0 END ) AS admo,
         SUM( CASE WHEN itm_code = 'REMT' THEN thisbill ELSE 0 END ) AS admt,
         SUM( CASE WHEN itm_code = 'REWD' THEN thisbill ELSE 0 END ) AS adwd,
         SUM( CASE WHEN itm_code = 'EWMC' THEN thisbill ELSE 0 END ) AS admc
         FROM zmmt_scp_pa1
         WHERE ra_bill_no = @wa_post-rabillno AND
         itm_code IN ('GTBQ' ,'REMB', 'REMT', 'REWD', 'EWMC')
         INTO @DATA(result).

          IF result IS NOT INITIAL.
*            lv_baseamount = result-gtbq - result-admo - result-admt - result-adwd - result-admc.
            lv_baseamount = result-gtbq - ( result-admo + result-admt + result-adwd + result-admc ).
          ENDIF.

          IF   lv_baseamount > 0.
*            SELECT SINGLE zwith, wtwithcd FROM zmm_scp_tnc_cds1 WHERE ebeln = @wa_post-ebeln
*                 INTO @DATA(wa_tnc) .

            SELECT SINGLE tds_code, tds_type FROM zmmt_scp_pa_h1 WHERE  ra_bill_no = @wa_buffer-rabillno
           INTO @DATA(wa_tds) .
          ENDIF.
          ls_invoice-%param-_withholdingtaxes = VALUE #( FOR wa_supplierwht IN lt_supplierwht
           (
              withholdingtaxtype = wa_supplierwht-withholdingtaxtype
              withholdingtaxcode = COND #(
                                   WHEN wa_supplierwht-withholdingtaxtype = wa_tds-tds_type
                                   AND  wa_supplierwht-withholdingtaxcode = wa_tds-tds_code
                                   THEN wa_supplierwht-withholdingtaxcode
                                   ELSE ''   )
              documentcurrency =  wa_post-currency
              whldgtxbaseamtindoccry = COND #(
                                       WHEN wa_supplierwht-withholdingtaxtype = wa_tds-tds_type
                                       AND wa_supplierwht-withholdingtaxcode = wa_tds-tds_code
                                       THEN lv_baseamount
                                       ELSE ''   )
*                                               mnllyenteredwhldgtxamtindoccry = ''
*                                              WhldgTaxBaseIsEnteredManually = abap_true
*                                              WhldgTaxIsEnteredManually = abap_true
                                       )
                                        ) .


          """""""""""""""""""""""" End Withholding Tax Logic by VijayM - 19.02.25 """"""""""""""""""""""""""

          INSERT ls_invoice INTO TABLE lt_invoice.
          CLEAR:wa_post,wa_tds,result,lv_baseamount.
          "Register the action
          MODIFY ENTITIES OF i_supplierinvoicetp   ##NO_PRIVILEGED
          ENTITY supplierinvoice
          EXECUTE create FROM lt_invoice
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported)
          MAPPED DATA(ls_mapped).


********************************************************************** vp

          IF ls_reported IS NOT INITIAL.
            DATA(lt_supplier_error) = ls_reported-supplierinvoice.
            LOOP AT lt_supplier_error ASSIGNING FIELD-SYMBOL(<ls_supplier_error>).
              DATA(lv_message_id) = <ls_supplier_error>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number) = <ls_supplier_error>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text)   = <ls_supplier_error>-%msg->if_message~get_text( ).
              DATA(lv_message_type)   = <ls_supplier_error>-%msg->if_t100_dyn_msg~msgty .

*              CASE lv_message_type.
*                WHEN 'E'. " Error
              " Add to error log or raise exception
              CONCATENATE  lv_message_text lv_message_id lv_message_number
              INTO  DATA(msg_ses) SEPARATED BY ' ' .

              IF lv_message_type EQ 'E'.
                APPEND VALUE #(
    %msg = new_message(
            id       = 'ZMSG'
            number   = '001'
            v1       = msg_ses
            severity = if_abap_behv_message=>severity-error )
  ) TO reported-zmm_payabstract.
                EXIT.
              ENDIF.
*
*
**                  APPEND VALUE #(  %state_area        = 'Error'
**                                   %msg              = new_message_with_text(
**                                                               text   = lv_res
**                                                               severity = if_abap_behv_message=>severity-error )
**                                %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*              IF lv_message_type EQ 'E'.
*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type.
*                wa_error_log-error_desc = lv_message_text.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
*                CLEAR : wa_error_log.
*              ENDIF.
**                  EXIT .
**              ENDCASE.

            ENDLOOP.
*            MODIFY zmm_pay_abs_log frOM tABLE @it_error_log.
          ENDIF.
**********************************************************************vp
        ENDIF.

***************************added on 28.08.2023 GL Posting******************************************************
        CLEAR: counter.
        DATA: lv_totalsuppamt TYPE zmm_rabill_pay_abstract_glpost-thisbill.
        DATA: lv_glcode TYPE c LENGTH 20.

        SELECT * FROM zmm_rabill_pay_abstract_glpost
        WHERE rabillno = @wa_buffer-rabillno
        AND   thisbill <> '0.00'
        INTO TABLE @it_glpost.

        IF it_glpost IS NOT INITIAL.

          READ TABLE it_glpost INTO wa_glpost INDEX 1.

          SELECT SINGLE reconciliationaccount FROM zmm_supp_gl WHERE supplier = @wa_glpost-supplier INTO @DATA(supplier_gl) .

          DATA: lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.

          LOOP AT it_glpost INTO DATA(wa_glamt) WHERE rabillno = wa_glpost-rabillno.
            counter = counter + 1.
            lv_totalsuppamt = lv_totalsuppamt + wa_glamt-thisbill.
            wa_glamt-counter = counter.
            wa_glamt-thisbill = wa_glamt-thisbill * ( -1 ).
            lv_glcode = | { '00' } | && | { wa_glamt-gl_code } |.
            CONDENSE lv_glcode NO-GAPS.
            wa_glamt-gl_code = lv_glcode.
            CONDENSE wa_glamt-gl_code NO-GAPS.
            MODIFY it_glpost FROM wa_glamt TRANSPORTING counter gl_code thisbill.
            CLEAR:wa_glamt,lv_glcode.
          ENDLOOP.

          counter = counter + 1.

          DATA(wa_glsupp) = wa_glpost.
          wa_glsupp-counter = counter.
          wa_glsupp-gl_code = supplier_gl.
          wa_glsupp-thisbill = lv_totalsuppamt.
          wa_glsupp-specialgl = ''.
          wa_glsupp-remarks = l_wthamt."'With Held amount'.  ##NO_TEXT
          APPEND wa_glsupp TO it_glpost.  ##NO_TEXT

          APPEND INITIAL LINE TO lt_je_deep ASSIGNING FIELD-SYMBOL(<je_deep>).
          <je_deep>-%cid = lv_cid.
          <je_deep>-%param = VALUE #(
           companycode = wa_glpost-companycode "'1000' " Success
           documentreferenceid = wa_glpost-vendorinvoice "'BKPFF'
           createdbyuser = sy-uname
           businesstransactiontype = 'RFBU'
           accountingdocumenttype = 'KA'
           documentdate = wa_glpost-billdate "sy-datlo
           postingdate = wa_glpost-postingdate "sy-datlo
           accountingdocumentheadertext = wa_buffer-rabillno  "l_wthamt"'With Held amount'  ##NO_TEXT


***          _glitems = VALUE #( FOR wa_glpost1 IN it_glpost
***
***                               (              glaccountlineitem              = wa_glpost1-counter
***                                              documentitemtext               = wa_glpost1-remarks
***                                              glaccount                      = wa_glpost1-gl_code
***                                              profitcenter                   = wa_glpost1-profitcenter
***                                              businessplace                  = wa_glpost1-businessplace
***                                             _currencyamount                  = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_glpost1-thisbill currency = 'INR' ) )
***                                              )
***                                        )

          _apitems =  VALUE #( FOR wa_glpost1 IN it_glpost (
                                              glaccountlineitem  = wa_glpost1-counter
                                              glaccount          = wa_glpost1-gl_code
                                              documentitemtext   = wa_glpost1-remarks
                                              supplier           = wa_glpost1-supplier
                                              businessplace      = wa_glpost1-businessplace
                                              profitcenter       = wa_glpost1-profitcenter
                                              specialglcode      = wa_glpost1-specialgl
                                              businesssectioncode = wa_glpost1-sectioncode      ""Added on 6.11.2025
**                                              TaxCode            = 'AC'
                                              _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_glpost1-thisbill  currency = 'INR' ) )
                                              )
                                        )
                                ) .
          MODIFY ENTITIES OF i_journalentrytp    ##NO_PRIVILEGED
           ENTITY journalentry
           EXECUTE post FROM lt_je_deep
           FAILED DATA(ls_failed_deep)
           REPORTED DATA(ls_reported_deep)
           MAPPED DATA(ls_mapped_deep).


**********VP
          IF ls_reported_deep IS NOT INITIAL.
            DATA(lt_journal_error) = ls_reported_deep-journalentry.
            LOOP AT lt_journal_error ASSIGNING FIELD-SYMBOL(<ls_journal_error>).
              DATA(lv_message_id_j) = <ls_journal_error>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number_j) = <ls_journal_error>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text_j)   = <ls_journal_error>-%msg->if_message~get_text( ).
              DATA(lv_message_type_j)   = <ls_journal_error>-%msg->if_t100_dyn_msg~msgty .

              " Add to error log or raise exception
              CONCATENATE  lv_message_text_j lv_message_id_j lv_message_number_j
              INTO  DATA(msg_ses_j) SEPARATED BY ' ' .

              DATA(lv_res_j) = msg_ses_j.
              IF lv_message_type_j EQ 'E'.

                APPEND VALUE #(
    %msg = new_message(
            id       = 'ZMSG'
            number   = '001'
            v1       = lv_res_j
            severity = if_abap_behv_message=>severity-error )
  ) TO reported-zmm_payabstract.
                EXIT.


*                APPEND VALUE #( %key                = <ls_journal_error>-%key  ) TO failed-zmm_payabstract .
*                APPEND VALUE #( %key                = <ls_journal_error>-%key
*                                %state_area        = 'Error JOURNAL'
*                                 %msg              = new_message_with_text(
*                                                             text   = lv_res_j
*                                                             severity = if_abap_behv_message=>severity-error )
*                              %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*
*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type_j.
*                wa_error_log-error_desc = lv_message_text_j.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
*                CLEAR : wa_error_log.
*                EXIT.
              ENDIF.
            ENDLOOP.

*            MODIFY zmm_pay_abs_log frOM tABLE @it_error_log.

          ENDIF.


*          IF ls_failed_deep IS NOT INITIAL.
*            LOOP AT ls_reported_deep-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
*              DATA(lv_result) = <ls_reported_deep>-%msg->if_message~get_text( ).
**              ...  APPEND VALUE #( %key                = wa_buffer-key ) TO failed-zmm_payabstract .
*              APPEND VALUE #(
**                   %tky                = wa_buffer-key
*                         %state_area        = 'Error'
*                          %msg              = new_message_with_text(
*                                                      text   = lv_result
*                                                      severity = if_abap_behv_message=>severity-error )
*                       %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*
*
*            ENDLOOP.
*          ELSE.
*          ENDIF.
**********************************************************************VP
        ENDIF.
******************************end 28.08.2023************************************************************

***************************added on 03.01.2025 GL Posting - REWO - RT***********************************
        CLEAR: counter,lv_totalsuppamt,lv_glcode,lt_je_deep[].
*        DATA: lv_totalsuppamt TYPE zmm_rabill_pay_abstract_glpost-thisbill.
*        DATA: lv_glcode TYPE c LENGTH 20.

        SELECT * FROM zmm_rabill_pay_abstract_gl_rt
        WHERE rabillno = @wa_buffer-rabillno
        AND   thisbill <> '0.00'
        INTO TABLE @it_glpost.

        IF it_glpost IS NOT INITIAL.

          READ TABLE it_glpost INTO wa_glpost INDEX 1.

          SELECT SINGLE reconciliationaccount FROM zmm_supp_gl WHERE supplier = @wa_glpost-supplier INTO @supplier_gl .

*          DATA: lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.

          LOOP AT it_glpost INTO wa_glamt WHERE rabillno = wa_glpost-rabillno.
            counter = counter + 1.
            lv_totalsuppamt = lv_totalsuppamt + wa_glamt-thisbill.
            wa_glamt-counter = counter.
            wa_glamt-thisbill = wa_glamt-thisbill * ( -1 ).
            lv_glcode = | { '00' } | && | { wa_glamt-gl_code } |.
            CONDENSE lv_glcode NO-GAPS.
            wa_glamt-gl_code = lv_glcode.
            CONDENSE wa_glamt-gl_code NO-GAPS.
            MODIFY it_glpost FROM wa_glamt TRANSPORTING counter gl_code thisbill.
            CLEAR:wa_glamt,lv_glcode.
          ENDLOOP.

          counter = counter + 1.

          wa_glsupp = wa_glpost.
          wa_glsupp-counter = counter.
          wa_glsupp-gl_code = supplier_gl.
          wa_glsupp-thisbill = lv_totalsuppamt.
          wa_glsupp-specialgl = ''.
          wa_glsupp-remarks = l_retamt."'With Held amount'.  ##NO_TEXT
          APPEND wa_glsupp TO it_glpost.  ##NO_TEXT

          APPEND INITIAL LINE TO lt_je_deep ASSIGNING <je_deep>.
          <je_deep>-%cid = lv_cid.
          <je_deep>-%param = VALUE #(
           companycode = wa_glpost-companycode "'1000' " Success
           documentreferenceid = wa_glpost-vendorinvoice "'BKPFF'
           createdbyuser = sy-uname
           businesstransactiontype = 'RFBU'
*           accountingdocumenttype = 'KA'
           accountingdocumenttype = 'RT'
           documentdate = wa_glpost-billdate "sy-datlo
           postingdate = wa_glpost-postingdate "sy-datlo
           accountingdocumentheadertext = wa_buffer-rabillno "l_retamt"'With Held amount'  ##NO_TEXT


***          _glitems = VALUE #( FOR wa_glpost1 IN it_glpost
***
***                               (              glaccountlineitem              = wa_glpost1-counter
***                                              documentitemtext               = wa_glpost1-remarks
***                                              glaccount                      = wa_glpost1-gl_code
***                                              profitcenter                   = wa_glpost1-profitcenter
***                                              businessplace                  = wa_glpost1-businessplace
***                                             _currencyamount                  = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_glpost1-thisbill currency = 'INR' ) )
***                                              )
***                                        )

          _apitems =  VALUE #( FOR wa_glpost1 IN it_glpost (
                                              glaccountlineitem  = wa_glpost1-counter
                                              glaccount          = wa_glpost1-gl_code
                                              documentitemtext   = wa_glpost1-remarks
                                              supplier           = wa_glpost1-supplier
                                              businessplace      = wa_glpost1-businessplace
                                              profitcenter       = wa_glpost1-profitcenter
                                              specialglcode      = wa_glpost1-specialgl
                                              businesssectioncode = wa_glpost1-sectioncode       ""Added on 6.11.2025
**                                              TaxCode            = 'AC'
                                              _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_glpost1-thisbill  currency = 'INR' ) )
                                              )
                                        )
                                ) .
          MODIFY ENTITIES OF i_journalentrytp    ##NO_PRIVILEGED
           ENTITY journalentry
           EXECUTE post FROM lt_je_deep
           FAILED DATA(ls_failed_deep11)
           REPORTED DATA(ls_reported_deep11)
           MAPPED DATA(ls_mapped_deep11).

**********vp

          IF ls_reported_deep11 IS NOT INITIAL.
            DATA(lt_journal_error1) = ls_reported_deep11-journalentry.
            LOOP AT lt_journal_error1 ASSIGNING FIELD-SYMBOL(<ls_journal_error1>).
              DATA(lv_message_id_j1) = <ls_journal_error1>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number_j1) = <ls_journal_error1>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text_j1)   = <ls_journal_error1>-%msg->if_message~get_text( ).
              DATA(lv_message_type_j1)   = <ls_journal_error1>-%msg->if_t100_dyn_msg~msgty .

              " Add to error log or raise exception
              CONCATENATE  lv_message_text_j1 lv_message_id_j1 lv_message_number_j1
              INTO  DATA(msg_ses_j1) SEPARATED BY ' ' .

              DATA(lv_res_j1) = msg_ses_j1.

              IF lv_message_type_j1 EQ 'E'.

                APPEND VALUE #(
    %msg = new_message(
            id       = 'ZMSG'
            number   = '001'
            v1       = lv_res_j1
            severity = if_abap_behv_message=>severity-error )
  ) TO reported-zmm_payabstract.
                EXIT.

*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type_j1.
*                wa_error_log-error_desc = lv_message_text_j1.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
*                CLEAR : wa_error_log.
              ENDIF.
            ENDLOOP.
*            MODIFY zmm_pay_abs_log frOM tABLE @it_error_log.

          ENDIF.

*          IF ls_failed_deep11 IS NOT INITIAL.
*            LOOP AT ls_reported_deep11-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep11>).
*              DATA(lv_result11) = <ls_reported_deep11>-%msg->if_message~get_text( ).
**              ...  APPEND VALUE #( %key                = wa_buffer-key ) TO failed-zmm_payabstract .
*              APPEND VALUE #(
**                   %tky                = wa_buffer-key
*                         %state_area        = 'Error'
*                          %msg              = new_message_with_text(
*                                                      text   = lv_result11
*                                                      severity = if_abap_behv_message=>severity-error )
*                       %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*
*
*            ENDLOOP.
*          ELSE.
*          ENDIF.
*********vp
        ENDIF.
******************************end  03.01.2025 GL Posting - REWO - RT************************************


*******************added on 22.09.2023 Material and DieselPosting***************************************
        CLEAR: counter.
        DATA: lv_totalsuppamt3 TYPE zmm_rabill_pay_mat_dsl_post-thisbill.
        DATA: lv_glcode3 TYPE c LENGTH 20.
        DATA: taxrate TYPE zmm_rabill_pay_mat_dsl_post-thisbill.

        SELECT * FROM zmm_rabill_pay_mat_dsl_post
        WHERE rabillno = @wa_buffer-rabillno
        AND   thisbill <> '0.00'
        INTO TABLE @it_matdslpost.

        IF it_matdslpost IS NOT INITIAL.

          READ TABLE it_matdslpost INTO wa_matdslpost INDEX 1.

          SELECT SINGLE reconciliationaccount FROM zmm_supp_gl WHERE supplier = @wa_matdslpost-supplier INTO @DATA(supplier_gl1) .

          DATA: lt_je_deep3 TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.

          LOOP AT it_matdslpost INTO DATA(wa_matdslamt) WHERE rabillno = wa_matdslpost-rabillno.
            counter = counter + 1.
            lv_totalsuppamt3 = lv_totalsuppamt3 + wa_matdslamt-thisbill.
            wa_matdslamt-counter = counter.
            wa_matdslamt-thisbill = wa_matdslamt-thisbill * ( -1 ).
            lv_glcode3 = | { '00' } | && | { wa_matdslamt-gl_code } |.
            CONDENSE lv_glcode3 NO-GAPS.
            wa_matdslamt-gl_code = lv_glcode3.
            CONDENSE wa_matdslamt-gl_code NO-GAPS.
            MODIFY it_matdslpost FROM wa_matdslamt TRANSPORTING counter gl_code thisbill.
            CLEAR:wa_matdslamt,lv_glcode3.
          ENDLOOP.

*          taxrate = ( lv_totalsuppamt3 * wa_matdslpost-rate ) / 100. //for calculating GST
*
*          lv_totalsuppamt3 = lv_totalsuppamt3 + taxrate. "* (  -1 ).

          counter = counter + 1.

          APPEND INITIAL LINE TO lt_je_deep3 ASSIGNING FIELD-SYMBOL(<je_deep3>).
          <je_deep3>-%cid = lv_cid.
          <je_deep3>-%param = VALUE #(
           companycode = wa_matdslpost-companycode "'1000' " Success
           documentreferenceid = wa_matdslpost-vendorinvoice "'BKPFF'
           createdbyuser = sy-uname
           businesstransactiontype = 'RFBU'
           accountingdocumenttype = 'KA'
           documentdate = wa_matdslpost-billdate "sy-datlo
           postingdate = wa_matdslpost-postingdate "sy-datlo
*           taxdeterminationdate = sy-datlo "added on 29.09.2023
           accountingdocumentheadertext =  wa_buffer-rabillno "'Deduction'  ##NO_TEXT


          _glitems = VALUE #( FOR wa_matdslpost1 IN it_matdslpost

                               (
                                               glaccountlineitem              = wa_matdslpost1-counter
                                              documentitemtext               = wa_matdslpost1-remarks
                                              glaccount                      = wa_matdslpost1-gl_code
                                              profitcenter                   = wa_matdslpost1-profitcenter
                                              businessplace                  = wa_matdslpost1-businessplace
                                              wbselement                     = wa_matdslpost1-projectelement
*                                              taxcode                        = wa_matdslpost1-taxcode "added on 29.09.2023
                                             _currencyamount                  = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_matdslpost1-thisbill currency = 'INR' ) )
                                              )
                                        )


          _apitems =  VALUE #(  (

                                              glaccountlineitem               = counter
                                              glaccount = supplier_gl1"'0021100000'
                                              supplier = wa_matdslpost-supplier
                                              businessplace = wa_matdslpost-businessplace
                                              profitcenter = wa_matdslpost-profitcenter
                                              businesssectioncode = wa_matdslpost-sectioncode      ""Added on 6.11.2025
*                                              taxcode      = wa_matdslpost-taxcode
                                              _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = lv_totalsuppamt3  currency = 'INR' ) )
                                              )
                                        )
                                ) .

          MODIFY ENTITIES OF i_journalentrytp   ##NO_PRIVILEGED
           ENTITY journalentry
           EXECUTE post FROM lt_je_deep3
           FAILED DATA(ls_failed_deep3)
           REPORTED DATA(ls_reported_deep3)
           MAPPED DATA(ls_mapped_deep3).
***********vp
          IF ls_reported_deep3 IS NOT INITIAL.
            DATA(lt_journal_error2) = ls_reported_deep3-journalentry.
            LOOP AT lt_journal_error2 ASSIGNING FIELD-SYMBOL(<ls_journal_error2>).
              DATA(lv_message_id_j2) = <ls_journal_error2>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number_j2) = <ls_journal_error2>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text_j2)   = <ls_journal_error2>-%msg->if_message~get_text( ).
              DATA(lv_message_type_j2)   = <ls_journal_error2>-%msg->if_t100_dyn_msg~msgty .

              " Add to error log or raise exception
              CONCATENATE  lv_message_text_j2 lv_message_id_j2 lv_message_number_j2
              INTO  DATA(msg_ses_j2) SEPARATED BY ' ' .

              DATA(lv_res_j2) = msg_ses_j2.

              IF lv_message_type_j2 EQ 'E'.


                APPEND VALUE #(
    %msg = new_message(
            id       = 'ZMSG'
            number   = '001'
            v1       = lv_res_j2
            severity = if_abap_behv_message=>severity-error )
  ) TO reported-zmm_payabstract.
                EXIT.

*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type_j2.
*                wa_error_log-error_desc = lv_message_text_j2.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
*                CLEAR : wa_error_log.
              ENDIF.
            ENDLOOP.
*            MODIFY zmm_pay_abs_log frOM tABLE @it_error_log.

          ENDIF.

*          IF ls_failed_deep3 IS NOT INITIAL.
*            LOOP AT ls_reported_deep3-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep3>).
*              DATA(lv_result3) = <ls_reported_deep3>-%msg->if_message~get_text( ).
*
**              APPEND VALUE #( %key                = wa_buffer-key ) TO failed-zmm_payabstract .
*              APPEND VALUE #(
**              %key                = wa_buffer-key
*                              %state_area        = 'Error'
*                               %msg              = new_message_with_text(
*                                                           text   = lv_result3
*                                                           severity = if_abap_behv_message=>severity-error )
*                            %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*              ...
*            ENDLOOP.
*          ELSE.
*          ENDIF.
***********vp
        ENDIF.


*********************added on 23.09.2023 Advance Recovery Posting*************************************************
        CLEAR: counter.
        DATA: lv_totalsuppamt2 TYPE zmm_rabill_pay_abstract_adrecp-thisbill.
        DATA: lv_totalamt TYPE zmm_rabill_pay_abstract_adrecp-thisbill.
        DATA: lv_glcode2 TYPE c LENGTH 20.

        SELECT * FROM zmm_rabill_pay_abstract_adrecp
        WHERE rabillno = @wa_buffer-rabillno
        AND   thisbill <> '0.00'
        INTO TABLE @it_advrecpost.

        IF it_advrecpost IS NOT INITIAL.

          READ TABLE it_advrecpost INTO wa_advrecpost INDEX 1.
          SELECT SINGLE reconciliationaccount FROM zmm_supp_gl WHERE supplier = @wa_advrecpost-supplier INTO @DATA(supplier_gl3) .
          DATA: lt_je_deep2 TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.

          LOOP AT it_advrecpost INTO DATA(wa_advrecamt) WHERE rabillno = wa_advrecpost-rabillno.
            counter = counter + 1.
            lv_totalsuppamt2 = lv_totalsuppamt2 + wa_advrecamt-thisbill.
            wa_advrecamt-counter = counter.
*            wa_advrecamt-thisbill = wa_advrecamt-thisbill * ( -1 ).
            lv_glcode2 = | { '00' } | && | { wa_advrecamt-gl_code } |.
            CONDENSE lv_glcode2 NO-GAPS.
            wa_advrecamt-gl_code = lv_glcode2.
            CONDENSE wa_advrecamt-gl_code NO-GAPS.
            CLEAR:lv_glcode2.
            lv_glcode2 = | { '00' } | && | { wa_advrecamt-headergl } |.
            CONDENSE lv_glcode2 NO-GAPS.
            wa_advrecamt-headergl = lv_glcode2.
            CONDENSE wa_advrecamt-headergl NO-GAPS.
            MODIFY it_advrecpost FROM wa_advrecamt TRANSPORTING counter gl_code headergl. "thisbill.
            CLEAR:wa_advrecamt,lv_glcode2.
          ENDLOOP.

          counter = counter + 1.
          lv_totalsuppamt2 = lv_totalsuppamt2 * ( -1 ).


          DATA(wa_glsupp1) = wa_advrecpost.
          wa_glsupp1-counter = counter.
          wa_glsupp1-gl_code = supplier_gl3.
          wa_glsupp1-thisbill = lv_totalsuppamt2.
          wa_glsupp1-specialgl = ''.
          wa_glsupp1-remarks = l_holdrel."'Hold amount release'.    ##NO_TEXT
          APPEND wa_glsupp1 TO it_advrecpost.  ##NO_TEXT


          APPEND INITIAL LINE TO lt_je_deep2 ASSIGNING FIELD-SYMBOL(<je_deep2>).
          <je_deep2>-%cid = lv_cid.
          <je_deep2>-%param = VALUE #(
           companycode = wa_advrecpost-companycode "'1000' " Success
           documentreferenceid = wa_advrecpost-vendorinvoice "'BKPFF'
           createdbyuser = sy-uname
           businesstransactiontype = 'RFBU'
           accountingdocumenttype = 'KA'
           documentdate = wa_advrecpost-billdate "sy-datlo
           postingdate = wa_advrecpost-postingdate "sy-datlo
           taxdeterminationdate  = sydatum
           accountingdocumentheadertext = wa_buffer-rabillno "'Hold amount releases'    ##NO_TEXT

          _apitems =  VALUE #(  FOR wa_advrecpost1 IN it_advrecpost (
                                              glaccountlineitem               = wa_advrecpost1-counter
                                              supplier = wa_advrecpost1-supplier
                                              businessplace = wa_advrecpost1-businessplace
                                              profitcenter = wa_advrecpost1-profitcenter
                                              glaccount                      = wa_advrecpost1-gl_code
                                              documentitemtext               = wa_advrecpost1-remarks
*                                              housebankaccount = wa_advrecpost-accountid
                                              specialglcode = wa_advrecpost1-specialgl
                                              businesssectioncode = wa_advrecpost1-sectioncode       ""Added on 6.11.2025
*                                              taxcode       = 'ZN'
                                              _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_advrecpost1-thisbill  currency = 'INR' ) )
                                              )
                                        )

                                ) .

          MODIFY ENTITIES OF i_journalentrytp   ##NO_PRIVILEGED
           ENTITY journalentry
           EXECUTE post FROM lt_je_deep2
           FAILED DATA(ls_failed_deep2)
           REPORTED DATA(ls_reported_deep2)
           MAPPED DATA(ls_mapped_deep2).

*******************vp
          IF ls_reported_deep2 IS NOT INITIAL.

            DATA(lt_journal_error3) = ls_reported_deep2-journalentry.
            LOOP AT lt_journal_error3 ASSIGNING FIELD-SYMBOL(<ls_journal_error3>).
              DATA(lv_message_id_j3) = <ls_journal_error3>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number_j3) = <ls_journal_error3>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text_j3)   = <ls_journal_error3>-%msg->if_message~get_text( ).
              DATA(lv_message_type_j3)   = <ls_journal_error3>-%msg->if_t100_dyn_msg~msgty .

              " Add to error log or raise exception
              CONCATENATE  lv_message_text_j3 lv_message_id_j3 lv_message_number_j3
              INTO  DATA(msg_ses_j3) SEPARATED BY ' ' .

              DATA(lv_res_j3) = msg_ses_j3.

              IF lv_message_type_j3 EQ 'E'.
                APPEND VALUE #(
%msg = new_message(
id       = 'ZMSG'
number   = '001'
v1       = lv_res_j3
severity = if_abap_behv_message=>severity-error )
) TO reported-zmm_payabstract.
                EXIT.
*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type_j3.
*                wa_error_log-error_desc = lv_message_text_j3.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
*
*                CLEAR : wa_error_log.
              ENDIF.
            ENDLOOP.
*            MODIFY  zmm_pay_abs_log frOM tABLE @it_error_log.




*            LOOP AT ls_reported_deep2-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep2>).
*              DATA(lv_result2) = <ls_reported_deep2>-%msg->if_message~get_text( ).
*
**              APPEND VALUE #( %key                = wa_buffer-key ) TO failed-zmm_payabstract .
*              APPEND VALUE #(
**              %key                = wa_buffer-key
*                              %state_area        = 'Error'
*                               %msg              = new_message_with_text(
*                                                           text   = lv_result2
*                                                           severity = if_abap_behv_message=>severity-error )
*                            %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*              ...
*            ENDLOOP.

          ENDIF.
**********vp
        ENDIF.
**********************************************************************************************
***************************************** Recovery Posting *************************************** 11.09.2024 by SJ
        CLEAR: counter.
        DATA: lv_totalsuppamt_n TYPE zmm_rabill_pay_abstract_adpost-thisbill.
        DATA: lv_glcode_n TYPE c LENGTH 20.
        DATA: count1 TYPE n LENGTH 6.

        SELECT * FROM zmm_rabill_pay_abstract_recov
        WHERE rabillno = @wa_buffer-rabillno
        AND   thisbill <> '0.00'
        AND itm_code NE 'TDSA'
        INTO TABLE @it_recpost.

        DELETE it_recpost WHERE taxcode IS INITIAL.
        IF it_recpost IS NOT INITIAL.

          READ TABLE it_recpost INTO wa_recpost INDEX 1.

          SELECT SINGLE Rabillno  , thisbill FROM  zmm_rabill_pay_abstract_recov  WHERE itm_code = 'TDSA' AND rabillno = @wa_buffer-rabillno INTO @DATA(wa_rectds).
          SELECT SINGLE reconciliationaccount FROM zmm_supp_gl WHERE supplier = @wa_recpost-supplier INTO @DATA(supplier_gl4) .
          DATA: lt_je_deep_n TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.

          LOOP AT it_recpost INTO DATA(wa_recamt) WHERE rabillno = wa_recpost-rabillno.
            counter = counter + 1.
            lv_totalsuppamt_n = lv_totalsuppamt_n + wa_recamt-thisbill.
            wa_recamt-counter = counter.
            wa_recamt-thisbill = wa_recamt-thisbill * ( -1 ).
            lv_glcode_n = | { '00' } | && | { wa_recamt-gl_code } |.
            CONDENSE lv_glcode_n NO-GAPS.
            wa_recamt-gl_code = lv_glcode_n.
            CONDENSE wa_recamt-gl_code NO-GAPS.
            CLEAR:lv_glcode_n.
            lv_glcode_n = | { '00' } | && | { wa_recpost-headergl } |.
            CONDENSE lv_glcode_n NO-GAPS.
            wa_recamt-headergl = lv_glcode_n.
            wa_recamt-taxcode = wa_recamt-taxcode.
            CONDENSE wa_recamt-headergl NO-GAPS.
            MODIFY it_recpost FROM wa_recamt TRANSPORTING counter gl_code headergl thisbill taxcode.
            CLEAR:wa_recamt,lv_glcode_n.
          ENDLOOP.
          lv_totalsuppamt_n = lv_totalsuppamt_n - wa_rectds-thisbill.

          counter = counter + 1.
          count1 = counter + 1.

          DATA(wa_supp1) =  wa_recpost.
          wa_supp1-thisbill =  lv_totalsuppamt_n.
          wa_supp1-counter =  counter  .
          wa_supp1-specialgl = ''  .
          wa_supp1-gl_code = supplier_gl4.
          wa_supp1-remarks = l_advrec."'Advance Recovery'  .     ##NO_TEXT
          APPEND  wa_supp1 TO it_recpost .  ##NO_TEXT
          CONDENSE count1 NO-GAPS.
          APPEND INITIAL LINE TO lt_je_deep_n ASSIGNING FIELD-SYMBOL(<je_deep_n>).
          <je_deep_n>-%cid = lv_cid.
          <je_deep_n>-%param = VALUE #(
           companycode = wa_recpost-companycode "'1000' " Success
           documentreferenceid = wa_recpost-vendorinvoice "'BKPFF'
           createdbyuser = sy-uname
           businesstransactiontype = 'RFBU'
           accountingdocumenttype = 'KA'
           documentdate = wa_recpost-billdate "sy-datlo
           postingdate = wa_recpost-postingdate "sy-datlo
           taxdeterminationdate  = sydatum
           accountingdocumentheadertext = wa_buffer-rabillno "'Advance Recovery'  ##NO_TEXT

******************************************************************************************* VP
*          _glitems = VALUE #(
*
*                               (              glaccountlineitem              = count1
*                                              documentitemtext               = wa_rectds-remarks
**                                              glaccount                      = wa_rectds-gl_code
*                                              profitcenter                   = wa_rectds-profitcenter
*                                              businessplace                  = wa_rectds-businessplace
**                                              housebank                      = wa_rectds-housebankid
**                                              housebankaccount               = wa_rectds-accountid
*                                             _currencyamount                  = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_rectds-thisbill currency = 'INR' ) )
*                                              )
*                                        )

********************************************************************** VP
          _apitems =  VALUE #( FOR wa_recpost1 IN it_recpost  (
                                              glaccountlineitem  = wa_recpost1-counter
                                              supplier = wa_recpost1-supplier
                                              businessplace = wa_recpost1-businessplace
                                              profitcenter = wa_recpost1-profitcenter
***                                              housebank    = wa_recpost1-housebankid
***                                              housebankaccount = wa_recpost1-accountid
                                              glaccount = wa_recpost1-gl_code
                                              taxcode = wa_recpost1-taxcode       "" Added on 03.01.25
                                              businesssectioncode = wa_recpost1-sectioncode       ""Added on 6.11.2025
                                              documentitemtext =  wa_recpost1-remarks
                                              specialglcode = wa_recpost1-specialgl
                                              _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_recpost1-thisbill
                                                                           taxbaseamount = wa_recpost1-thisbill currency = 'INR' ) )
                                              )
                                        )
                                ).
***********************"added on 03.01.2025 Advance recovery Posting with TDS********************************************************

*           _taxitems = VALUE #( FOR wa_recpost1 IN it_recpost (
*                                               glaccountlineitem  = wa_recpost1-counter
*                                               withholdingtaxtype = wa_advpost-withholdingtaxtype
*                                               withholdingtaxcode = wa_advpost-withholdingcode
*                                               _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = lv_totalsuppamt1  currency = 'INR' ) )
*                                               )
*                                         ).
****************************************************************************************************************************

          MODIFY ENTITIES OF i_journalentrytp    ##NO_PRIVILEGED
           ENTITY journalentry
           EXECUTE post FROM lt_je_deep_n
           FAILED DATA(ls_failed_deep_n)
           REPORTED DATA(ls_reported_deep_n)
           MAPPED DATA(ls_mapped_deep_n).

*******vp

          IF ls_reported_deep_n IS NOT INITIAL.
            DATA(lt_journal_error4) = ls_reported_deep_n-journalentry.
            LOOP AT lt_journal_error4 ASSIGNING FIELD-SYMBOL(<ls_journal_error4>).
              DATA(lv_message_id_j4) = <ls_journal_error4>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number_j4) = <ls_journal_error4>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text_j4)   = <ls_journal_error4>-%msg->if_message~get_text( ).
              DATA(lv_message_type_j4)   = <ls_journal_error4>-%msg->if_t100_dyn_msg~msgty .

              " Add to error log or raise exception
              CONCATENATE  lv_message_text_j4 lv_message_id_j4 lv_message_number_j4
              INTO  DATA(msg_ses_j4) SEPARATED BY ' ' .

              DATA(lv_res_j4) = msg_ses_j4.
              IF lv_message_type_j4 EQ 'E'.

                APPEND VALUE #(
    %msg = new_message(
            id       = 'ZMSG'
            number   = '001'
            v1       = lv_res_j4
            severity = if_abap_behv_message=>severity-error )
  ) TO reported-zmm_payabstract.
                EXIT.

*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type_j4.
*                wa_error_log-error_desc = lv_message_text_j4.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
              ENDIF.
              CLEAR : wa_error_log.

            ENDLOOP.
*            MODIFY zmm_pay_abs_log frOM tABLE @it_error_log.

          ENDIF.


*          IF ls_failed_deep_n IS NOT INITIAL.
*            LOOP AT ls_reported_deep_n-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep_n>).
*              DATA(lv_resultn) = <ls_reported_deep_n>-%msg->if_message~get_text( ).
**
**
**DATA: ls_failinfo TYPE if_abap_behv=>t_failinfo.
**      ls_failinfo-cause = if_abap_behv=>cause .
**              APPEND VALUE #( %key-rabillno = wa_k-rabillno
***                               %key-ebeln = wa_k-ebeln
***                               %fail-cause =
**                                ) TO failed-zmm_payabstract .
**              APPEND VALUE #( %key                = wa_buffer-key ) TO failed-zmm_payabstract .
*              APPEND VALUE #(
**                              %key  = wa_buffer-key
*
*                              %state_area        = 'Error'
*                               %msg              = new_message_with_text(
*                                                           text   = lv_resultn
*                                                           severity = if_abap_behv_message=>severity-error )
*                            %element-rabillno = if_abap_behv=>mk-on ) TO reported-zmm_payabstract .
*
*              ...
*            ENDLOOP.
*          ELSE.
*          ENDIF.
*************vp
        ENDIF.


******************************added on 18.09.2023 Advance Posting***************************************
      ELSEIF lv_r NE '0'.

        CLEAR: counter.
        DATA: lv_totalsuppamt1 TYPE zmm_rabill_pay_abstract_adpost-thisbill.
        DATA: lv_tdsamt TYPE zmm_rabill_pay_abstract_adpost-thisbill.
        DATA: lv_glcode1 TYPE c LENGTH 20.
        DATA: count TYPE n LENGTH 6.

        SELECT * FROM zmm_rabill_pay_abstract_adpost
        WHERE rabillno = @wa_buffer-rabillno
        AND   thisbill <> '0.00'
        INTO TABLE @it_advpost.

        IF it_advpost IS NOT INITIAL.

*          SELECT SINGLE * FROM zmm_payment_abstract_tds_adv WHERE ra_bill_no = @wa_buffer-rabillno INTO @DATA(lw_adv_tds).
*          IF sy-subrc = 0.
*            lv_tdsamt = ( lw_adv_tds-ztds / 100 ) * lw_adv_tds-amount.
*          ENDIF.


          SELECT SINGLE tax_code , tax_amt FROM zmmt_scp_rab_ad1 WHERE ra_bill_no EQ @wa_buffer-rabillno INTO @DATA(lv_tax).
*
*          SELECT SINGLE thisbill FROM  zmmt_scp_ra_payi WHERE itm_code EQ 'SDIT' AND ra_bill_no EQ @wa_buffer-rabillno INTO @lv_tdsamt.
*          SELECT SINGLE thisbill FROM  zmmt_scp_ra_payi WHERE itm_code EQ 'AMTP' AND ra_bill_no EQ @wa_buffer-rabillno INTO @DATA(lv_totamt).
*          SELECT SINGLE thisbill FROM  zmmt_scp_ra_payi WHERE itm_code EQ 'ACST' AND ra_bill_no EQ @wa_buffer-rabillno INTO @DATA(lv_cgst_amt).
*          SELECT SINGLE thisbill FROM  zmmt_scp_ra_payi WHERE itm_code EQ 'ASGT' AND ra_bill_no EQ @wa_buffer-rabillno INTO @DATA(lv_sgst_amt).
*          SELECT SINGLE thisbill FROM  zmmt_scp_ra_payi WHERE itm_code EQ 'AIGT' AND ra_bill_no EQ @wa_buffer-rabillno INTO @DATA(lv_igstamt).

          DATA:
*                lv_tdsamt   TYPE zmmt_scp_ra_payi-thisbill,
            lv_totamt   TYPE zmmt_scp_ra_payi-thisbill,
            lv_cgst_amt TYPE zmmt_scp_ra_payi-thisbill,
            lv_sgst_amt TYPE zmmt_scp_ra_payi-thisbill,
            lv_igstamt  TYPE zmmt_scp_ra_payi-thisbill,
            lv_cgst_gl  TYPE zmmt_scp_ra_payi-gl_code,
            lv_sgst_gl  TYPE zmmt_scp_ra_payi-gl_code,
            lv_igst_gl  TYPE zmmt_scp_ra_payi-gl_code.

          SELECT itm_code,
                 thisbill,
                 gl_code
            FROM zmmt_scp_ra_payi
            WHERE ra_bill_no = @wa_buffer-rabillno
              AND itm_code   IN ('SDIT', 'AMTP', 'ACST', 'ASGT', 'AIGT')
            INTO TABLE @DATA(lt_items).

          LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<fs>).

            CASE <fs>-itm_code.
              WHEN 'SDIT'.   "TDS
                lv_tdsamt = <fs>-thisbill.
*                lv_cgst_gl = <fs>-gl_code.

              WHEN 'AMTP'.   "Total Amount
                lv_totamt = <fs>-thisbill.
*                 lv_cgst_gl = <fs>-gl_code.

              WHEN 'ACST'.   "CGST
                lv_cgst_amt = <fs>-thisbill.
                lv_cgst_gl = <fs>-gl_code.

              WHEN 'ASGT'.   "SGST
                lv_sgst_amt = <fs>-thisbill.
                lv_sgst_gl = <fs>-gl_code.

              WHEN 'AIGT'.   "IGST
                lv_igstamt = <fs>-thisbill.
                lv_igst_gl = <fs>-gl_code.

            ENDCASE.

          ENDLOOP.

          lv_totamt = lv_totamt * -1 .


          READ TABLE it_advpost INTO wa_advpost INDEX 1.

          DATA: lt_je_deep1 TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.
          counter = 1.
          LOOP AT it_advpost INTO DATA(wa_advamt) WHERE rabillno = wa_advpost-rabillno.
            counter = counter + 1.
            lv_totalsuppamt1 = lv_totalsuppamt1 + wa_advamt-thisbill.
            wa_advamt-counter = counter.
            wa_advamt-thisbill = wa_advamt-thisbill." * ( -1 ).
            lv_glcode1 = | { '00' } | && | { wa_advamt-gl_code } |.
            CONDENSE lv_glcode1 NO-GAPS.
            wa_advamt-gl_code = lv_glcode1.
            CONDENSE wa_advamt-gl_code NO-GAPS.
            CLEAR:lv_glcode1.
            lv_glcode1 = | { '00' } | && | { wa_advpost-headergl } |.
            CONDENSE lv_glcode1 NO-GAPS.
            wa_advamt-headergl = lv_glcode1.
            CONDENSE wa_advamt-headergl NO-GAPS.
            MODIFY it_advpost FROM wa_advamt TRANSPORTING counter gl_code headergl thisbill.
            CLEAR:wa_advamt,lv_glcode1.
          ENDLOOP.
          counter = counter + 1.
          count = counter + 1.

          lv_totalsuppamt1 = lv_totalsuppamt1 - lv_tdsamt.
          lv_totalsuppamt1 = lv_totalsuppamt1 * ( -1 ).
          lv_tdsamt = lv_tdsamt * ( -1 ).
          DATA(wa_advtds) = wa_advpost.
          wa_advtds-thisbill = lv_tdsamt.
          wa_advtds-remarks = l_tdspay."'TDS Payable'.  ##NO_TEXT
          wa_advtds-counter = counter.

          "" Added on 12.03.25 VijayM/KomalP """"
          DATA lv_hkont TYPE hkont.
          SELECT SINGLE hkont FROM zfit_tax_gl WHERE taxcode = @wa_advtds-withholdingtaxtype INTO @lv_hkont.
          IF lv_hkont IS NOT INITIAL.
**          CONCATENATE '00' lv_hkont INTO lv_hkont.
**          CONDENSE lv_hkont.
            wa_advtds-gl_code = lv_hkont.
          ENDIF.

          "" End - Added on 12.03.25 VijayM/KomalP """"

**          wa_advtds-gl_code = '0022800002'.  ##NO_TEXT "" Commented on 11.03.25 VijayM/KomalP

          wa_advtds-specialgl = ''.
*          APPEND wa_advtds TO it_advpost.
          ##NO_TEXT

          SELECT SINGLE tds_code, tds_type FROM zmmt_scp_pa_h1 WHERE  ra_bill_no = @wa_buffer-rabillno
              INTO @DATA(wa_tds1) .

          CONDENSE count NO-GAPS.
          APPEND INITIAL LINE TO lt_je_deep1 ASSIGNING FIELD-SYMBOL(<je_deep1>).
          <je_deep1>-%cid = lv_cid.
          <je_deep1>-%param = VALUE #(
           companycode = wa_advpost-companycode "'1000' " Success

           documentreferenceid = wa_advpost-vendorinvoice "wa_advpost-vendorinvoice "'BKPFF'
           createdbyuser = sy-uname
           businesstransactiontype = 'RFBU'
*           accountingdocumenttype = 'KZ'  """"change 30.07.25 sandeep
           accountingdocumenttype = 'KZ'
           documentdate = wa_advpost-billdate "sy-datlo
           postingdate = wa_advpost-postingdate "sy-datlo
           taxdeterminationdate  = sydatum "sy-datlo
           accountingdocumentheadertext = wa_advpost-rabillno "wa_advpost-rabillno  "'Advance entry'  ##NO_TEXT

          _glitems = VALUE #(

                               (              glaccountlineitem              = 1
                                              documentitemtext               = 'Advance posting'  ##NO_TEXT
                                              glaccount                      = wa_advpost-headergl
                                              profitcenter                   = wa_advpost-profitcenter
                                              businessplace                  = wa_advpost-businessplace
                                              housebank                      = wa_advpost-housebankid
                                              housebankaccount               = wa_advpost-accountid
                                             _currencyamount                  = VALUE #( ( currencyrole = '00'
                                              journalentryitemamount = lv_totamt

*                                               TaxAmount = lv_tax-tax_amt
*                                              TaxBaseAmount = lv_totalsuppamt1
                                               currency = 'INR' ) )
                                              )

                                                         (              glaccountlineitem              = 8
                                              documentitemtext               = 'CGST Tax'  ##NO_TEXT
                                              glaccount                      = lv_cgst_gl "'12600001' "Replace with your CGST GL Account
                                              profitcenter                   = wa_advpost-profitcenter
                                              businessplace                  = wa_advpost-businessplace
                                              housebank                      = wa_advpost-housebankid
                                              housebankaccount               = wa_advpost-accountid
                                              taxcode                        = lv_tax-tax_code

                                              taxitemacctgdocitemref         = 1
                                             _currencyamount                  = VALUE #( ( currencyrole = '00'
                                                                                          journalentryitemamount = lv_cgst_amt
                                                                                          currency = 'INR' ) )
                                              )

                                                (              glaccountlineitem              = 9
                                              documentitemtext               = 'SGST Tax'  ##NO_TEXT
                                              glaccount                      = lv_sgst_gl "'12600002' "Replace with your CGST GL Account
                                              profitcenter                   = wa_advpost-profitcenter
                                              businessplace                  = wa_advpost-businessplace
                                              housebank                      = wa_advpost-housebankid
                                              housebankaccount               = wa_advpost-accountid
                                              taxcode                        = lv_tax-tax_code
                                              taxitemacctgdocitemref         = 1
                                             _currencyamount                  = VALUE #( ( currencyrole = '00'
                                                                                          journalentryitemamount = lv_sgst_amt
                                                                                          currency = 'INR' ) )
                                              )



                               (              glaccountlineitem              = 7
                                              documentitemtext               = wa_advtds-remarks
                                              glaccount                      = '22800002' "wa_advtds-gl_code
                                              profitcenter                   = wa_advpost-profitcenter
                                              businessplace                  = wa_advpost-businessplace
                                              housebank                      = wa_advpost-housebankid
                                              housebankaccount               = wa_advpost-accountid
                                             _currencyamount                  = VALUE #( ( currencyrole = '00' journalentryitemamount = lv_tdsamt currency = 'INR' ) )
                                              )

                                                                             )

          _apitems =  VALUE #( FOR wa_advpost1 IN it_advpost  (
                                              glaccountlineitem               = wa_advpost1-counter
                                              supplier = wa_advpost1-supplier
                                              businessplace = wa_advpost1-businessplace
                                              profitcenter = wa_advpost1-profitcenter
                                              housebank    = wa_advpost1-housebankid
                                              housebankaccount = wa_advpost1-accountid
                                              glaccount = wa_advpost1-gl_code
                                              specialglcode = wa_advpost1-specialgl
                                              documentitemtext =  wa_advpost1-remarks
                                              businesssectioncode = wa_advpost1-sectioncode    ""Added on 6.11.2025
                                              taxcode       =  lv_tax-tax_code
                                              _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = wa_advpost1-thisbill
*                                               TaxAmount = lv_tax-tax_amt
*                                              TaxBaseAmount = wa_advpost1-thisbill
                                              currency = 'INR' ) ) "wa_advpost1-thisbill  currency = 'INR' ) )
                                              )


                                        )
***********************"added on 27.09.2023 Advance Posting with TDS********************************************************

           _withholdingtaxitems = VALUE #( (
                                               glaccountlineitem = 1 "count
                                               withholdingtaxtype = wa_tds1-tds_type
                                               withholdingtaxcode = wa_tds1-tds_code
                                               _currencyamount = VALUE #( ( currencyrole = '00' journalentryitemamount = lv_totalsuppamt1  currency = 'INR' ) )
                                               )
                                         )
****************************************************************************************************************************
                                ) .

          MODIFY ENTITIES OF i_journalentrytp   ##NO_PRIVILEGED
           ENTITY journalentry
           EXECUTE post FROM lt_je_deep1
           FAILED DATA(ls_failed_deep1)
           REPORTED DATA(ls_reported_deep1)
           MAPPED DATA(ls_mapped_deep1).

*******vp

          IF ls_reported_deep1 IS NOT INITIAL.
            DATA(lt_journal_error5) = ls_reported_deep1-journalentry.
            LOOP AT lt_journal_error5 ASSIGNING FIELD-SYMBOL(<ls_journal_error5>) .

              DATA(lv_message_id_j5) = <ls_journal_error5>-%msg->if_t100_message~t100key-msgid.
              DATA(lv_message_number_j5) = <ls_journal_error5>-%msg->if_t100_message~t100key-msgno.
              DATA(lv_message_text_j5)   = <ls_journal_error5>-%msg->if_message~get_text( ).
              DATA(lv_message_type_j5)   = <ls_journal_error5>-%msg->if_t100_dyn_msg~msgty .

              " Add to error log or raise exception
              CONCATENATE  lv_message_text_j5 lv_message_id_j5 lv_message_number_j5
              INTO  DATA(msg_ses_j5) SEPARATED BY ' ' .

              DATA(lv_res_j5) = msg_ses_j5.
              IF lv_message_type_j5 EQ 'E'.


                APPEND VALUE #(
    %msg = new_message(
            id       = 'ZMSG'
            number   = '001'
            v1       = lv_res_j5
            severity = if_abap_behv_message=>severity-error )
  ) TO reported-zmm_payabstract.
*            EXIT.


*                lv_sr_no = lv_sr_no + 1.
*                wa_error_log-sr_no = lv_sr_no .
*                wa_error_log-error_type = lv_message_type_j5.
*                wa_error_log-error_desc = lv_message_text_j5.
*                APPEND wa_error_log TO it_error_log.
*                MODIFY zmm_pay_abs_log FROM @wa_error_log.
*                CLEAR : wa_error_log.
              ENDIF.
            ENDLOOP.
*            MODIFY zmm_pay_abs_log frOM tABLE @it_error_log.

          ENDIF.

*          IF ls_failed_deep1 IS NOT INITIAL.
*
*
*            LOOP AT ls_reported_deep1-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep1>).
*              DATA(lv_result1) = <ls_reported_deep1>-%msg->if_message~get_text( ).
*
**              APPEND VALUE #( %key                =  wa_buffer-key ) TO failed-zmm_payabstract .
*              APPEND VALUE #(
**               %key                =  wa_buffer-key
*                              %state_area        = 'VALIDATE'
*                              %msg              = new_message_with_text(
*                                                           text   = lv_result1
*
*                                                           severity = if_abap_behv_message=>severity-error )
*                              ) TO reported-zmm_payabstract .
*
*
*            ENDLOOP.
*
*            DATA(lv_failed_count) = lines( failed-zmm_payabstract ).
*            DATA(lv_reported_count) = lines( reported-zmm_payabstract ).
*
*          ELSE.
*          ENDIF.
***********vp
        ENDIF.
      ENDIF.
**************************************************************************************************************
    ENDIF.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.

  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
