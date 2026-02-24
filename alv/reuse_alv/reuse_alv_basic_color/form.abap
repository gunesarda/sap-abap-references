*&---------------------------------------------------------------------*
*& Include          Z_EGT003_MAAS_FRM
*&---------------------------------------------------------------------*

FORM get_data.

  CLEAR gt_output.

  SELECT sflight~carrid          " → Department
         sflight~connid          " → Employee ID
         sflight~fldate          " → Hire Date
         sflight~price           " → Salary
         sflight~currency        " → Currency
         sflight~seatsocc AS performance       " → Performance Score
         INTO CORRESPONDING FIELDS OF TABLE gt_output
         FROM sflight
         WHERE sflight~carrid IN s_dept
         AND sflight~fldate IN s_hdate
         AND sflight~price IN s_salary.

ENDFORM.

FORM calculate_salaries.

  DATA: lv_today TYPE sy-datum.
  lv_today = sy-datum.

  LOOP AT gt_output INTO gs_output.
    gs_output-work_years = ( lv_today - gs_output-fldate ) / 365.

    IF gs_output-performance > 400.
      gs_output-performance = 5.
    ELSEIF gs_output-performance > 300.
      gs_output-performance = 4.
    ELSEIF gs_output-performance > 200.
      gs_output-performance = 3.
    ELSEIF gs_output-performance > 100.
      gs_output-performance = 2.
    ELSE.
      gs_output-performance = 1.
    ENDIF.


    IF gs_output-performance = 5.
      gs_output-perf_raise = '15.00'.
    ELSEIF gs_output-performance = 4.
      gs_output-perf_raise = '10.00'.
    ELSEIF gs_output-performance = 3.
      gs_output-perf_raise = '5.00'.
    ELSE.
      gs_output-perf_raise = '0.00'.
    ENDIF.

    IF gs_output-work_years >= 10.
      gs_output-senior_raise = '5.00'.
    ELSEIF gs_output-work_years >= 5.
      gs_output-senior_raise = '3.00'.
    ELSE.
      gs_output-senior_raise = '0.00'.
    ENDIF.

    gs_output-total_raise = gs_output-perf_raise + gs_output-senior_raise.
    gs_output-new_salary = gs_output-price * ( 1 + gs_output-total_raise / 100 ).


    MODIFY gt_output FROM gs_output INDEX sy-tabix.
    PERFORM set_row_color.


  ENDLOOP.

ENDFORM.

FORM set_row_color.

  REFRESH gs_output-color.
  CLEAR gs_color.

  gs_color-fname = 'PERFORMANCE'.

  IF gs_output-performance = 5.
    gs_color-color-col = 5.  " Green
    gs_color-color-int = 1.
    gs_color-color-inv = 0.
  ELSEIF gs_output-performance = 4.
    gs_color-color-col = 5.  " Green
    gs_color-color-int = 0.
    gs_color-color-inv = 0.
  ELSEIF gs_output-performance = 3.
    gs_color-color-col = 3.  " Green
    gs_color-color-int = 1.
    gs_color-color-inv = 0.
  ELSEIF gs_output-performance <= 2.
    gs_color-color-col = 6.  " Red
    gs_color-color-int = 1.
    gs_color-color-inv = 0.
  ELSE.
    RETURN.
  ENDIF.
  APPEND gs_color TO gs_output-color.
  MODIFY gt_output FROM gs_output.
ENDFORM.

FORM build_fieldcat.
  CLEAR gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'CARRID'.
  gs_fieldcat-seltext_m = 'Department'.
  gs_fieldcat-col_pos = 1.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'CONNID'.
  gs_fieldcat-seltext_m = 'Employee ID'.
  gs_fieldcat-col_pos = 2.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'FLDATE'.
  gs_fieldcat-seltext_m = 'Hire Date'.
  gs_fieldcat-col_pos = 3.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'WORK_YEARS'.
  gs_fieldcat-seltext_m = 'Work Experience'.
  gs_fieldcat-col_pos = 4.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'PRICE'.
  gs_fieldcat-seltext_m = 'Current Salary'.
  gs_fieldcat-col_pos = 5.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'CURRENCY'.
  gs_fieldcat-seltext_m = 'Currency'.
  gs_fieldcat-col_pos = 6.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'PERFORMANCE'.
  gs_fieldcat-seltext_m = 'Performance'.
  gs_fieldcat-col_pos = 7.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'PERF_RAISE'.
  gs_fieldcat-seltext_m = 'Performance Raise'.
  gs_fieldcat-col_pos = 8.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'SENIOR_RAISE'.
  gs_fieldcat-seltext_m = 'Seniority Raise'.
  gs_fieldcat-col_pos = 9.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'TOTAL_RAISE'.
  gs_fieldcat-seltext_m = 'Total Raise'.
  gs_fieldcat-col_pos = 10.
  APPEND gs_fieldcat TO gt_fieldcat.


  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'NEW_SALARY'.
  gs_fieldcat-seltext_m = 'Proposed Salary'.
  gs_fieldcat-col_pos = 11.
  APPEND gs_fieldcat TO gt_fieldcat.


ENDFORM.

FORM display_alv.

  " Field catalog oluştur
  PERFORM build_fieldcat.

  " Layout ayarları
  gs_layout-coltab_fieldname = 'COLOR'.
  gs_layout-zebra = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      is_layout          = gs_layout
      it_fieldcat        = gt_fieldcat
    TABLES
      t_outtab           = gt_output
    EXCEPTIONS
      program_error      = 1
      OTHERS             = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error displaying ALV' TYPE 'E'.
  ENDIF.

ENDFORM.