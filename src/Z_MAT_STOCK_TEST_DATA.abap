*&---------------------------------------------------------------------*
*& Program     : Z_MAT_STOCK_TEST_DATA
*& Description : Test data reference for Z_MAT_STOCK_REPORT
*&               Use this to verify your ALV output matches expected results
*&---------------------------------------------------------------------*

* ======================================================================
* EXPECTED ALV OUTPUT - 7 Records
* (Run Z_MAT_STOCK_REPORT with Plant 1000 to 2000, Min Stock = 0)
* ======================================================================
*
* Mat.Number | Description             | Plant | SLoc | Stock     | UoM | MatType | MatGroup
* -----------|-------------------------|-------|------|-----------|-----|---------|----------
* 100-300    | Turbine Blade Assembly  | 1000  | 0001 | 450.000   | PC  | FERT    | TURBINE
* 100-301    | Turbine Blade Assembly  | 1000  | 0002 | 120.000   | PC  | FERT    | TURBINE
* 200-110    | Hydraulic Pump Unit     | 1000  | 0001 |  85.500   | EA  | HALB    | HYDR
* 200-115    | Hydraulic Pump Unit     | 2000  | 0010 | 203.000   | EA  | HALB    | HYDR
* 300-001    | Steel Rod 12mm          | 1000  | 0003 |1250.000   | KG  | ROH     | STEEL
* 300-002    | Steel Rod 16mm          | 2000  | 0010 | 980.000   | KG  | ROH     | STEEL
* 400-500    | Bearing SKF 6205        | 1000  | 0001 | 600.000   | PC  | HIBE    | BEARING

* ======================================================================
* EXPECTED SUBTOTALS (Grouped by Plant + Material Group)
* ======================================================================
*
* Plant 1000 | TURBINE  → 570.000 PC
* Plant 1000 | HYDR     →  85.500 EA
* Plant 1000 | STEEL    → 1250.000 KG
* Plant 1000 | BEARING  → 600.000 PC
* Plant 2000 | HYDR     → 203.000 EA
* Plant 2000 | STEEL    → 980.000 KG
*
* GRAND TOTAL (qty across all UoM groups) : 3,688.500

* ======================================================================
* TEST CASES TO VERIFY
* ======================================================================
*
* TC01: Run with Plant = 1000 only
*        Expected: 5 records (100-300, 100-301, 200-110, 300-001, 400-500)
*
* TC02: Run with Material Group = TURBINE
*        Expected: 2 records (100-300, 100-301)
*
* TC03: Run with Min Stock = 200
*        Expected: 4 records (100-300=450, 200-115=203, 300-001=1250, 300-002=980)
*
* TC04: Double-click material 100-300
*        Expected: MM03 opens for material 100-300, Plant 1000
*
* TC05: Run with Material Type = ROH (Raw Material)
*        Expected: 2 records (300-001, 300-002)
*
* TC06: Export to Excel via ALV toolbar
*        Expected: spreadsheet opens with all 7 records and headers

* ======================================================================
* MATERIAL MASTER SETUP (If testing in sandbox/training system)
* Use MM01 to create the following materials in Plant 1000 / 2000:
* ======================================================================
*
* MATNR   | MTART | MATKL   | MEINS | MAKTX
* --------|-------|---------|-------|-------------------------
* 100-300 | FERT  | TURBINE | PC    | Turbine Blade Assembly
* 100-301 | FERT  | TURBINE | PC    | Turbine Blade Assembly
* 200-110 | HALB  | HYDR    | EA    | Hydraulic Pump Unit
* 200-115 | HALB  | HYDR    | EA    | Hydraulic Pump Unit
* 300-001 | ROH   | STEEL   | KG    | Steel Rod 12mm
* 300-002 | ROH   | STEEL   | KG    | Steel Rod 16mm
* 400-500 | HIBE  | BEARING | PC    | Bearing SKF 6205
*
* Use MIGO (Goods Receipt) to post stock into each material/plant/sloc
