# SAP ABAP — Custom ALV Report: Material Inventory Overview

> **Capstone Project 2026 | SAP ABAP Development Track | KIIT**

---

## Project Details

| Field | Details |
|-------|---------|
| **Student Name** | [Your Full Name] |
| **Roll Number** | [Your Roll Number] |
| **Batch / Program** | SAP ABAP — 2026 |
| **Transaction Code** | `ZMAT` |
| **Program Name** | `Z_MAT_STOCK_REPORT` |
| **Submission Date** | April 21, 2026 |

---

## Overview

This project implements a **Custom ALV (ABAP List Viewer) Report** in SAP for displaying Material Inventory — Unrestricted Stock across plants and storage locations. The report is built using the **Object-Oriented ALV approach** (`CL_GUI_ALV_GRID`) and addresses real business reporting gaps in the SAP Materials Management (MM) module.

**Fictitious Company:** TechNova Enterprises Pvt. Ltd.

---

## Problem Statement

Standard SAP transactions (MMBE, MB52) did not provide:
- A consolidated, filterable view of stock across multiple plants in one screen
- Dynamic filtering by material type, material group, and minimum stock threshold
- Drill-down from stock overview directly into material master details
- Subtotals and grand totals grouped by plant and material group

---

## Solution

Custom ABAP program `Z_MAT_STOCK_REPORT` registered as transaction `ZMAT` with:

- **Parameterized selection screen** (plant range, material filters, min stock)
- **Interactive ALV Grid** with striped rows, sort, filter, sum toolbar
- **Subtotals** grouped by Plant + Material Group
- **Grand Total** row at the bottom
- **Drill-down** on double-click → opens MM03 (Display Material)
- **Export** to Excel / PDF from the ALV toolbar
- **Authorization check** per plant (WERKS field)

---

## Repository Structure

```
sap-abap-project/
│
├── src/
│   ├── Z_MAT_STOCK_REPORT.abap        ← Main ABAP report program
│   ├── ZS_MAT_STOCK_DDIC.abap         ← Data Dictionary structure definition
│   ├── SCREEN_0100_flow_logic.abap    ← Screen 100 PBO/PAI flow logic
│   └── Z_MAT_STOCK_TEST_DATA.abap     ← Test cases & expected output
│
├── transport/
│   └── TRANSPORT_REQUEST.txt          ← STMS transport documentation
│
├── docs/
│   └── SAP_ABAP_Project_Report.pdf    ← Full project documentation (PDF)
│
└── README.md
```

---

## Tech Stack

| Component | Details |
|-----------|---------|
| SAP Platform | SAP ECC 6.0 / S/4HANA 2021 |
| Language | ABAP |
| ALV Component | `CL_GUI_ALV_GRID` (OOP approach) |
| Key Tables | `MARA`, `MARD`, `MAKT`, `T001W` |
| Dev Tools | SE38, SE11, SE51, SE41, SM30 |
| Transport | STMS — DEV → QAS → PRD |
| Authorization | `AUTHORITY-CHECK` on WERKS |

---

## SAP Tables Used

| Table | Description |
|-------|-------------|
| `MARA` | General Material Data (material type, group, UoM) |
| `MARD` | Storage Location Stock Data (plant, sloc, unrestricted qty) |
| `MAKT` | Material Descriptions (language-dependent) |
| `T001W` | Plant Master Data |

---

## Key ABAP Concepts Demonstrated

- `SELECT ... INNER JOIN ... LEFT OUTER JOIN` across multiple tables
- Object-Oriented ALV: `CL_GUI_CUSTOM_CONTAINER` + `CL_GUI_ALV_GRID`
- Event handling with local class `LCL_EVENT_HANDLER` for `DOUBLE_CLICK`
- `AUTHORITY-CHECK OBJECT` for plant-level authorization
- `SET HANDLER` for ALV events
- `CALL TRANSACTION` with authority-check for drill-down navigation
- `LVC_S_FCAT` field catalog with `DO_SUM` for column totals
- `LVC_S_SORT` with `SUBTOT` flag for grouped subtotals
- `LVC_S_LAYO` layout with `ZEBRA` striped row pattern
- `DISVARIANT` for ALV layout save/restore
- `DEFINE ... END-OF-DEFINITION` macro for field catalog builder
- Screen programming: PBO/PAI modules, PF-Status, Title Bar

---

## How to Deploy in SAP

1. **Create Program** → SE38 → `Z_MAT_STOCK_REPORT` → paste source code → Activate
2. **Create Structure** → SE11 → `ZS_MAT_STOCK` → add fields per DDIC file → Activate
3. **Create Screen 100** → SE51 → add Custom Control `MAIN_CONTAINER` → Activate
4. **Create PF-Status** → SE41 → `MAIN100` → add BACK/EXIT/CANCEL → Activate
5. **Register Transaction** → SE93 → `ZMAT` → point to `Z_MAT_STOCK_REPORT` → Save
6. **Test** → run `ZMAT` or `Z_MAT_STOCK_REPORT` via SE38 → F8

---

## Test Cases

| TC | Input | Expected Output |
|----|-------|-----------------|
| TC01 | Plant = 1000 only | 5 records |
| TC02 | Mat. Group = TURBINE | 2 records |
| TC03 | Min Stock = 200 | 4 records |
| TC04 | Double-click row 100-300 | MM03 opens for 100-300 |
| TC05 | Mat. Type = ROH | 2 records (Steel Rods) |
| TC06 | Export button | Excel file downloads |

---

## Screenshots

| Screen | Description |
|--------|-------------|
| Selection Screen | Plant range, material filters, output options |
| ALV Grid Output | 7 material records with striped rows |
| Subtotals View | Grouped by Plant + Mat. Group with Grand Total |
| Drill-down MM03 | Material detail screen on double-click |

*(See full project documentation PDF in `/docs/` folder)*

---

## Future Enhancements

- SAP Fiori tile via OData service
- BW/BI integration for historical trend analysis
- Reorder point alerts based on MRP data (MARC table)
- AI-assisted anomaly detection via SAP AI Core
- Multi-plant side-by-side comparison view

---

## License

This project is submitted for educational purposes as part of the KIIT SAP ABAP Capstone Project 2026.
