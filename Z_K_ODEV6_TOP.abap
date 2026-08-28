*&---------------------------------------------------------------------*
*& Include Z_K_ODEV6_TOP
*&---------------------------------------------------------------------*

TYPES: BEGIN OF ty_output,
         bukrs TYPE bukrs,          " Şirket kodu
         butxt TYPE butxt,          " Şirket kodu tanımı
         banka TYPE banka,          " Banka adı
         hbkid TYPE hbkid,          " Ana banka
         hktid TYPE hktid,          " Hesap tanıtıcısı
         text1 TYPE t012t-text1,    " Ana banka tanımı
         waers TYPE waers,          " Para birimi
         hkont TYPE hkont,          " Ana hesap
         txt50 TYPE txt50,          " Hesap tanımı
         ipb   TYPE wrbtr,          " Bakiye - İPB
         upb   TYPE wrbtr,          " Bakiye - UPB
       END OF ty_output.

TYPES: BEGIN OF ty_chart,
         banka TYPE banka,
         upb   TYPE wrbtr,
       END OF ty_chart.

DATA: gt_output TYPE TABLE OF ty_output,
      gs_output TYPE ty_output.

DATA: gt_chart TYPE TABLE OF ty_chart,
      gs_chart TYPE ty_chart.

DATA: gs_t001 TYPE t001.

DATA: go_splitter    TYPE REF TO cl_gui_splitter_container,
      go_cont_top    TYPE REF TO cl_gui_container,
      go_cont_bottom TYPE REF TO cl_gui_container,
      go_alv         TYPE REF TO cl_gui_alv_grid,
      go_html        TYPE REF TO cl_gui_html_viewer.

DATA: gt_fcat   TYPE lvc_t_fcat,
      gs_layout TYPE lvc_s_layo.

DATA: gv_initialized TYPE abap_bool VALUE abap_false.

*----------------------------------------------------------------------*
* SELECTION-SCREEN
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-b01.
  PARAMETERS: p_bukrs TYPE bukrs OBLIGATORY,
              p_ryear TYPE gjahr DEFAULT sy-datum+0(4) OBLIGATORY,
              p_period TYPE monat DEFAULT sy-datum+4(2) OBLIGATORY.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-b02.
  SELECT-OPTIONS: s_hbkid FOR gs_output-hbkid,
                  s_waers FOR gs_output-waers.
SELECTION-SCREEN END OF BLOCK b2.
