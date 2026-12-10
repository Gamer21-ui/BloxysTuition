-- microsoft-office-course (2026-12-10). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 3: run the parts in order.

insert into parts (id, chapter_id, number, title, sort, body) values ('a487a5a9-6d90-5319-a2d9-1848c830e2fe', '63706bb7-d32f-5d5c-ab13-b662e60e589a', '7.1', 'XLOOKUP', 0, '## Why lookups
A lookup finds a value in one table and brings back related information, like a price for a product code or a grade for a mark.

## XLOOKUP (Microsoft 365 / Excel 2021+)
`=XLOOKUP(lookup_value, lookup_array, return_array, [if_not_found], [match_mode])`

`=XLOOKUP(A2, Products[Code], Products[Price], "No such code")`

- Looks **left or right**, and finds an **exact match** by default.
- **Approximate match** for bands: `=XLOOKUP(C2, Bands[Min], Bands[Grade], , -1)` (−1 = exact or next smaller). Great for grade boundaries and tax bands.
- Can return several columns at once.

> If the person you share with has old Excel, XLOOKUP shows #NAME?. Then use INDEX/MATCH.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('35ba59da-d902-5106-ad13-029077bbf588', '63706bb7-d32f-5d5c-ab13-b662e60e589a', '7.2', 'VLOOKUP and HLOOKUP', 1, '## VLOOKUP
`=VLOOKUP(lookup_value, table, column_number, FALSE)`
`=VLOOKUP(A2, $F$2:$H$50, 3, FALSE)`

Rules and traps:
- The lookup value must be in the **first column** of the table, so it can''t look left.
- **column_number** is counted from the table''s left edge; inserting a column breaks it.
- Always put **FALSE** (exact match) unless you really want bands. Forgetting it is the most common lookup bug.
- Lock the table with **$** before copying down.

**HLOOKUP** is the same idea for tables laid out in rows.

You''ll still see VLOOKUP everywhere in older files and job tests, so you need to know it.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('8f204ac6-0aa0-585b-a9fd-fa213e34a150', '63706bb7-d32f-5d5c-ab13-b662e60e589a', '7.3', 'INDEX and MATCH', 2, '## INDEX and MATCH
- **MATCH** finds the position: `=MATCH("Mouse", A2:A50, 0)` → 7 (0 = exact).
- **INDEX** returns the item at a position: `=INDEX(C2:C50, 7)`.
- Together: `=INDEX(C2:C50, MATCH(F2, A2:A50, 0))`. Looks in any direction, and works in every Excel version.

## Two-way lookup
Find the value where a row and a column meet (e.g. sales for a product in a given month):
`=INDEX(B2:M20, MATCH(P2, A2:A20, 0), MATCH(Q2, B1:M1, 0))`

## Which one to use
| Situation | Use |
|---|---|
| Microsoft 365 / Excel 2021+ | XLOOKUP |
| Must work in old Excel | INDEX/MATCH |
| Reading someone else''s file | Know VLOOKUP |') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('fd174858-884c-5934-abdf-0240b64d9e80', 'b83f63da-c3a7-5903-a778-72936efd900f', '8', 'Managing data', 7) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('8cfe3354-ba4f-553e-ad2f-d9e814db1f57', 'fd174858-884c-5934-abdf-0240b64d9e80', '8.1', 'Excel Tables', 0, '## Format as Table (Ctrl+T)
Turns a range into a **Table** with a name (Table Design > Table Name, e.g. `Sales`).
Benefits:
- **Grows automatically** when you add rows, so formulas and charts keep up.
- Formulas fill down the whole column by themselves.
- **Structured references**: `=SUM(Sales[Amount])` instead of `=SUM(D2:D500)`.
- Banded rows, filter buttons, and a **Total Row** (Table Design tab).

> Habit: any list of records becomes a Table straight away.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('142b8edd-4e2f-5fcf-a408-e6d28f6b5507', 'fd174858-884c-5934-abdf-0240b64d9e80', '8.2', 'Sorting and filtering', 1, '## Sorting (Data > Sort)
- Sort by one column (A→Z, smallest→largest) or by **several levels** (Region, then Amount largest first).
- Select the **whole** table first (or click inside a Table); sorting only one column scrambles your records.
- Custom lists let you sort Mon→Sun or Small/Medium/Large in a sensible order.

## Filtering (Ctrl+Shift+L)
- Show only the rows you want: by value, text ("contains"), number (top 10, above average), date or colour.
- **SUBTOTAL** / **AGGREGATE** count only the **visible** rows: `=SUBTOTAL(109, D2:D500)` sums what''s filtered.
- **FILTER function** (Microsoft 365): `=FILTER(Sales, Sales[Region]="Port Louis")` gives a live filtered copy in another place.
- **SORT / UNIQUE** functions: `=UNIQUE(Sales[Customer])`, `=SORT(...)`.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('38f1a619-9dc1-5d85-ae75-e7be574a2273', 'fd174858-884c-5934-abdf-0240b64d9e80', '8.3', 'Data validation', 2, '## Data validation (Data > Data Validation)
Stops bad data **before** it''s typed:
- **List**: a drop-down (`Paid, Unpaid, Late`) or a range of options.
- **Whole number / decimal** between limits (marks 0 to 100).
- **Date** within a range.
- **Custom** rule with a formula, e.g. no duplicates: `=COUNTIF($A:$A, A2)=1`.
- Add an **input message** (a hint) and an **error alert** (blocks or warns).

**Circle Invalid Data** finds entries that were already there before the rule.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('cc73f5ed-7221-51a5-af1a-0d502795d5da', 'fd174858-884c-5934-abdf-0240b64d9e80', '8.4', 'Conditional formatting', 3, '## Conditional formatting (Home tab)
Formatting that changes with the value:
- **Highlight rules**: greater than, between, text contains, duplicates.
- **Top/Bottom**: top 10, above average.
- **Data bars, colour scales, icon sets** for a quick visual.
- **Formula rules** for anything else, e.g. highlight a whole row when overdue:
  select the table, New Rule > use a formula > `=$E2<TODAY()`.

Manage Rules shows them all, in order. Don''t overdo it: too many colours hides what matters.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('8d5b6121-7917-5ad6-aa8b-7cf5c3c7f554', 'b83f63da-c3a7-5903-a778-72936efd900f', '9', 'Charts', 8) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('23b83ef7-b001-526b-a0dd-de612a1fffc1', '8d5b6121-7917-5ad6-aa8b-7cf5c3c7f554', '9.1', 'Choosing the right chart', 0, '## Pick the chart for the question
| Question | Chart |
|---|---|
| Compare categories | Column or bar (bar if names are long) |
| Change over time | Line |
| Parts of a whole (few parts) | Pie or doughnut (max 5–6 slices) |
| Relationship between two numbers | Scatter |
| Spread of values | Histogram / box & whisker |
| Running total build-up | Waterfall |

**Recommended Charts** (Insert tab) suggests options. If the chart doesn''t answer a question at a glance, it''s the wrong chart.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('a0747929-3214-5dcb-adef-8549fc5b8f00', '8d5b6121-7917-5ad6-aa8b-7cf5c3c7f554', '9.2', 'Building and formatting charts', 1, '## Building one
1. Select the data **with headers** (or click in a Table).
2. Insert > chart (or **Alt+F1** for a quick one on the same sheet, **F11** for a chart sheet).
3. Use the **+** button for chart elements: title, axis titles, data labels, legend.

## Making it clear
- A title that says the point: "Sales doubled after June", not just "Sales".
- Remove clutter: gridlines you don''t need, 3D effects, extra legends.
- Start bar/column axes at **zero**, or the chart misleads.
- **Select Data** to change ranges or switch rows and columns.
- Save a style you like as a **template** (right-click > Save as Template).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('f5c92a4f-86e2-5a59-ab08-c99364e47550', '8d5b6121-7917-5ad6-aa8b-7cf5c3c7f554', '9.3', 'Sparklines and combo charts', 2, '## Sparklines (Insert > Sparklines)
Tiny charts **inside a cell**, one per row: perfect for showing each student''s trend across tests, or each product''s monthly sales, next to the numbers.

## Combo charts
Two chart types on one chart, often with a **secondary axis**: e.g. revenue as columns (Rs) and profit margin as a line (%). Insert > Combo, then tick Secondary Axis for the second series.

## Dynamic charts
Build the chart on a **Table** (or on a PivotTable, chapter 10) and it updates when new rows are added.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('bd6750ba-5220-5fa0-a4d1-b9c595041533', 'b83f63da-c3a7-5903-a778-72936efd900f', '10', 'PivotTables', 9) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('4732beee-3953-54b9-ae1e-259fcece977c', 'bd6750ba-5220-5fa0-a4d1-b9c595041533', '10.1', 'Creating a PivotTable', 0, '## What a PivotTable does
Summarises thousands of rows in seconds, with no formulas: total sales by region, average mark by class, count of orders by month.

## Making one
1. Click in clean data (ideally a **Table**: headers, no blank rows).
2. Insert > **PivotTable** > New Worksheet.
3. Drag fields into the four areas:

| Area | Holds |
|---|---|
| Rows | Categories down the side (Region) |
| Columns | Categories across the top (Month) |
| Values | What to calculate (Sum of Amount) |
| Filters | Filter the whole report (Year) |

New data added? Right-click > **Refresh** (or Data > Refresh All).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('86f0b00c-20b4-569c-aa74-f7e4f806c237', 'bd6750ba-5220-5fa0-a4d1-b9c595041533', '10.2', 'Grouping, calculations and filters', 1, '## Changing the calculation
In Values, click the field > **Value Field Settings**: Sum, Count, Average, Max…
**Show Values As**: % of grand total, % of row, running total, rank.

## Grouping
- Dates group into **months, quarters, years** (right-click > Group).
- Numbers group into **bands** (marks in 10s, ages 18–24…).

## Filtering and sorting
- Filter on the row labels, or show the **Top 10**.
- Sort largest first to see what matters.
- **Calculated Field** adds your own formula (e.g. Profit = Revenue − Cost) inside the pivot.

> Double-click any number in a PivotTable to see the exact rows behind it.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('e5595df2-58cc-5ee2-a8b8-39fb148b537f', 'bd6750ba-5220-5fa0-a4d1-b9c595041533', '10.3', 'PivotCharts, slicers and dashboards', 2, '## PivotCharts
PivotTable Analyze > **PivotChart**: a chart that changes with the pivot.

## Slicers and timelines
- **Slicers** are big filter buttons (Insert > Slicer), great for people who don''t know Excel.
- **Timelines** filter by date with a slider.
- One slicer can control **several pivots** (Report Connections), and that''s the start of a dashboard.

## A simple dashboard
One sheet with: 3–4 key numbers at the top, 2–3 PivotCharts, slicers on the side. Hide gridlines (View tab), line things up, and keep the raw data on a separate sheet.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('2853e3eb-389e-5c13-adbb-92fb13639e92', 'b83f63da-c3a7-5903-a778-72936efd900f', '11', 'Cleaning and importing data', 10) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('cd5a3231-2cb0-5d59-a394-15c72f9edab0', '2853e3eb-389e-5c13-adbb-92fb13639e92', '11.1', 'Common data problems', 0, '## Spot the problems first
- Extra spaces, odd capitals (`rose hill`, `Rose Hill `)
- Numbers or dates stored as **text**
- **Duplicates**
- Several things in one cell (`Doe, John - Form 4`)
- Blank rows, merged cells, totals mixed in with data
- Different spellings of the same thing (`Port-Louis`, `Port Louis`, `PL`)

> Never clean the original. Keep a raw copy and clean a copy of it.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('ec593aeb-59de-59dc-a743-03f7f9f1ba87', '2853e3eb-389e-5c13-adbb-92fb13639e92', '11.2', 'Built-in cleaning tools', 1, '## Quick tools
| Tool | Where | Fixes |
|---|---|---|
| Remove Duplicates | Data tab | Duplicate rows |
| Text to Columns | Data tab | Splits one column into several |
| Flash Fill | Ctrl+E | Pattern-based splitting/joining |
| Find & Replace | Ctrl+H | Wrong spellings, stray characters |
| Go To Special > Blanks | F5 > Special | Selects every empty cell at once |
| TRIM / PROPER / VALUE | Formulas | Spaces, case, text-numbers |

After using formulas to clean, **Copy > Paste Special > Values** to keep the results and drop the formulas.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('49c67dc3-739f-50d6-a7c8-222719081e88', '2853e3eb-389e-5c13-adbb-92fb13639e92', '11.3', 'Power Query basics', 2, '## Power Query (Data > Get Data)
A tool that **records your cleaning steps** so you can repeat them on next month''s file with one click (Refresh).

Typical flow:
1. Get Data from a file (CSV, Excel, a folder of files) or a web table.
2. In the Power Query Editor: remove columns, change data types, split columns, trim, replace values, remove duplicates, filter rows.
3. Every step is listed under **Applied Steps** (you can undo or change any of them).
4. **Close & Load** to a Table.

Use it when the same messy data arrives again and again. It''s one of the most valuable skills for office jobs.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('eb4b1068-c347-5e95-aeba-341739c91148', 'b83f63da-c3a7-5903-a778-72936efd900f', '12', 'What-if analysis and finance', 11) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('c5df706d-0fc8-5c7c-a106-565e7d1b065d', 'eb4b1068-c347-5e95-aeba-341739c91148', '12.1', 'Building a budget model', 0, '## A good model layout
1. **Inputs** (assumptions) in one clearly coloured area: prices, quantities, rates.
2. **Calculations** that only refer to inputs, never to typed numbers.
3. **Outputs**: the answers (profit, balance, totals).

Change one input and everything updates. That''s the whole point of a spreadsheet model.

## Simple budget
Columns: Month | Income | Expenses by category | Net = Income − Expenses | Running balance = previous balance + Net.
Add a chart of the running balance, and conditional formatting for months that go negative.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('ac01d4f7-aacc-57d4-a944-bd9801c3627c', 'eb4b1068-c347-5e95-aeba-341739c91148', '12.2', 'Goal Seek, scenarios and data tables', 1, '## Goal Seek (Data > What-If Analysis)
Works **backwards**: "What price do I need for profit to be Rs 10,000?" Set cell = profit, to value = 10000, by changing = price.

## Scenario Manager
Saves sets of inputs (Best case / Expected / Worst case) and switches between them, or builds a summary report.

## Data Tables
Shows results for **many input values at once**, e.g. profit for prices from Rs 100 to Rs 200 in steps of 10 (one-variable), or for price × quantity combinations (two-variable).

> Break-even: set up revenue and total cost, then Goal Seek profit = 0 by changing quantity.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('ca28d73f-5236-5eb9-adcb-23df9e1b8d54', 'eb4b1068-c347-5e95-aeba-341739c91148', '12.3', 'Financial functions', 2, '## Money functions
| Function | Answers | Example |
|---|---|---|
| PMT | Monthly repayment on a loan | `=PMT(8%/12, 36, -500000)` |
| FV | What savings grow to | `=FV(4%/12, 60, -2000)` |
| PV | What future money is worth today | |
| NPER | How many payments to pay something off | |
| RATE | The interest rate being charged | |

Rules:
- Match the time units: **monthly** payments → rate **/12** and periods in **months**.
- Money you pay out is **negative**, money you receive is positive. That''s why the loan above is −500000.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('d5933e38-14ec-556b-a16d-84fc3357ade0', 'b83f63da-c3a7-5903-a778-72936efd900f', '13', 'Protecting, printing and sharing workbooks', 12) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('88e7f59a-a995-5218-a8c8-a64be0d179c9', 'd5933e38-14ec-556b-a16d-84fc3357ade0', '13.1', 'Protecting sheets and workbooks', 0, '## Protect a sheet (Review > Protect Sheet)
1. First **unlock** the cells people may type in (Format Cells > Protection > untick Locked).
2. Then protect the sheet, so only those cells can be changed and the formulas are safe.

## Protect the workbook
- **Protect Workbook** stops people adding, deleting or renaming sheets.
- **Encrypt with Password** (File > Info) stops the file opening at all. Lose the password and the file is gone.

> Sheet protection prevents mistakes; it isn''t real security. Don''t rely on it for confidential data.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);
