*&---------------------------------------------------------------------*
*& Report Z_K_ODEV6
*&---------------------------------------------------------------------*
*& Banka Hesap Bakiye Raporu
*&---------------------------------------------------------------------*
REPORT z_k_odev6.

INCLUDE z_k_odev6_top.
INCLUDE z_k_odev6_sel.

START-OF-SELECTION.
  PERFORM validate_company_code.
  PERFORM fetch_bank_data.
  PERFORM fetch_balances_dynamic.
  PERFORM prepare_chart_data.

  IF gt_output IS INITIAL.
    MESSAGE 'Seçim kriterlerine uygun veri bulunamadı.' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  CALL SCREEN 100.

INCLUDE z_k_odev6_o01.
INCLUDE z_k_odev6_i01.
INCLUDE z_k_odev6_f01.
