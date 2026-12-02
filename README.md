# Bank Balance Dashboard (SAP ABAP FI + Chart.js)

An SAP ABAP Financial Accounting (FI) bank balance dashboard (`Z_K_ODEV6`) that dynamically queries New G/L balances (`FAGLFLEXT`) using RTTI and displays a split-screen UI combining an **OO ALV Grid** with embedded **Chart.js** interactive charts via `CL_GUI_HTML_VIEWER`.

## Features

- **Selection Screen (`Z_K_ODEV6_TOP` / `SEL`)**: Filters by Company Code (`P_BUKRS`, validated against `T001`), Fiscal Year (`P_RYEAR`), Posting Period (`P_PERIOD`, 1–16), House Bank (`S_HBKID`), and Currency (`S_WAERS`).
- **Dynamic New G/L Balance Aggregation**:
  - Reads house banks, accounts, and G/L texts from `T012`, `T012K`, `T012T`, `BNKA`, and `SKAT`.
  - Dynamically constructs the `FAGLFLEXT` field list (`RACCT`, `TSLVT`, `HSLVT`, `TSL01..TSLnn`, `HSL01..HSLnn`) up to `P_PERIOD` using **RTTI** (`CL_ABAP_STRUCTDESCR` / `CL_ABAP_TABLEDESCR`), querying ledger `'0L'` and summing cumulative transaction currency (`IPB`) and local currency (`UPB`) balances.
- **Split-Screen Interactive Dashboard (`Screen 0100`)**:
  - Docked `CL_GUI_DOCKING_CONTAINER` divided via `CL_GUI_SPLITTER_CONTAINER` (60% top / 40% bottom):
    - **Top Pane (`CL_GUI_ALV_GRID`)**: Bank account list with summed `IPB` and `UPB` columns (`DO_SUM = abap_true`).
    - **Bottom Pane (`CL_GUI_HTML_VIEWER`)**: Embedded dark-themed HTML dashboard using **Chart.js 2.9.4** rendering interactive **Pie** and **Bar** charts of `UPB` balances grouped by bank.

## Repository Contents

| File | Description |
| :--- | :--- |
| `Z_K_ODEV6.abap` | Main executable report |
| `Z_K_ODEV6_TOP.abap` | Types, GUI containers/controls, and selection screen |
| `Z_K_ODEV6_SEL.abap` | Selection screen validation (`P_PERIOD` range) |
| `Z_K_ODEV6_O01.abap` | PBO module `STATUS_0100` |
| `Z_K_ODEV6_I01.abap` | PAI module `USER_COMMAND_0100` |
| `Z_K_ODEV6_F01.abap` | Dynamic RTTI `FAGLFLEXT` query, ALV grid, and HTML/Chart.js builder |
| `index.html` | Standalone HTML / Chart.js dashboard reference template |

## Required SAP Objects

- **Standard FI Tables**: `T001`, `T012`, `T012K`, `T012T`, `BNKA`, `SKAT`, `FAGLFLEXT`
- **Dynpro Screen (`SE80`)**: Screen `0100` with GUI Status `STATUS_100` and Title `TITLE_100`

## How to Run in SAP GUI

1. Create report `Z_K_ODEV6` and its 5 includes in `SE80`.
2. Create Screen `0100` calling `STATUS_0100` (PBO) and `USER_COMMAND_0100` (PAI), and maintain `TEXT-B01`/`TEXT-B02`.
3. Activate (`Ctrl+F3`) and execute via `SE38` (`F8`).

> **Note:** The embedded HTML viewer loads Chart.js 2.9.4 from CDN, so the SAP GUI browser control requires outbound internet access to render the charts.
