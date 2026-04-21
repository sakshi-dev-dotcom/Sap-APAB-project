*&---------------------------------------------------------------------*
*& Data Dictionary Object : ZS_MAT_STOCK
*& Type                   : Structure
*& Description            : Structure for Material Stock ALV Report
*& Used In                : Z_MAT_STOCK_REPORT
*&---------------------------------------------------------------------*
*
* To create this structure in SAP:
*   1. Go to SE11 (Data Dictionary)
*   2. Choose "Data Type" → enter ZS_MAT_STOCK → Create
*   3. Select "Structure"
*   4. Add fields as defined below
*
*&---------------------------------------------------------------------*

* STRUCTURE: ZS_MAT_STOCK
* -----------------------------------------------------------------------
* Field Name   | Data Element | Type   | Length | Description
* -----------------------------------------------------------------------
* MATNR        | MATNR        | CHAR   | 18     | Material Number
* MAKTX        | MAKTX        | CHAR   | 40     | Material Description
* WERKS        | WERKS_D      | CHAR   | 4      | Plant
* LGORT        | LGORT_D      | CHAR   | 4      | Storage Location
* LABST        | LABST        | QUAN   | 13,3   | Unrestricted Stock Qty
* MEINS        | MEINS        | UNIT   | 3      | Base Unit of Measure
* MTART        | MTART        | CHAR   | 4      | Material Type
* MATKL        | MATKL        | CHAR   | 9      | Material Group
* COLOR        | CHAR4        | CHAR   | 4      | ALV Row Color Code
* -----------------------------------------------------------------------

* SAP TABLES REFERENCED IN Z_MAT_STOCK_REPORT:
* -----------------------------------------------------------------------
* MARA  - General Material Data (matnr, mtart, matkl, meins)
* MARD  - Storage Location Data for Material (matnr, werks, lgort, labst)
* MAKT  - Material Descriptions (matnr, spras, maktx)
* T001W - Plants/Branches (werks, name1)
* -----------------------------------------------------------------------

* TRANSACTION CODES USED:
* -----------------------------------------------------------------------
* SE38  - ABAP Editor (create/edit Z_MAT_STOCK_REPORT)
* SE11  - Data Dictionary (create ZS_MAT_STOCK structure)
* SE41  - Menu Painter (create PF-STATUS MAIN100)
* SE51  - Screen Painter (create Screen 100 with MAIN_CONTAINER)
* SM30  - View Maintenance (testing authorization objects)
* STMS  - Transport Management System
* MM03  - Display Material (drill-down target)
* MMBE  - Stock Overview (reference transaction)
* MB52  - List of Warehouse Stocks (reference transaction)
* -----------------------------------------------------------------------
