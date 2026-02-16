CLASS lhc_zmmt_scp_rab_adv_cds1 DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zscp_rab_adv RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zscp_rab_adv.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zscp_rab_adv.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zscp_rab_adv.

    METHODS read FOR READ
      IMPORTING keys FOR READ zscp_rab_adv RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zscp_rab_adv.

ENDCLASS.

CLASS lhc_zmmt_scp_rab_adv_cds1 IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    DATA : ls_rabill_ad1 TYPE zmmt_scp_rab_ad1,
           msg           TYPE string,
           count         TYPE string.

    DATA(sydatum1) = xco_cp=>sy->date( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.
    DATA(syuzeit1) = xco_cp=>sy->time( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.

    DATA sydatum TYPE c LENGTH 8.
    DATA syuzeit TYPE c LENGTH 8.

    CONCATENATE sydatum1+0(4) sydatum1+5(2) sydatum1+8(2) INTO sydatum.
    CONCATENATE syuzeit1+0(2) syuzeit1+3(2) syuzeit1+6(2) INTO syuzeit.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_ra_bill_ad1>).
      ls_rabill_ad1 = CORRESPONDING #( <ls_ra_bill_ad1> MAPPING FROM ENTITY USING CONTROL ).

      CLEAR:ls_rabill_ad1-ra_bill_no.
      count = ls_rabill_ad1-rcount.
      CONDENSE count.
      CONCATENATE count '/' ls_rabill_ad1-ebeln INTO ls_rabill_ad1-ra_bill_no.
      CONDENSE ls_rabill_ad1-ra_bill_no.
      ls_rabill_ad1-local_created_by = sy-uname.
      ls_rabill_ad1-local_last_changed_by = sy-uname.
      ls_rabill_ad1-last_changed_at = sydatum.

*      if <ls_ra_bill_ad1>-AdvType = 'AGWD'
*      or <ls_ra_bill_ad1>-AdvType = 'MACH'
*      or <ls_ra_bill_ad1>-AdvType = 'MATR'
*      or <ls_ra_bill_ad1>-AdvType = 'MOBI'.
      MODIFY zmmt_scp_rab_ad1 FROM @ls_rabill_ad1.
*      ENDIF.
      CLEAR:ls_rabill_ad1.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    DATA : ls_rabill_ad1 TYPE zmmt_scp_rab_ad1,
           msg           TYPE string.

    DATA(sydatum) = xco_cp=>sy->date( xco_cp_time=>time_zone->user   )->as( xco_cp_time=>format->iso_8601_extended  )->value.
    DATA(syuzeit) = xco_cp=>sy->time( xco_cp_time=>time_zone->user )->as( xco_cp_time=>format->iso_8601_extended  )->value.

    DATA sydatum1 TYPE c LENGTH 8.
    DATA syuzeit1 TYPE c LENGTH 8.

    CONCATENATE sydatum+0(4) sydatum+5(2) sydatum+8(2) INTO sydatum1.
    CONCATENATE syuzeit+0(2) syuzeit+3(2) syuzeit+6(2) INTO syuzeit1.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_ra_bill_ad1>).
      ls_rabill_ad1 = CORRESPONDING #( <ls_ra_bill_ad1> MAPPING FROM ENTITY USING CONTROL ).

      ls_rabill_ad1-ra_bill_no = <ls_ra_bill_ad1>-rabillno.
      ls_rabill_ad1-adv_type   = <ls_ra_bill_ad1>-advtype.
      ls_rabill_ad1-ebeln      = <ls_ra_bill_ad1>-ebeln.
      ls_rabill_ad1-rcount     = <ls_ra_bill_ad1>-rcount.
      ls_rabill_ad1-adv_paid   = <ls_ra_bill_ad1>-advpaid.


      ls_rabill_ad1-local_created_by = sy-uname.
      ls_rabill_ad1-local_last_changed_by = sy-uname.
      ls_rabill_ad1-last_changed_at = sydatum1.

      MODIFY zmmt_scp_rab_ad1 FROM @ls_rabill_ad1.
      CLEAR:ls_rabill_ad1.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.


    DATA : wa TYPE   zmmt_scp_rab_ad1,
           lt TYPE STANDARD TABLE OF zmmt_scp_rab_ad1.

    LOOP AT keys INTO DATA(wa_data) .

      DATA: po    TYPE string,
            po1   TYPE string,
            dummy TYPE string.

      po = wa_data-rabillno.

      SPLIT po AT '/' INTO dummy po1.

      SELECT SINGLE FROM i_purchaseorderapi01
      FIELDS
      purchaseorder,
      releaseisnotcompleted
      WHERE purchaseorder = @po1
      INTO @DATA(po_relase).

      IF po_relase-releaseisnotcompleted IS  INITIAL.
*     SELECT SINGLE FROM ZMM_SCP_TNC_H
*     FIELDS
*     PurchaseOrder
*     WHERE PurchaseOrder = @po1
*     into @data(tnc_check).

*     if tnc_check is NOT INITIAL.
        SELECT SINGLE FROM zmm_rabill_payabst_frtscr
  FIELDS
  ebeln
  WHERE ebeln = @po1
  INTO @DATA(abstract_check).

        IF abstract_check IS INITIAL.
          wa-adv_type = wa_data-advtype.
          wa-ra_bill_no  = wa_data-rabillno.
          DELETE zmmt_scp_rab_ad1 FROM @wa.
          CLEAR : wa.
        ENDIF.
*      endif.
      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zmmt_scp_rab_adv_cds1 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zmmt_scp_rab_adv_cds1 IMPLEMENTATION.

  METHOD finalize.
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
