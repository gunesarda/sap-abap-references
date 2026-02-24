*&---------------------------------------------------------------------*
*& Include          Z_EGT004_SKYWING_TOP
*&---------------------------------------------------------------------*
TABLES: sflight, sbook, spfli, scustom.

SELECT-OPTIONS: s_carrid FOR sflight-carrid,
                s_connid FOR sflight-connid,
                s_fldate FOR sflight-fldate,
                s_custid FOR sbook-customid,
                s_bookid FOR sbook-bookid.

TYPES: BEGIN OF ty_output,
         carrid        TYPE sflight-carrid,
         carrname      TYPE scarr-carrname,
         connid        TYPE sflight-connid,
         fldate        TYPE sflight-fldate,
         cityfrom      TYPE spfli-cityfrom,
         cityto        TYPE spfli-cityto,
         planetype     TYPE sflight-planetype,
         seatsmax      TYPE sflight-seatsmax,
         seatsocc      TYPE sflight-seatsocc,
         occupancy_pct TYPE p LENGTH 8 DECIMALS 2,   " Yüzde için
         price         TYPE sflight-price,
         currency      TYPE sflight-currency,
         bookid        TYPE sbook-bookid,
         customid      TYPE sbook-customid,
         custname      TYPE scustom-name,
         forcuram      TYPE sbook-forcuram,
         rev_per_seat  TYPE sflight-price,  " Para için
         color         TYPE lvc_t_scol,
       END OF ty_output.

DATA: gt_output TYPE TABLE OF ty_output,
      gs_output TYPE ty_output.

DATA: gs_layout TYPE slis_layout_alv,
      gs_color  TYPE lvc_s_scol.

DATA: gt_fieldcat TYPE slis_t_fieldcat_alv,
      gs_fieldcat TYPE slis_fieldcat_alv.