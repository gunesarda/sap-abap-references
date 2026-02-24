*&---------------------------------------------------------------------*
*& Report Z_EGT004_SKYWING
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Z_EGT004_SKYWING.

INCLUDE Z_EGT004_SKYWING_top.
INCLUDE Z_EGT004_SKYWING_frm.

START-OF-SELECTION.

  PERFORM get_data.
  PERFORM calculation.
  PERFORM display_alv.