*&---------------------------------------------------------------------*
*& Include Z_K_ODEV6_F01
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form VALIDATE_COMPANY_CODE
*&---------------------------------------------------------------------*
FORM validate_company_code.
  SELECT SINGLE *
    FROM t001
    INTO gs_t001
    WHERE bukrs = p_bukrs.

  IF sy-subrc <> 0.
    MESSAGE e001(00) WITH 'Şirket kodu' p_bukrs 'T001 tablosunda bulunamadı!' ''.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form FETCH_BANK_DATA
*&---------------------------------------------------------------------*
FORM fetch_bank_data.
  DATA: lt_t012  TYPE TABLE OF t012,
        ls_t012  TYPE t012,
        lt_t012k TYPE TABLE OF t012k,
        ls_t012k TYPE t012k,
        lv_banka TYPE banka,
        lv_text1 TYPE t012t-text1,
        lv_txt50 TYPE txt50.

  SELECT *
    FROM t012
    INTO TABLE lt_t012
    WHERE bukrs = p_bukrs
      AND hbkid IN s_hbkid.

  IF lt_t012 IS INITIAL.
    MESSAGE 'Seçilen kriterlere uygun ana banka bulunamadı.' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  LOOP AT lt_t012 INTO ls_t012.
    CLEAR lv_banka.
    SELECT SINGLE banka
      FROM bnka
      INTO lv_banka
      WHERE banks = ls_t012-banks
        AND bankl = ls_t012-bankl.

    CLEAR lt_t012k.
    SELECT *
      FROM t012k
      INTO TABLE lt_t012k
      WHERE bukrs = ls_t012-bukrs
        AND hbkid = ls_t012-hbkid
        AND waers IN s_waers.

    IF lt_t012k IS INITIAL.
      CONTINUE.
    ENDIF.

    CLEAR lv_text1.
    SELECT SINGLE text1
      FROM t012t
      INTO lv_text1
      WHERE bukrs = ls_t012-bukrs
        AND hbkid = ls_t012-hbkid
        AND spras = sy-langu.

    LOOP AT lt_t012k INTO ls_t012k.
      CLEAR gs_output.

      gs_output-bukrs = p_bukrs.
      gs_output-butxt = gs_t001-butxt.
      gs_output-banka = lv_banka.
      gs_output-hbkid = ls_t012-hbkid.
      gs_output-hktid = ls_t012k-hktid.
      gs_output-text1 = lv_text1.
      gs_output-waers = ls_t012k-waers.
      gs_output-hkont = ls_t012k-hkont.

      CLEAR lv_txt50.
      SELECT SINGLE txt50
        FROM skat
        INTO lv_txt50
        WHERE spras = sy-langu
          AND ktopl = gs_t001-ktopl
          AND saknr = ls_t012k-hkont.

      gs_output-txt50 = lv_txt50.
      gs_output-ipb = 0.
      gs_output-upb = 0.

      APPEND gs_output TO gt_output.
    ENDLOOP.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form FETCH_BALANCES_DYNAMIC
*&---------------------------------------------------------------------*
FORM fetch_balances_dynamic.
  DATA: lv_period_str TYPE string,
        lv_tsl_field  TYPE string,
        lv_hsl_field  TYPE string,
        lv_select_str TYPE string,
        lv_where_str  TYPE string,
        lv_ipb        TYPE wrbtr,
        lv_upb        TYPE wrbtr,
        lv_index      TYPE i.

  DATA: lt_result TYPE REF TO data,
        ls_result TYPE REF TO data.

  FIELD-SYMBOLS: <lt_result> TYPE STANDARD TABLE,
                 <ls_result> TYPE any,
                 <lv_value>  TYPE any.

  lv_select_str = 'RACCT TSLVT HSLVT'.

  DO p_period TIMES.
    lv_index = sy-index.
    lv_period_str = |{ lv_index WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

    lv_tsl_field = |TSL{ lv_period_str }|.
    lv_hsl_field = |HSL{ lv_period_str }|.

    CONCATENATE lv_select_str lv_tsl_field lv_hsl_field
      INTO lv_select_str SEPARATED BY space.
  ENDDO.

  DATA: lt_hkont TYPE TABLE OF hkont,
        lv_hkont TYPE hkont.

  LOOP AT gt_output INTO gs_output.
    APPEND gs_output-hkont TO lt_hkont.
  ENDLOOP.
  SORT lt_hkont.
  DELETE ADJACENT DUPLICATES FROM lt_hkont.

  LOOP AT lt_hkont INTO lv_hkont.
    CLEAR: lv_ipb, lv_upb.

    lv_where_str = |RYEAR = '{ p_ryear }' AND RBUKRS = '{ p_bukrs }'|
                && | AND RLDNR = '0L' AND RACCT = '{ lv_hkont }'|.

    IF lt_result IS NOT BOUND.
      DATA: lo_struct TYPE REF TO cl_abap_structdescr,
            lo_table  TYPE REF TO cl_abap_tabledescr.

      lo_struct ?= cl_abap_structdescr=>describe_by_name( 'FAGLFLEXT' ).
      lo_table  = cl_abap_tabledescr=>create( p_line_type = lo_struct ).
      CREATE DATA lt_result TYPE HANDLE lo_table.
    ENDIF.

    ASSIGN lt_result->* TO <lt_result>.
    CLEAR <lt_result>.

    TRY.
        SELECT (lv_select_str)
          FROM faglflext
          INTO CORRESPONDING FIELDS OF TABLE <lt_result>
          WHERE ryear  = p_ryear
            AND rbukrs = p_bukrs
            AND rldnr  = '0L'
            AND racct  = lv_hkont.
      CATCH cx_root.
        CONTINUE.
    ENDTRY.

    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    LOOP AT <lt_result> ASSIGNING <ls_result>.
      ASSIGN COMPONENT 'TSLVT' OF STRUCTURE <ls_result> TO <lv_value>.
      IF sy-subrc = 0.
        lv_ipb = lv_ipb + <lv_value>.
      ENDIF.

      ASSIGN COMPONENT 'HSLVT' OF STRUCTURE <ls_result> TO <lv_value>.
      IF sy-subrc = 0.
        lv_upb = lv_upb + <lv_value>.
      ENDIF.

      DO p_period TIMES.
        lv_index = sy-index.
        lv_period_str = |{ lv_index WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

        lv_tsl_field = |TSL{ lv_period_str }|.
        ASSIGN COMPONENT lv_tsl_field OF STRUCTURE <ls_result> TO <lv_value>.
        IF sy-subrc = 0.
          lv_ipb = lv_ipb + <lv_value>.
        ENDIF.

        lv_hsl_field = |HSL{ lv_period_str }|.
        ASSIGN COMPONENT lv_hsl_field OF STRUCTURE <ls_result> TO <lv_value>.
        IF sy-subrc = 0.
          lv_upb = lv_upb + <lv_value>.
        ENDIF.
      ENDDO.
    ENDLOOP.

    LOOP AT gt_output ASSIGNING FIELD-SYMBOL(<fs_output>) WHERE hkont = lv_hkont.
      <fs_output>-ipb = lv_ipb.
      <fs_output>-upb = lv_upb.
    ENDLOOP.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form PREPARE_CHART_DATA
*&---------------------------------------------------------------------*
FORM prepare_chart_data.
  CLEAR gt_chart.

  LOOP AT gt_output INTO gs_output.
    READ TABLE gt_chart INTO gs_chart WITH KEY banka = gs_output-banka.

    IF sy-subrc = 0.
      gs_chart-upb = gs_chart-upb + gs_output-upb.
      MODIFY gt_chart FROM gs_chart INDEX sy-tabix.
    ELSE.
      CLEAR gs_chart.
      gs_chart-banka = gs_output-banka.
      gs_chart-upb   = gs_output-upb.
      APPEND gs_chart TO gt_chart.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form SETUP_SPLITTER_SCREEN
*&---------------------------------------------------------------------*
FORM setup_splitter_screen.
  DATA: lo_docking TYPE REF TO cl_gui_docking_container.

  CREATE OBJECT lo_docking
    EXPORTING
      repid     = sy-repid
      dynnr     = '0100'
      side      = cl_gui_docking_container=>dock_at_left
      extension = 99999.

  CREATE OBJECT go_splitter
    EXPORTING
      parent  = lo_docking
      rows    = 2
      columns = 1.

  go_splitter->set_row_height( id = 1 height = 60 ).
  go_splitter->set_row_height( id = 2 height = 40 ).

  go_cont_top    = go_splitter->get_container( row = 1 column = 1 ).
  go_cont_bottom = go_splitter->get_container( row = 2 column = 1 ).

  PERFORM setup_alv_grid.
  PERFORM setup_html_chart.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form SETUP_ALV_GRID
*&---------------------------------------------------------------------*
FORM setup_alv_grid.
  CREATE OBJECT go_alv
    EXPORTING
      i_parent = go_cont_top.

  PERFORM build_fieldcatalog.

  CLEAR gs_layout.
  gs_layout-cwidth_opt = abap_true.
  gs_layout-zebra      = abap_true.
  gs_layout-sel_mode   = 'A'.

  go_alv->set_table_for_first_display(
    EXPORTING
      is_layout       = gs_layout
    CHANGING
      it_outtab       = gt_output
      it_fieldcatalog = gt_fcat ).
ENDFORM.

*&---------------------------------------------------------------------*
*& Form BUILD_FIELDCATALOG
*&---------------------------------------------------------------------*
FORM build_fieldcatalog.
  DATA: ls_fcat TYPE lvc_s_fcat.

  CLEAR gt_fcat.

  DEFINE add_fcat.
    CLEAR ls_fcat.
    ls_fcat-fieldname = &1.
    ls_fcat-coltext   = &2.
    ls_fcat-outputlen = &3.
    ls_fcat-ref_table = &4.
    ls_fcat-ref_field = &5.
    APPEND ls_fcat TO gt_fcat.
  END-OF-DEFINITION.

  add_fcat 'BUKRS' 'Şirket Kodu'        6  'T001' 'BUKRS'.
  add_fcat 'BUTXT' 'Şirket Tanımı'      25 'T001' 'BUTXT'.
  add_fcat 'BANKA' 'Banka Adı'          30 'BNKA' 'BANKA'.
  add_fcat 'HBKID' 'Ana Banka'          8  'T012' 'HBKID'.
  add_fcat 'HKTID' 'Hesap Tanıtıcısı'   8  'T012K' 'HKTID'.
  add_fcat 'TEXT1' 'Ana Banka Tanımı'    30 '' ''.
  add_fcat 'WAERS' 'Para Birimi'         5  'T012K' 'WAERS'.
  add_fcat 'HKONT' 'Ana Hesap'           10 'T012K' 'HKONT'.
  add_fcat 'TXT50' 'Hesap Tanımı'        40 'SKAT' 'TXT50'.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'IPB'.
  ls_fcat-coltext   = 'Bakiye (İPB)'.
  ls_fcat-outputlen = 18.
  ls_fcat-datatype  = 'CURR'.
  ls_fcat-cfieldname = 'WAERS'.
  ls_fcat-do_sum     = abap_true.
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'UPB'.
  ls_fcat-coltext   = 'Bakiye (UPB)'.
  ls_fcat-outputlen = 18.
  ls_fcat-datatype  = 'CURR'.
  ls_fcat-cfieldname = 'WAERS'.
  ls_fcat-do_sum     = abap_true.
  APPEND ls_fcat TO gt_fcat.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form SETUP_HTML_CHART
*&---------------------------------------------------------------------*
FORM setup_html_chart.
  DATA: lv_html     TYPE string,
        lv_labels   TYPE string,
        lv_data     TYPE string,
        lv_upb_str  TYPE string,
        lt_html_tab TYPE TABLE OF char1024,
        ls_html_tab TYPE char1024,
        lv_url      TYPE char1024,
        lv_len      TYPE i,
        lv_offset   TYPE i,
        lv_chunk    TYPE char1024.

  CREATE OBJECT go_html
    EXPORTING
      parent = go_cont_bottom.

  lv_labels = ''.
  lv_data   = ''.

  LOOP AT gt_chart INTO gs_chart.
    IF lv_labels IS NOT INITIAL.
      CONCATENATE lv_labels ',' INTO lv_labels.
      CONCATENATE lv_data   ',' INTO lv_data.
    ENDIF.

    DATA(lv_banka_clean) = gs_chart-banka.
    REPLACE ALL OCCURRENCES OF '"' IN lv_banka_clean WITH ''''.

    CONCATENATE lv_labels '"' lv_banka_clean '"' INTO lv_labels.

    " JavaScript array'i için ondalık ayraç '.' olmalı ve binlik ayraç olmamalı
    DATA: lv_char20 TYPE char20.
    WRITE abs( gs_chart-upb ) TO lv_char20 DECIMALS 2 NO-GROUPING.
    CONDENSE lv_char20 NO-GAPS.
    REPLACE ALL OCCURRENCES OF ',' IN lv_char20 WITH '.'.
    lv_upb_str = lv_char20.

    CONCATENATE lv_data lv_upb_str INTO lv_data.
  ENDLOOP.

  lv_html =
    |<!DOCTYPE html>| &&
    |<html lang="tr">| &&
    |<head>| &&
    |<meta charset="UTF-8">| &&
    |<meta name="viewport" content="width=device-width, initial-scale=1.0">| &&
    |<title>Banka Bakiye Dağılımı</title>| &&
    |<script src="https://cdn.jsdelivr.net/npm/chart.js@2.9.4"></script>| &&
    |<style>| &&
    |  * \{ margin: 0; padding: 0; box-sizing: border-box; \}| &&
    |  body \{| &&
    |    font-family: 'Segoe UI', Arial, sans-serif;| &&
    |    background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);| &&
    |    color: #e0e0e0;| &&
    |    display: flex;| &&
    |    justify-content: center;| &&
    |    align-items: flex-start;| &&
    |    min-height: 100vh;| &&
    |    padding: 10px;| &&
    |  \}| &&
    |  .container \{| &&
    |    display: flex;| &&
    |    gap: 20px;| &&
    |    width: 100%;| &&
    |    max-width: 1200px;| &&
    |    flex-wrap: wrap;| &&
    |    justify-content: center;| &&
    |  \}| &&
    |  .chart-card \{| &&
    |    background: rgba(255,255,255,0.05);| &&
    |    border: 1px solid rgba(255,255,255,0.1);| &&
    |    border-radius: 16px;| &&
    |    padding: 20px;| &&
    |    flex: 1;| &&
    |    min-width: 350px;| &&
    |    max-width: 550px;| &&
    |    backdrop-filter: blur(10px);| &&
    |    box-shadow: 0 8px 32px rgba(0,0,0,0.3);| &&
    |  \}| &&
    |  .chart-card h2 \{| &&
    |    text-align: center;| &&
    |    margin-bottom: 15px;| &&
    |    font-size: 16px;| &&
    |    font-weight: 600;| &&
    |    color: #e94560;| &&
    |    letter-spacing: 0.5px;| &&
    |  \}| &&
    |  canvas \{| &&
    |    max-height: 320px;| &&
    |  \}| &&
    |</style>| &&
    |</head>| &&
    |<body>| &&
    |<div class="container">| &&
    |  <div class="chart-card">| &&
    |    <h2>UPB Bakiye Dağılımı (Pasta Grafik)</h2>| &&
    |    <canvas id="pieChart"></canvas>| &&
    |  </div>| &&
    |  <div class="chart-card">| &&
    |    <h2>UPB Bakiye Dağılımı (Çubuk Grafik)</h2>| &&
    |    <canvas id="barChart"></canvas>| &&
    |  </div>| &&
    |</div>| &&
    |<script>| &&
    |  var labels = [{ lv_labels }];| &&
    |  var dataValues = [{ lv_data }];| &&
    |  var colors = [| &&
    |    '#e94560','#0f3460','#533483','#16c79a',| &&
    |    '#f5a623','#4a90d9','#d65db1','#ff6f61',| &&
    |    '#845ec2','#00c9a7','#ffc75f','#c34a36',| &&
    |    '#2c73d2','#008e9b','#d5cabd','#b0a8b9'| &&
    |  ];| &&
    |  var bgColors = colors.slice(0, labels.length);| &&
    |  new Chart(document.getElementById('pieChart'), \{| &&
    |    type: 'pie',| &&
    |    data: \{| &&
    |      labels: labels,| &&
    |      datasets: [\{| &&
    |        data: dataValues,| &&
    |        backgroundColor: bgColors,| &&
    |        borderColor: 'rgba(255,255,255,0.2)',| &&
    |        borderWidth: 2| &&
    |      \}]| &&
    |    \},| &&
    |    options: \{| &&
    |      responsive: true,| &&
    |      legend: \{| &&
    |        position: 'bottom',| &&
    |        labels: \{ fontColor: '#e0e0e0', fontSize: 11 \}| &&
    |      \}| &&
    |    \}| &&
    |  \});| &&
    |  new Chart(document.getElementById('barChart'), \{| &&
    |    type: 'bar',| &&
    |    data: \{| &&
    |      labels: labels,| &&
    |      datasets: [\{| &&
    |        label: 'UPB Bakiye',| &&
    |        data: dataValues,| &&
    |        backgroundColor: bgColors,| &&
    |        borderColor: bgColors.map(function(c)\{return c + 'CC';\}),| &&
    |        borderWidth: 1| &&
    |      \}]| &&
    |    \},| &&
    |    options: \{| &&
    |      responsive: true,| &&
    |      legend: \{ display: false \},| &&
    |      scales: \{| &&
    |        yAxes: [\{| &&
    |          ticks: \{ beginAtZero: true, fontColor: '#e0e0e0' \},| &&
    |          gridLines: \{ color: 'rgba(255,255,255,0.08)' \}| &&
    |        \}],| &&
    |        xAxes: [\{| &&
    |          ticks: \{ fontColor: '#e0e0e0' \},| &&
    |          gridLines: \{ display: false \}| &&
    |        \}]| &&
    |      \}| &&
    |    \}| &&
    |  \});| &&
    |</script>| &&
    |</body>| &&
    |</html>|.

  CLEAR lt_html_tab.
  lv_len = strlen( lv_html ).
  lv_offset = 0.

  WHILE lv_offset < lv_len.
    DATA(lv_remaining) = lv_len - lv_offset.
    DATA(lv_copy_len) = COND i( WHEN lv_remaining > 1024 THEN 1024
                                 ELSE lv_remaining ).

    ls_html_tab = lv_html+lv_offset(lv_copy_len).
    APPEND ls_html_tab TO lt_html_tab.

    lv_offset = lv_offset + lv_copy_len.
  ENDWHILE.

  DATA: lv_assigned_url TYPE char1024.

  go_html->load_data(
    EXPORTING
      type         = 'text'
      subtype      = 'html'
    IMPORTING
      assigned_url = lv_assigned_url
    CHANGING
      data_table   = lt_html_tab ).

  go_html->show_url(
    EXPORTING
      url = lv_assigned_url ).
ENDFORM.

*&---------------------------------------------------------------------*
*& Form FREE_GUI_OBJECTS
*&---------------------------------------------------------------------*
FORM free_gui_objects.
  IF go_alv IS NOT INITIAL.
    go_alv->free( ).
    CLEAR go_alv.
  ENDIF.
  IF go_html IS NOT INITIAL.
    go_html->free( ).
    CLEAR go_html.
  ENDIF.
  IF go_splitter IS NOT INITIAL.
    go_splitter->free( ).
    CLEAR go_splitter.
  ENDIF.
ENDFORM.
