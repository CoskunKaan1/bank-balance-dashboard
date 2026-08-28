*&---------------------------------------------------------------------*
*& Include Z_K_ODEV6_O01
*&---------------------------------------------------------------------*

MODULE status_0100 OUTPUT.
  SET PF-STATUS 'STATUS_100'.
  SET TITLEBAR  'TITLE_100'.

  IF gv_initialized = abap_false.
    PERFORM setup_splitter_screen.
    gv_initialized = abap_true.
  ENDIF.
ENDMODULE.
