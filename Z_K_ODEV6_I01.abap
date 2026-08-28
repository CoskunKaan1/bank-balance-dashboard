*&---------------------------------------------------------------------*
*& Include Z_K_ODEV6_I01
*&---------------------------------------------------------------------*

MODULE user_command_0100 INPUT.
  CASE sy-ucomm.
    WHEN 'BACK' OR 'EXIT' OR 'CANCEL'.
      PERFORM free_gui_objects.
      LEAVE TO SCREEN 0.
    WHEN OTHERS.
      " TODO: Diğer komutlar eklenebilir
  ENDCASE.
ENDMODULE.
