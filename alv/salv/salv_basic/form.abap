*&---------------------------------------------------------------------*
*& Include          Z_EGT004_SKYWING_FRM
*&---------------------------------------------------------------------*

FORM get_data.

  CLEAR gt_output.

  SELECT sflight~carrid
         scarr~carrname
         sflight~connid
         sflight~fldate
         spfli~cityfrom
         spfli~cityto
         sflight~planetype
         sflight~seatsmax
         sflight~seatsocc
         sflight~price
         sflight~currency
         sbook~bookid
         sbook~customid
         scustom~name AS custname
         sbook~forcuram
    INTO CORRESPONDING FIELDS OF TABLE gt_output
    FROM sflight
    INNER JOIN scarr
    ON scarr~carrid = sflight~carrid

    INNER JOIN spfli
    ON spfli~carrid = sflight~carrid
    AND spfli~connid = sflight~connid

    INNER JOIN sbook
    ON sbook~carrid = sflight~carrid
    AND sbook~connid = sflight~connid
    AND sbook~fldate = sflight~fldate

    INNER JOIN scustom
    ON scustom~id = sbook~customid

    WHERE sflight~carrid IN s_carrid
      AND sflight~connid IN s_connid
      AND sflight~fldate IN s_fldate
      AND sbook~customid IN s_custid
      AND sbook~bookid IN s_bookid.

  IF gt_output IS INITIAL.
    MESSAGE 'No data found for selected criteria' TYPE 'I'.
  ENDIF.

ENDFORM.


FORM calculation.

  LOOP AT gt_output INTO gs_output.
    IF gs_output-seatsmax = 0.
      gs_output-occupancy_pct = 0.
      gs_output-rev_per_seat = 0.
    ELSE.
      gs_output-occupancy_pct = ( gs_output-seatsocc / gs_output-seatsmax ) * 100.
      gs_output-rev_per_seat = gs_output-price / gs_output-seatsmax.
    ENDIF.
    PERFORM set_row_color.
    MODIFY gt_output FROM gs_output.
  ENDLOOP.

ENDFORM.


FORM set_row_color.

  CLEAR gs_color.

  gs_color-fname = 'OCCUPANCY_PCT'.
  IF gs_output-occupancy_pct >= 90.
    gs_color-color-col = 5.  " Green
    gs_color-color-int = 1.
    gs_color-color-inv = 0.
  ELSEIF gs_output-occupancy_pct >= 70.
    gs_color-color-col = 5.  " Açık Green
    gs_color-color-int = 0.
    gs_color-color-inv = 0.
  ELSEIF gs_output-occupancy_pct < 70.
    gs_color-color-col = 3.  " Sarı
    gs_color-color-int = 1.
    gs_color-color-inv = 0.
  ELSE.
    gs_color-color-col = 6.  " Red
    gs_color-color-int = 1.
    gs_color-color-inv = 0.
  ENDIF.

  APPEND gs_color TO gs_output-color.

ENDFORM.

FORM display_alv.
  DATA: lo_alv     TYPE REF TO cl_salv_table,
        lo_columns TYPE REF TO cl_salv_columns_table,
        lo_column  TYPE REF TO cl_salv_column_table,
        lo_display TYPE REF TO cl_salv_display_settings.

  TRY.
      " ALV oluştur
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = lo_alv
        CHANGING
          t_table      = gt_output ).

      " Tüm fonksiyonları aktifleştir
      lo_alv->get_functions( )->set_all( abap_true ).

      " Kolonları al
      lo_columns = lo_alv->get_columns( ).
      lo_columns->set_optimize( abap_true ).

      " ════════════════════════════════════════════════
      " KOLON BAŞLIKLARI DÜZENLEME
      " ════════════════════════════════════════════════

      " OCCUPANCY_PCT
      TRY.
          lo_column ?= lo_columns->get_column( 'OCCUPANCY_PCT' ).
          lo_column->set_short_text( 'Occ %' ).
          lo_column->set_medium_text( 'Occupancy %' ).
          lo_column->set_long_text( 'Occupancy Percentage' ).
        CATCH cx_salv_not_found.
      ENDTRY.

      " ════════════════════════════════════════════════
      " DISPLAY SETTINGS
      " ════════════════════════════════════════════════

      lo_display = lo_alv->get_display_settings( ).
      lo_display->set_list_header( 'SkyWings Flight Performance Analysis' ).
      lo_display->set_striped_pattern( abap_true ).  " Zebra pattern

      " ════════════════════════════════════════════════
      " COLOR AYARLARI
      " ════════════════════════════════════════════════

      " COLOR kolonunu gizle
      TRY.
          lo_column ?= lo_columns->get_column( 'COLOR' ).
          lo_column->set_technical( abap_true ).
        CATCH cx_salv_not_found.
      ENDTRY.

      " Color field'ini aktif et
      TRY.
          lo_columns->set_color_column( 'COLOR' ).
        CATCH cx_salv_data_error.
      ENDTRY.

      " ════════════════════════════════════════════════
      " ALV GÖSTER
      " ════════════════════════════════════════════════

      lo_alv->display( ).

    CATCH cx_salv_msg.
      MESSAGE 'Error displaying ALV' TYPE 'E'.
  ENDTRY.
ENDFORM.