CLASS zmm_po_vers_upd_cls DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  CLASS-METHODS save_data IMPORTING ls_tab TYPE zmm_po_ver_tb.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zmm_po_vers_upd_cls IMPLEMENTATION.
METHOD save_data.
  data ld_tab2 type zmm_po_ver_tb.
  ld_tab2 = ls_tab.
   ld_tab2-local_created_by = sy-uname.
    MODIFY zmm_po_ver_tb FROM @ld_tab2.
  ENDMETHOD.
ENDCLASS.
