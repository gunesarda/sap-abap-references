*&---------------------------------------------------------------------*
*& Report Z_EGT003_MAAS
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Z_EGT003_MAAS.

INCLUDE Z_EGT003_MAAS_top.
INCLUDE Z_EGT003_MAAS_frm.

START-OF-SELECTION.

PERFORM get_data.
PERFORM calculate_salaries.
PERFORM display_alv.