CLASS lhc_ZCOMPANYCODE_CDS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zcompanycode_cds RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zcompanycode_cds.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zcompanycode_cds.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zcompanycode_cds.

    METHODS read FOR READ
      IMPORTING keys FOR READ zcompanycode_cds RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zcompanycode_cds.

ENDCLASS.

CLASS lhc_ZCOMPANYCODE_CDS IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.

DATA : ls_Companycode TYPE   ztbl_companycode,
            lt_Companycode TYPE STANDARD TABLE OF ztbl_companycode,
           msg       TYPE string,
           lv_xml    TYPE string,
           template  TYPE string,
           result12  TYPE string.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_Companycode>).
      ls_Companycode = CORRESPONDING #( <ls_Companycode> MAPPING FROM ENTITY USING CONTROL ).
      MODIFY ztbl_companycode FROM  @ls_Companycode.
     cLEAr : ls_Companycode.
    ENDLOOP.

ENDMETHOD.

  METHOD update.

   DATA : ls_Companycode TYPE ztbl_companycode,
            lt_Companycode TYPE STANDARD TABLE OF ztbl_companycode,
           msg       TYPE string,
           lv_xml    TYPE string,
           template  TYPE string,
           result12  TYPE string.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_Companycode>).
      ls_Companycode = CORRESPONDING #( <ls_Companycode> MAPPING FROM ENTITY USING CONTROL ).

      MODIFY ztbl_companycode FROM @ls_Companycode.

     cLEAr : ls_Companycode.
    ENDLOOP.


  ENDMETHOD.

  METHOD delete.

    DATA : ls_Companycode TYPE ztbl_companycode,
            lt_Companycode TYPE STANDARD TABLE OF ztbl_companycode.

      READ TABLE keys INTO data(wa_data) INDEX 1.

      ls_Companycode-companycode  = wa_data-Companycode.
      ls_Companycode-businessplace = wa_data-Businessplace.
*      ls_gl-gl_code  = wa_data-GlCode.
      delete ztbl_companycode FROM @ls_Companycode.

     cLEAr : ls_Companycode.


  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZCOMPANYCODE_CDS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZCOMPANYCODE_CDS IMPLEMENTATION.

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
