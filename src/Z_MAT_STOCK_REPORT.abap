*&---------------------------------------------------------------------*
*& Program     : Z_MAT_STOCK_REPORT
*& Title       : Material Inventory Overview - Unrestricted Stock
*& Author      : [Your Name]
*& Roll No     : [Your Roll Number]
*& Batch       : SAP ABAP - 2026
*& Created On  : April 2026
*& Description : Custom ALV Report to display unrestricted stock for
*&               materials across plants and storage locations.
*&               Features: Selection screen, ALV Grid (OOP), subtotals,
*&               drill-down to MM03, export, striped rows.
*&---------------------------------------------------------------------*

REPORT z_mat_stock_report LINE-SIZE 255.

*----------------------------------------------------------------------*
* TYPE DEFINITIONS
*----------------------------------------------------------------------*
TYPES: BEGIN OF ty_stock,
         matnr TYPE matnr,        " Material Number
         maktx TYPE maktx,        " Material Description
         werks TYPE werks_d,      " Plant
         lgort TYPE lgort_d,      " Storage Location
         labst TYPE labst,        " Unrestricted Stock
         meins TYPE meins,        " Base Unit of Measure
         mtart TYPE mtart,        " Material Type
         matkl TYPE matkl,        " Material Group
         color TYPE char4,        " Row color (ALV)
       END OF ty_stock.

*----------------------------------------------------------------------*
* INTERNAL TABLES & WORK AREAS
*----------------------------------------------------------------------*
DATA: gt_stock   TYPE STANDARD TABLE OF ty_stock,
      gs_stock   TYPE ty_stock,
      gt_fieldcat TYPE lvc_t_fcat,
      gs_fieldcat TYPE lvc_s_fcat,
      gs_layout   TYPE lvc_s_layo,
      gs_variant  TYPE disvariant,
      go_container TYPE REF TO cl_gui_custom_container,
      go_grid      TYPE REF TO cl_gui_alv_grid.

*----------------------------------------------------------------------*
* CLASS DEFINITION - Event Handler
*----------------------------------------------------------------------*
CLASS lcl_event_handler DEFINITION.
  PUBLIC SECTION.
    METHODS:
      on_double_click
        FOR EVENT double_click OF cl_gui_alv_grid
        IMPORTING e_row e_column.
ENDCLASS.

DATA: go_event_handler TYPE REF TO lcl_event_handler.

*----------------------------------------------------------------------*
* SELECTION SCREEN
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS: s_werks FOR gs_stock-werks OBLIGATORY DEFAULT '1000' TO '2000',
                  s_lgort FOR gs_stock-lgort,
                  s_matnr FOR gs_stock-matnr,
                  s_mtart FOR gs_stock-mtart,
                  s_matkl FOR gs_stock-matkl.
  PARAMETERS:     p_minst TYPE labst DEFAULT '0.000'.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
  PARAMETERS: p_vari TYPE disvariant-variant DEFAULT '/STDLAYOUT'.
  PARAMETERS: p_strip AS CHECKBOX DEFAULT 'X'.
  PARAMETERS: p_total AS CHECKBOX DEFAULT 'X'.
SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
* INITIALIZATION
*----------------------------------------------------------------------*
INITIALIZATION.
  TEXT-001 = 'Selection Parameters'.
  TEXT-002 = 'Output Control'.

*----------------------------------------------------------------------*
* START OF SELECTION
*----------------------------------------------------------------------*
START-OF-SELECTION.
  PERFORM fetch_data.
  PERFORM display_alv.

*----------------------------------------------------------------------*
* FORM: FETCH_DATA
*----------------------------------------------------------------------*
FORM fetch_data.
  DATA: lt_mard TYPE STANDARD TABLE OF mard,
        ls_mard TYPE mard.

  " Fetch stock data joining MARA, MARD, MAKT
  SELECT mara~matnr
         makt~maktx
         mard~werks
         mard~lgort
         mard~labst
         mara~meins
         mara~mtart
         mara~matkl
    INTO CORRESPONDING FIELDS OF TABLE gt_stock
    FROM mard
    INNER JOIN mara ON mara~matnr = mard~matnr
    LEFT OUTER JOIN makt ON makt~matnr = mard~matnr
                        AND makt~spras = sy-langu
    WHERE mard~werks IN s_werks
      AND mard~lgort IN s_lgort
      AND mard~matnr IN s_matnr
      AND mara~mtart IN s_mtart
      AND mara~matkl IN s_matkl
      AND mard~labst >= p_minst
    ORDER BY mard~werks mard~lgort mard~matnr.

  IF sy-subrc <> 0.
    MESSAGE 'No records found for the selected criteria.' TYPE 'I'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  " Authorization check per plant
  LOOP AT gt_stock INTO gs_stock.
    AUTHORITY-CHECK OBJECT 'M_MSEG_WMB'
      ID 'WERKS' FIELD gs_stock-werks
      ID 'ACTVT' FIELD '03'.
    IF sy-subrc <> 0.
      DELETE gt_stock.
      CONTINUE.
    ENDIF.
  ENDLOOP.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: BUILD_FIELDCAT
*----------------------------------------------------------------------*
FORM build_fieldcat.
  DATA: ls_fc TYPE lvc_s_fcat.

  DEFINE add_field.
    CLEAR ls_fc.
    ls_fc-fieldname = &1.
    ls_fc-coltext   = &2.
    ls_fc-outputlen = &3.
    ls_fc-just      = &4.
    APPEND ls_fc TO gt_fieldcat.
  END-OF-DEFINITION.

  add_field 'MATNR' 'Mat. Number'   14 'L'.
  add_field 'MAKTX' 'Description'   30 'L'.
  add_field 'WERKS' 'Plant'          6 'C'.
  add_field 'LGORT' 'Stor.Loc'       8 'C'.

  " Stock column with totals
  CLEAR ls_fc.
  ls_fc-fieldname = 'LABST'.
  ls_fc-coltext   = 'Unrst. Stock'.
  ls_fc-outputlen = 15.
  ls_fc-just      = 'R'.
  ls_fc-do_sum    = 'X'.          " Enable sum/subtotal
  ls_fc-datatype  = 'QUAN'.
  APPEND ls_fc TO gt_fieldcat.

  add_field 'MEINS' 'UoM'            5 'C'.
  add_field 'MTART' 'Mat.Type'       8 'C'.
  add_field 'MATKL' 'Mat.Group'     10 'C'.

ENDFORM.

*----------------------------------------------------------------------*
* FORM: DISPLAY_ALV
*----------------------------------------------------------------------*
FORM display_alv.
  DATA: ls_sort    TYPE lvc_s_sort,
        lt_sort    TYPE lvc_t_sort,
        ls_excl    TYPE ui_func,
        lt_excl    TYPE ui_functions.

  PERFORM build_fieldcat.

  " Layout settings
  gs_layout-zebra        = p_strip.   " Striped rows
  gs_layout-cwidth_opt   = 'X'.       " Auto column width
  gs_layout-sel_mode     = 'A'.       " Single row selection
  gs_layout-info_fname   = 'COLOR'.   " Row color field

  " Sort by plant and storage location
  CLEAR ls_sort.
  ls_sort-fieldname = 'WERKS'. ls_sort-up = 'X'.
  ls_sort-subtot    = 'X'.             " Subtotal break on plant
  APPEND ls_sort TO lt_sort.

  CLEAR ls_sort.
  ls_sort-fieldname = 'MATKL'. ls_sort-up = 'X'.
  ls_sort-subtot    = 'X'.             " Subtotal break on mat group
  APPEND ls_sort TO lt_sort.

  CLEAR ls_sort.
  ls_sort-fieldname = 'LGORT'. ls_sort-up = 'X'.
  APPEND ls_sort TO lt_sort.

  " Variant
  gs_variant-report   = sy-repid.
  gs_variant-variant  = p_vari.

  " Create container and grid
  CREATE OBJECT go_container
    EXPORTING container_name = 'MAIN_CONTAINER'.

  CREATE OBJECT go_grid
    EXPORTING i_parent = go_container.

  " Register event handler for double-click
  CREATE OBJECT go_event_handler.
  SET HANDLER go_event_handler->on_double_click FOR go_grid.

  " Display ALV
  CALL METHOD go_grid->set_table_for_first_display
    EXPORTING
      is_layout       = gs_layout
      is_variant      = gs_variant
      i_save          = 'A'
    CHANGING
      it_outtab       = gt_stock
      it_fieldcatalog = gt_fieldcat
      it_sort         = lt_sort.

  " Display totals if checkbox selected
  IF p_total = 'X'.
    CALL METHOD go_grid->set_subtotals
      EXPORTING i_display_on_demand = abap_false.
  ENDIF.

  CALL SCREEN 100.

ENDFORM.

*----------------------------------------------------------------------*
* CLASS IMPLEMENTATION - Event Handler
*----------------------------------------------------------------------*
CLASS lcl_event_handler IMPLEMENTATION.
  METHOD on_double_click.
    DATA: ls_stock TYPE ty_stock,
          lv_matnr TYPE matnr.

    " Get selected row data
    READ TABLE gt_stock INTO ls_stock INDEX e_row-index.
    IF sy-subrc = 0.
      lv_matnr = ls_stock-matnr.

      " Navigate to MM03 (Display Material)
      SET PARAMETER ID 'MAT' FIELD lv_matnr.
      SET PARAMETER ID 'WRK' FIELD ls_stock-werks.

      CALL TRANSACTION 'MM03' WITH AUTHORITY-CHECK.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

*----------------------------------------------------------------------*
* MODULE: STATUS_0100  (PBO - Process Before Output)
*----------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
  SET PF-STATUS 'MAIN100'.
  SET TITLEBAR  'TITLE100'.
ENDMODULE.

*----------------------------------------------------------------------*
* MODULE: USER_COMMAND_0100  (PAI - Process After Input)
*----------------------------------------------------------------------*
MODULE user_command_0100 INPUT.
  DATA: lv_ucomm TYPE sy-ucomm.
  lv_ucomm = sy-ucomm.

  CASE lv_ucomm.
    WHEN 'BACK' OR 'EXIT' OR 'CANCEL'.
      LEAVE TO SCREEN 0.
    WHEN OTHERS.
      CALL METHOD go_grid->set_user_command
        EXPORTING i_ucomm = lv_ucomm.
  ENDCASE.
ENDMODULE.
