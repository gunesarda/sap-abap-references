*&---------------------------------------------------------------------*
*& Include          Z_EGT003_MAAS_TOP
*&---------------------------------------------------------------------*
TABLES: sflight.
SELECT-OPTIONS: s_dept FOR sflight-carrid,
                s_hdate FOR sflight-fldate,
                s_salary FOR sflight-price.

TYPES: BEGIN OF ty_output,
         carrid       TYPE sflight-carrid,
         connid       TYPE sflight-connid,
         fldate       TYPE sflight-fldate,
         work_years   TYPE i,
         price        TYPE sflight-price,
         currency     TYPE sflight-currency,
         performance  TYPE sflight-seatsocc,
         perf_raise   TYPE p LENGTH 8 DECIMALS 2,
         senior_raise TYPE p LENGTH 8 DECIMALS 2,
         total_raise  TYPE p LENGTH 8 DECIMALS 2,
         new_salary   TYPE sflight-price,
         color        TYPE lvc_t_scol,
       END OF ty_output.

DATA: gt_output TYPE TABLE OF ty_output,
      gs_output TYPE ty_output.

DATA: gs_layout TYPE slis_layout_alv,
      gs_color  TYPE lvc_s_scol.

DATA: gt_fieldcat TYPE slis_t_fieldcat_alv,
      gs_fieldcat TYPE slis_fieldcat_alv.