*&---------------------------------------------------------------------*
*& Screen     : 0100
*& Program    : Z_MAT_STOCK_REPORT
*& Description: Main screen containing ALV Grid container
*&
*& To create this screen in SAP:
*&   1. Go to SE51 → Enter program Z_MAT_STOCK_REPORT → Screen 100
*&   2. Create screen, set attributes (Normal, Full screen)
*&   3. In Layout Editor: Insert → Custom Control → Name = MAIN_CONTAINER
*&   4. Stretch to fill full screen area
*&   5. Save and activate
*&---------------------------------------------------------------------*

* ======================================================================
* SCREEN 0100 - FLOW LOGIC
* (Paste this into the Flow Logic tab of Screen 100 in SE51)
* ======================================================================

PROCESS BEFORE OUTPUT.
  MODULE status_0100.

PROCESS AFTER INPUT.
  MODULE user_command_0100.

* ======================================================================
* PF-STATUS: MAIN100
* (Create via SE41 → Program Z_MAT_STOCK_REPORT → Status MAIN100)
*
* Assign the following function codes to toolbar buttons:
*   BACK   = Back (F3)
*   EXIT   = Exit (Shift+F3)
*   CANCEL = Cancel (F12)
*
* The ALV Grid handles its own internal toolbar buttons automatically.
* ======================================================================

* ======================================================================
* TITLE BAR: TITLE100
* (Create via SE41 → same program → Title List → TITLE100)
*   Title text: "Material Inventory Overview - Unrestricted Stock"
* ======================================================================
