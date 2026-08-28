*&---------------------------------------------------------------------*
*& Include Z_K_ODEV6_SEL
*&---------------------------------------------------------------------*

INITIALIZATION.
  " Seçim ekranı blok başlıkları (TEXT-b01, TEXT-b02) Text Elements'te tanımlanmalıdır.

AT SELECTION-SCREEN.
  IF p_period < 1 OR p_period > 16.
    MESSAGE 'Dönem 1 ile 16 arasında olmalıdır.' TYPE 'E'.
  ENDIF.
