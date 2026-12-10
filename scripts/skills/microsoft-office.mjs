// Microsoft Office skills course (Excel focus, then Word). Notes only for now: no quizzes, games or lessons yet.
// Shortcuts are for Windows (on Mac use Cmd for Ctrl). Functions are for Microsoft 365 / Excel 2021+.
// Lives under the O Level tab (tier "O") so it needs no new level; students pick the subject "Microsoft Office".

const n = (s) => s.trim();

export default [{
  slug: "o-microsoft-office", code: "MS-OFFICE", title: "Microsoft Office: Excel & Word", tier: "O", color: "#16a34a", icon: "table",
  exam_label: "Skills course · Excel first, then Word",
  description: "From your first spreadsheet to PivotTables, lookups and dashboards, then professional Word documents. Built around Microsoft Office Specialist skills.",
  notesOnly: true,
  chapters: [
    { n: "1", t: "Getting started with Office", parts: ["1.1 Files, saving and OneDrive", "1.2 The ribbon and shortcuts"], q: [], notes: [n(`
## Files and versions
- **Excel** files: \`.xlsx\` (normal), \`.xlsm\` (with macros), \`.csv\` (plain data, no formatting, one sheet only).
- **Word** files: \`.docx\`; export to **PDF** when sending something that must not change (File > Save As > PDF).
- **Save** (Ctrl+S) often. **Save As** (F12) to make a copy with a new name.
- Good file names: \`2026-12-Budget-v2.xlsx\` beats \`Book1 final FINAL.xlsx\`.

## OneDrive and AutoSave
Saving to **OneDrive** turns on **AutoSave** and **version history** (File > Info > Version History), so you can go back to an older copy. It also lets you **share** a link and work on the same file with someone else at the same time.

> Habit: create one folder per course or project, and keep everything for it there.`), n(`
## The ribbon
The **ribbon** is the toolbar at the top, split into **tabs** (Home, Insert, Page Layout, Formulas, Data, Review, View) and **groups** inside each tab. **Tell me / Search** (Alt+Q) finds any command by name.

## Shortcuts worth learning first
| Shortcut | Does |
|---|---|
| Ctrl+C / X / V | Copy / cut / paste |
| Ctrl+Z / Y | Undo / redo |
| Ctrl+S | Save |
| Ctrl+F / H | Find / replace |
| Ctrl+A | Select all |
| Ctrl+P | Print |
| Alt | Shows letter keys for every ribbon button |

> Tip: the **Quick Access Toolbar** (top left) can hold the buttons you use most.`)] },

    { n: "2", t: "Excel basics", parts: ["2.1 Workbooks, sheets and cells", "2.2 Entering and editing data", "2.3 Formatting cells"], q: [], notes: [n(`
## The building blocks
- A **workbook** is the file. It holds **worksheets** (tabs at the bottom).
- A **cell** is where a column (letter) meets a row (number): **B3** = column B, row 3.
- A **range** is a block of cells: **A1:C10**.
- The **Name Box** (left of the formula bar) shows where you are; type a cell there to jump to it.
- The **formula bar** shows what is really in a cell (the formula, not just its result).

## Moving around
| Keys | Moves |
|---|---|
| Ctrl+Arrow | To the edge of the data |
| Ctrl+Home / End | To A1 / last used cell |
| Ctrl+PgUp / PgDn | Previous / next sheet |
| Shift+Arrow | Extends the selection |`), n(`
## Types of data
- **Numbers** line up on the right; **text** on the left. A number that lines up left is probably stored as text and won't add up.
- **Dates** are really numbers (days since 1900), so you can subtract them.

## Editing
- Type over a cell to replace it; **F2** to edit inside it; **Delete** to clear it.
- **Fill handle** (small square at the bottom right of a selection): drag to copy, or to continue a pattern (Mon, Tue…; 1, 2, 3…).
- **Flash Fill** (Ctrl+E): type one example of the pattern you want (like first names from full names) and Excel fills the rest.
- Insert / delete rows and columns: right-click the row number or column letter.

> Rule: one type of thing per column, one record per row, no blank rows in the middle. Every later chapter depends on this.`), n(`
## Number formats (Home > Number)
| Format | Example |
|---|---|
| Currency / Accounting | Rs 1,250.00 |
| Percentage | 15% |
| Date | 10/12/2026 |
| Number with 1,000 separator | 12,500 |

Formatting changes how a value **looks**, not the value itself: 0.155 shown as 16% is still 0.155 in calculations.

## Making it readable
- **Bold** headers, **wrap text**, **merge & center** only for titles (merged cells break sorting).
- **Borders** and **fill colour** for tables; **Format Painter** copies formatting.
- **Freeze Panes** (View tab) keeps headers visible while scrolling.
- Column too narrow (#####)? Double-click the column border to **AutoFit**.`)] },

    { n: "3", t: "Formulas and cell references", parts: ["3.1 Writing formulas", "3.2 Relative, absolute and mixed references", "3.3 Errors and checking formulas"], q: [], notes: [n(`
## Writing a formula
Every formula starts with **=**. Use cell references, not typed numbers, so results update when the data changes: \`=B2*C2\`, not \`=5*20\`.

## Operators and order
| Operator | Meaning |
|---|---|
| + − * / | Add, subtract, multiply, divide |
| ^ | Power (\`=2^3\` = 8) |
| & | Join text (\`=A2&" "&B2\`) |

Excel follows **BODMAS**: brackets, powers, × and ÷, then + and −. \`=10+5*2\` = 20, \`=(10+5)*2\` = 30.

## Other sheets
\`=Sales!B4\` reads B4 on the sheet named Sales.`), n(`
## Relative references (A1)
When you copy a formula down, references **move with it**: \`=B2*C2\` in row 2 becomes \`=B3*C3\` in row 3. This is usually what you want.

## Absolute references ($A$1)
A **$** locks the column and/or row so it **doesn't move** when copied. Use it for a single fixed cell such as a tax rate:
\`=B2*$F$1\` copied down still points at F1.
Press **F4** while the cursor is on a reference to cycle: A1 → $A$1 → A$1 → $A1.

## Mixed references
- **$A1**: column locked, row moves.
- **A$1**: row locked, column moves.
Used for grids like a multiplication table: \`=$A2*B$1\`.

## Named ranges
Name a cell (type in the Name Box, e.g. \`TaxRate\`), then write \`=B2*TaxRate\`. Clearer than $F$1.`), n(`
## Common errors
| Error | Usually means |
|---|---|
| #DIV/0! | Dividing by zero or an empty cell |
| #NAME? | Function name spelt wrong, or text without quotes |
| #VALUE! | Wrong type, e.g. adding text |
| #REF! | A referenced cell was deleted |
| #N/A | A lookup didn't find a match |
| ##### | Column too narrow (not really an error) |

## Checking your work
- **Ctrl+\`** (grave accent) shows all formulas instead of results.
- **Trace Precedents / Dependents** (Formulas tab) draws arrows showing what feeds what.
- **Evaluate Formula** steps through a calculation one part at a time.
- Sanity check: does the answer roughly make sense? Estimate it in your head first.`)] },

    { n: "4", t: "Essential functions", parts: ["4.1 SUM, AVERAGE, MIN, MAX", "4.2 COUNT, COUNTA, COUNTBLANK", "4.3 ROUND and simple maths functions"], q: [], notes: [n(`
## What a function is
A **function** is a built-in formula: \`=NAME(arguments)\`. Arguments go in brackets, separated by commas.

| Function | Gives | Example |
|---|---|---|
| SUM | Total | \`=SUM(B2:B20)\` |
| AVERAGE | Mean | \`=AVERAGE(B2:B20)\` |
| MIN / MAX | Smallest / largest | \`=MAX(B2:B20)\` |
| MEDIAN | Middle value | \`=MEDIAN(B2:B20)\` |

- **AutoSum** (Alt+=) writes a SUM for the cells above or to the left.
- The **status bar** (bottom right) shows sum, average and count of any selection without writing a formula.
- Empty cells are ignored by AVERAGE; zeros are not. That changes the answer.`), n(`
## Counting
| Function | Counts |
|---|---|
| COUNT | Cells with **numbers** |
| COUNTA | Cells that are **not empty** (numbers or text) |
| COUNTBLANK | Empty cells |

Example: in a class list, \`=COUNTA(A2:A40)\` counts students; \`=COUNT(C2:C40)\` counts how many have a mark entered; \`=COUNTBLANK(C2:C40)\` shows who's missing one.

> Counting with a condition (like "how many passed") is COUNTIF, in chapter 5.`), n(`
## Rounding properly
Formatting only **hides** decimals; ROUND actually **changes** the value.
| Function | Example | Result |
|---|---|---|
| ROUND | \`=ROUND(3.456, 2)\` | 3.46 |
| ROUNDUP / ROUNDDOWN | \`=ROUNDUP(3.41, 0)\` | 4 |
| INT | \`=INT(7.9)\` | 7 |

## Other useful maths
- **ABS**: size of a number without its sign (\`=ABS(-5)\` = 5).
- **MOD**: remainder (\`=MOD(17, 5)\` = 2). Handy for "every 3rd row".
- **SUMPRODUCT**: multiplies two ranges and adds the results, e.g. quantity × price for a whole order in one formula: \`=SUMPRODUCT(B2:B10, C2:C10)\`.
- **RAND / RANDBETWEEN**: random numbers for practice data.`)] },

    { n: "5", t: "Logical and conditional functions", parts: ["5.1 IF and comparisons", "5.2 Nested IF, IFS, AND, OR", "5.3 COUNTIF(S), SUMIF(S), AVERAGEIF(S)", "5.4 IFERROR"], q: [], notes: [n(`
## Comparisons
\`=\`, \`<>\` (not equal), \`>\`, \`<\`, \`>=\`, \`<=\` give TRUE or FALSE.

## IF
\`=IF(test, value_if_true, value_if_false)\`

\`=IF(C2>=50, "Pass", "Fail")\`
\`=IF(B2>1000, B2*5%, 0)\` (5% bonus over 1,000)

- Text results need **quotes**; numbers and cell references don't.
- Keep the pass mark in a cell (\`$F$1\`) instead of typing 50 inside every formula.`), n(`
## More than two outcomes
**Nested IF**: \`=IF(C2>=80,"A",IF(C2>=65,"B",IF(C2>=50,"C","U")))\`. Check the highest first.
**IFS** (cleaner): \`=IFS(C2>=80,"A", C2>=65,"B", C2>=50,"C", TRUE,"U")\`

## Combining conditions
- **AND**: all must be true. \`=IF(AND(C2>=50, D2>=50), "Pass both", "Retake")\`
- **OR**: at least one true. \`=IF(OR(E2="Absent", C2=""), "Check", "OK")\`
- **NOT** flips TRUE/FALSE.

> For many grade bands, a lookup table with XLOOKUP (chapter 7) is easier to maintain than a long IFS.`), n(`
## Conditional counting and adding
| Function | Example | Meaning |
|---|---|---|
| COUNTIF | \`=COUNTIF(C2:C40, ">=50")\` | How many passed |
| SUMIF | \`=SUMIF(A2:A100, "Rose Hill", D2:D100)\` | Total sales in Rose Hill |
| AVERAGEIF | \`=AVERAGEIF(B2:B40, "Form 4", C2:C40)\` | Form 4's average mark |
| COUNTIFS / SUMIFS / AVERAGEIFS | \`=SUMIFS(D:D, A:A, "Rose Hill", B:B, "Mouse")\` | Several conditions together |

- Conditions are text in quotes: \`">=50"\`. To use a cell: \`">="&F1\`.
- Wildcards: \`"*mouse*"\` = contains "mouse".
- In the **-IFS** versions the sum range comes **first**; in SUMIF it comes last. A common mix-up.`), n(`
## Catching errors
\`=IFERROR(formula, what_to_show_instead)\`

\`=IFERROR(B2/C2, 0)\` shows 0 instead of #DIV/0!
\`=IFERROR(XLOOKUP(...), "Not found")\`

- **IFNA** only catches #N/A (lookups), so real mistakes still show.
- Don't hide every error: an error is often telling you the data is wrong. Use IFERROR only where an error is expected and harmless.`)] },

    { n: "6", t: "Text and date functions", parts: ["6.1 Cleaning and splitting text", "6.2 Joining text", "6.3 Dates and times"], q: [], notes: [n(`
## Cleaning text
| Function | Does | Example |
|---|---|---|
| TRIM | Removes extra spaces | \`=TRIM(A2)\` |
| UPPER / LOWER / PROPER | Changes case | \`=PROPER("jOHN doe")\` → John Doe |
| LEN | Number of characters | \`=LEN(A2)\` |
| SUBSTITUTE | Replaces text | \`=SUBSTITUTE(A2,"-","")\` |

## Splitting text
- **LEFT / RIGHT / MID**: \`=LEFT(A2,3)\`, \`=MID(A2,4,2)\`.
- **FIND / SEARCH**: position of a character, e.g. where the space is in a full name.
- **TEXTBEFORE / TEXTAFTER** (Microsoft 365): \`=TEXTBEFORE(A2," ")\` = first name.
- **TEXTSPLIT** splits into several cells; **Data > Text to Columns** does it without formulas.`), n(`
## Joining
- **&**: \`=A2&" "&B2\`
- **CONCAT**: \`=CONCAT(A2," ",B2)\`
- **TEXTJOIN**: joins a whole range with a separator and can skip blanks: \`=TEXTJOIN(", ", TRUE, A2:A10)\`.

## Numbers inside text
\`="Total: "&B10\` loses the formatting. Use **TEXT**:
\`="Total: Rs "&TEXT(B10,"#,##0.00")\`
\`=TEXT(A2,"dddd")\` → the weekday name of a date.

## Text to numbers
Numbers stored as text (green triangle in the corner)? Use **VALUE**, or the warning menu's "Convert to Number".`), n(`
## How Excel stores dates
A date is a **serial number** (1 = 1 Jan 1900), and a time is a **fraction of a day** (0.5 = midday). That's why you can subtract dates to get days.

| Function | Gives |
|---|---|
| TODAY() / NOW() | Today's date / date and time (updates every time the file recalculates) |
| DAY / MONTH / YEAR | Parts of a date |
| DATE(y,m,d) | Builds a date |
| EDATE(date, months) | Same day, n months later (due dates) |
| EOMONTH(date, 0) | Last day of that month |
| NETWORKDAYS(start, end) | Working days between two dates |
| WEEKDAY | Day number (1 = Sunday by default) |

Age in years: \`=DATEDIF(B2, TODAY(), "Y")\`.
Shortcuts: **Ctrl+;** puts in today's date as a fixed value; **Ctrl+Shift+;** the time.`)] },

    { n: "7", t: "Lookup functions", parts: ["7.1 XLOOKUP", "7.2 VLOOKUP and HLOOKUP", "7.3 INDEX and MATCH"], q: [], notes: [n(`
## Why lookups
A lookup finds a value in one table and brings back related information, like a price for a product code or a grade for a mark.

## XLOOKUP (Microsoft 365 / Excel 2021+)
\`=XLOOKUP(lookup_value, lookup_array, return_array, [if_not_found], [match_mode])\`

\`=XLOOKUP(A2, Products[Code], Products[Price], "No such code")\`

- Looks **left or right**, and finds an **exact match** by default.
- **Approximate match** for bands: \`=XLOOKUP(C2, Bands[Min], Bands[Grade], , -1)\` (−1 = exact or next smaller). Great for grade boundaries and tax bands.
- Can return several columns at once.

> If the person you share with has old Excel, XLOOKUP shows #NAME?. Then use INDEX/MATCH.`), n(`
## VLOOKUP
\`=VLOOKUP(lookup_value, table, column_number, FALSE)\`
\`=VLOOKUP(A2, $F$2:$H$50, 3, FALSE)\`

Rules and traps:
- The lookup value must be in the **first column** of the table, so it can't look left.
- **column_number** is counted from the table's left edge; inserting a column breaks it.
- Always put **FALSE** (exact match) unless you really want bands. Forgetting it is the most common lookup bug.
- Lock the table with **$** before copying down.

**HLOOKUP** is the same idea for tables laid out in rows.

You'll still see VLOOKUP everywhere in older files and job tests, so you need to know it.`), n(`
## INDEX and MATCH
- **MATCH** finds the position: \`=MATCH("Mouse", A2:A50, 0)\` → 7 (0 = exact).
- **INDEX** returns the item at a position: \`=INDEX(C2:C50, 7)\`.
- Together: \`=INDEX(C2:C50, MATCH(F2, A2:A50, 0))\`. Looks in any direction, and works in every Excel version.

## Two-way lookup
Find the value where a row and a column meet (e.g. sales for a product in a given month):
\`=INDEX(B2:M20, MATCH(P2, A2:A20, 0), MATCH(Q2, B1:M1, 0))\`

## Which one to use
| Situation | Use |
|---|---|
| Microsoft 365 / Excel 2021+ | XLOOKUP |
| Must work in old Excel | INDEX/MATCH |
| Reading someone else's file | Know VLOOKUP |`)] },

    { n: "8", t: "Managing data", parts: ["8.1 Excel Tables", "8.2 Sorting and filtering", "8.3 Data validation", "8.4 Conditional formatting"], q: [], notes: [n(`
## Format as Table (Ctrl+T)
Turns a range into a **Table** with a name (Table Design > Table Name, e.g. \`Sales\`).
Benefits:
- **Grows automatically** when you add rows, so formulas and charts keep up.
- Formulas fill down the whole column by themselves.
- **Structured references**: \`=SUM(Sales[Amount])\` instead of \`=SUM(D2:D500)\`.
- Banded rows, filter buttons, and a **Total Row** (Table Design tab).

> Habit: any list of records becomes a Table straight away.`), n(`
## Sorting (Data > Sort)
- Sort by one column (A→Z, smallest→largest) or by **several levels** (Region, then Amount largest first).
- Select the **whole** table first (or click inside a Table); sorting only one column scrambles your records.
- Custom lists let you sort Mon→Sun or Small/Medium/Large in a sensible order.

## Filtering (Ctrl+Shift+L)
- Show only the rows you want: by value, text ("contains"), number (top 10, above average), date or colour.
- **SUBTOTAL** / **AGGREGATE** count only the **visible** rows: \`=SUBTOTAL(109, D2:D500)\` sums what's filtered.
- **FILTER function** (Microsoft 365): \`=FILTER(Sales, Sales[Region]="Port Louis")\` gives a live filtered copy in another place.
- **SORT / UNIQUE** functions: \`=UNIQUE(Sales[Customer])\`, \`=SORT(...)\`.`), n(`
## Data validation (Data > Data Validation)
Stops bad data **before** it's typed:
- **List**: a drop-down (\`Paid, Unpaid, Late\`) or a range of options.
- **Whole number / decimal** between limits (marks 0 to 100).
- **Date** within a range.
- **Custom** rule with a formula, e.g. no duplicates: \`=COUNTIF($A:$A, A2)=1\`.
- Add an **input message** (a hint) and an **error alert** (blocks or warns).

**Circle Invalid Data** finds entries that were already there before the rule.`), n(`
## Conditional formatting (Home tab)
Formatting that changes with the value:
- **Highlight rules**: greater than, between, text contains, duplicates.
- **Top/Bottom**: top 10, above average.
- **Data bars, colour scales, icon sets** for a quick visual.
- **Formula rules** for anything else, e.g. highlight a whole row when overdue:
  select the table, New Rule > use a formula > \`=$E2<TODAY()\`.

Manage Rules shows them all, in order. Don't overdo it: too many colours hides what matters.`)] },

    { n: "9", t: "Charts", parts: ["9.1 Choosing the right chart", "9.2 Building and formatting charts", "9.3 Sparklines and combo charts"], q: [], notes: [n(`
## Pick the chart for the question
| Question | Chart |
|---|---|
| Compare categories | Column or bar (bar if names are long) |
| Change over time | Line |
| Parts of a whole (few parts) | Pie or doughnut (max 5–6 slices) |
| Relationship between two numbers | Scatter |
| Spread of values | Histogram / box & whisker |
| Running total build-up | Waterfall |

**Recommended Charts** (Insert tab) suggests options. If the chart doesn't answer a question at a glance, it's the wrong chart.`), n(`
## Building one
1. Select the data **with headers** (or click in a Table).
2. Insert > chart (or **Alt+F1** for a quick one on the same sheet, **F11** for a chart sheet).
3. Use the **+** button for chart elements: title, axis titles, data labels, legend.

## Making it clear
- A title that says the point: "Sales doubled after June", not just "Sales".
- Remove clutter: gridlines you don't need, 3D effects, extra legends.
- Start bar/column axes at **zero**, or the chart misleads.
- **Select Data** to change ranges or switch rows and columns.
- Save a style you like as a **template** (right-click > Save as Template).`), n(`
## Sparklines (Insert > Sparklines)
Tiny charts **inside a cell**, one per row: perfect for showing each student's trend across tests, or each product's monthly sales, next to the numbers.

## Combo charts
Two chart types on one chart, often with a **secondary axis**: e.g. revenue as columns (Rs) and profit margin as a line (%). Insert > Combo, then tick Secondary Axis for the second series.

## Dynamic charts
Build the chart on a **Table** (or on a PivotTable, chapter 10) and it updates when new rows are added.`)] },

    { n: "10", t: "PivotTables", parts: ["10.1 Creating a PivotTable", "10.2 Grouping, calculations and filters", "10.3 PivotCharts, slicers and dashboards"], q: [], notes: [n(`
## What a PivotTable does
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

New data added? Right-click > **Refresh** (or Data > Refresh All).`), n(`
## Changing the calculation
In Values, click the field > **Value Field Settings**: Sum, Count, Average, Max…
**Show Values As**: % of grand total, % of row, running total, rank.

## Grouping
- Dates group into **months, quarters, years** (right-click > Group).
- Numbers group into **bands** (marks in 10s, ages 18–24…).

## Filtering and sorting
- Filter on the row labels, or show the **Top 10**.
- Sort largest first to see what matters.
- **Calculated Field** adds your own formula (e.g. Profit = Revenue − Cost) inside the pivot.

> Double-click any number in a PivotTable to see the exact rows behind it.`), n(`
## PivotCharts
PivotTable Analyze > **PivotChart**: a chart that changes with the pivot.

## Slicers and timelines
- **Slicers** are big filter buttons (Insert > Slicer), great for people who don't know Excel.
- **Timelines** filter by date with a slider.
- One slicer can control **several pivots** (Report Connections), and that's the start of a dashboard.

## A simple dashboard
One sheet with: 3–4 key numbers at the top, 2–3 PivotCharts, slicers on the side. Hide gridlines (View tab), line things up, and keep the raw data on a separate sheet.`)] },

    { n: "11", t: "Cleaning and importing data", parts: ["11.1 Common data problems", "11.2 Built-in cleaning tools", "11.3 Power Query basics"], q: [], notes: [n(`
## Spot the problems first
- Extra spaces, odd capitals (\`rose hill\`, \`Rose Hill \`)
- Numbers or dates stored as **text**
- **Duplicates**
- Several things in one cell (\`Doe, John - Form 4\`)
- Blank rows, merged cells, totals mixed in with data
- Different spellings of the same thing (\`Port-Louis\`, \`Port Louis\`, \`PL\`)

> Never clean the original. Keep a raw copy and clean a copy of it.`), n(`
## Quick tools
| Tool | Where | Fixes |
|---|---|---|
| Remove Duplicates | Data tab | Duplicate rows |
| Text to Columns | Data tab | Splits one column into several |
| Flash Fill | Ctrl+E | Pattern-based splitting/joining |
| Find & Replace | Ctrl+H | Wrong spellings, stray characters |
| Go To Special > Blanks | F5 > Special | Selects every empty cell at once |
| TRIM / PROPER / VALUE | Formulas | Spaces, case, text-numbers |

After using formulas to clean, **Copy > Paste Special > Values** to keep the results and drop the formulas.`), n(`
## Power Query (Data > Get Data)
A tool that **records your cleaning steps** so you can repeat them on next month's file with one click (Refresh).

Typical flow:
1. Get Data from a file (CSV, Excel, a folder of files) or a web table.
2. In the Power Query Editor: remove columns, change data types, split columns, trim, replace values, remove duplicates, filter rows.
3. Every step is listed under **Applied Steps** (you can undo or change any of them).
4. **Close & Load** to a Table.

Use it when the same messy data arrives again and again. It's one of the most valuable skills for office jobs.`)] },

    { n: "12", t: "What-if analysis and finance", parts: ["12.1 Building a budget model", "12.2 Goal Seek, scenarios and data tables", "12.3 Financial functions"], q: [], notes: [n(`
## A good model layout
1. **Inputs** (assumptions) in one clearly coloured area: prices, quantities, rates.
2. **Calculations** that only refer to inputs, never to typed numbers.
3. **Outputs**: the answers (profit, balance, totals).

Change one input and everything updates. That's the whole point of a spreadsheet model.

## Simple budget
Columns: Month | Income | Expenses by category | Net = Income − Expenses | Running balance = previous balance + Net.
Add a chart of the running balance, and conditional formatting for months that go negative.`), n(`
## Goal Seek (Data > What-If Analysis)
Works **backwards**: "What price do I need for profit to be Rs 10,000?" Set cell = profit, to value = 10000, by changing = price.

## Scenario Manager
Saves sets of inputs (Best case / Expected / Worst case) and switches between them, or builds a summary report.

## Data Tables
Shows results for **many input values at once**, e.g. profit for prices from Rs 100 to Rs 200 in steps of 10 (one-variable), or for price × quantity combinations (two-variable).

> Break-even: set up revenue and total cost, then Goal Seek profit = 0 by changing quantity.`), n(`
## Money functions
| Function | Answers | Example |
|---|---|---|
| PMT | Monthly repayment on a loan | \`=PMT(8%/12, 36, -500000)\` |
| FV | What savings grow to | \`=FV(4%/12, 60, -2000)\` |
| PV | What future money is worth today | |
| NPER | How many payments to pay something off | |
| RATE | The interest rate being charged | |

Rules:
- Match the time units: **monthly** payments → rate **/12** and periods in **months**.
- Money you pay out is **negative**, money you receive is positive. That's why the loan above is −500000.`)] },

    { n: "13", t: "Protecting, printing and sharing workbooks", parts: ["13.1 Protecting sheets and workbooks", "13.2 Page layout and printing", "13.3 Sharing and collaboration"], q: [], notes: [n(`
## Protect a sheet (Review > Protect Sheet)
1. First **unlock** the cells people may type in (Format Cells > Protection > untick Locked).
2. Then protect the sheet, so only those cells can be changed and the formulas are safe.

## Protect the workbook
- **Protect Workbook** stops people adding, deleting or renaming sheets.
- **Encrypt with Password** (File > Info) stops the file opening at all. Lose the password and the file is gone.

> Sheet protection prevents mistakes; it isn't real security. Don't rely on it for confidential data.`), n(`
## Before printing
- **Page Layout view** or **Page Break Preview** shows where the pages split.
- **Set Print Area** to print only part of a sheet.
- **Fit to 1 page wide** (Page Setup > Scaling): no more one column on page 2.
- **Print Titles**: repeat the header row on every page.
- **Headers and footers**: page numbers, file name, date.
- Landscape for wide tables; **gridlines** on or off.

Always check **Print Preview** (Ctrl+P) first, or export to **PDF** to send.`), n(`
## Working with others
- **Share** from OneDrive: choose who can edit or only view.
- **Co-authoring**: several people edit at once; you see their cursors.
- **Comments** (@mention someone to notify them) vs **Notes** (simple sticky notes).
- **Version History** to roll back.
- **Sheet View** (View tab) lets you sort or filter for yourself without changing it for everyone else.

## Hand-over checklist
Clear sheet names, inputs coloured, no #errors, one "Read me" sheet explaining the file, unneeded sheets deleted.`)] },

    { n: "14", t: "Word basics", parts: ["14.1 Typing, editing and formatting text", "14.2 Paragraphs, lists and styles"], q: [], notes: [n(`
## Text formatting (Home tab)
Font, size, **bold** (Ctrl+B), *italic* (Ctrl+I), underline (Ctrl+U), colour, highlight.
**Clear All Formatting** (Ctrl+Space) resets text that looks wrong.

## Editing faster
| Keys | Does |
|---|---|
| Ctrl+Arrow | Jump a word |
| Ctrl+Shift+Arrow | Select a word at a time |
| Double / triple click | Select word / paragraph |
| Shift+F3 | Change case |
| Ctrl+Shift+V | Paste text only, matching formatting |

**Show/Hide ¶** (Ctrl+Shift+8) shows hidden marks: spaces, tabs, paragraph breaks. Use it whenever the layout misbehaves.`), n(`
## Paragraph formatting
- **Alignment**: left, centre, right, justified.
- **Line and paragraph spacing**: use "spacing after" instead of pressing Enter twice.
- **Indents** on the ruler instead of spaces or tabs.
- **Bullets and numbering**, with multilevel lists for outlines.

## Styles (the most important Word skill)
**Styles** (Normal, Heading 1, Heading 2, Title…) apply a whole set of formatting at once.
- Change the style once and **every** heading updates.
- Headings feed the **Navigation Pane** (View > Navigation Pane) and the automatic **table of contents** (chapter 16).
- Never make a heading by just making text big and bold: use Heading 1/2.`)] },

    { n: "15", t: "Word layout: tables, pictures and pages", parts: ["15.1 Page setup", "15.2 Tables", "15.3 Pictures, shapes and SmartArt"], q: [], notes: [n(`
## Page setup (Layout tab)
- **Margins, orientation, size** (A4 in Mauritius).
- **Columns** for newsletters.
- **Breaks**: a **page break** (Ctrl+Enter) instead of pressing Enter many times; **section breaks** when one part needs a different layout (a landscape page, different headers).
- **Headers, footers and page numbers** (Insert tab). "Different first page" removes the number from the cover.

## Design tab
Themes, colour sets, watermarks ("DRAFT"), page borders.`), n(`
## Tables
- Insert > Table, or **convert text to a table** (separated by tabs or commas).
- **Table Design**: styles, header row, banded rows.
- **Layout**: insert/delete rows and columns, merge/split cells, align text, AutoFit.
- **Repeat Header Rows** for tables that run over a page.
- Sort a table, and simple formulas (=SUM(ABOVE)). For real calculations, use Excel and paste it in.

## From Excel to Word
Paste options: keep formatting, **link** (updates when the Excel file changes), or picture (can't change).`), n(`
## Pictures
- Insert > Pictures. **Wrap Text**: In Line with Text (moves with the text, the safest), Square, Tight, Behind/In Front.
- Crop, resize from the corners (keeps the shape), **Alt Text** for accessibility.
- **Compress Pictures** shrinks a huge file.

## Shapes, icons, SmartArt
- **SmartArt** turns a list into a diagram: process, cycle, hierarchy (an org chart!).
- **Text boxes** and **shapes** for callouts.
- Use **Align** and **Group** (Shape Format tab) to keep things tidy.`)] },

    { n: "16", t: "Long documents and reports", parts: ["16.1 Headings and table of contents", "16.2 Captions, footnotes and references", "16.3 Reviewing and checking"], q: [], notes: [n(`
## Structure first
Use **Heading 1** for chapters, **Heading 2** for sections, **Heading 3** for sub-sections. Then:
- **Navigation Pane** to jump around and drag sections to reorder them.
- **Table of contents** (References > Table of Contents) builds itself from the headings. After editing, **Update Table**.
- **Multilevel numbering** linked to headings gives 1, 1.1, 1.2, 2…

## Cover and sections
Insert > Cover Page; a section break after the cover and the contents so page numbering can start at 1 on the first real page.`), n(`
## References tab
- **Captions**: "Figure 1", "Table 2" numbered automatically; **Table of Figures** lists them.
- **Cross-references**: "see Figure 3" that updates when numbers change.
- **Footnotes** (Alt+Ctrl+F) and endnotes.
- **Citations & Bibliography**: pick a style (APA, Harvard), add sources once, insert citations, then a bibliography is built for you.
- **Bookmarks and hyperlinks** for clickable documents.

> At university these save hours: no more renumbering figures by hand.`), n(`
## Checking
- **Editor** (Review tab): spelling, grammar, clarity.
- **Word Count**, **Read Aloud** (hear mistakes you can't see).
- **Check Accessibility**: headings, alt text, contrast.
- **Inspect Document** (File > Info) removes hidden comments and personal info before sending.

## Working with others
- **Track Changes** (Ctrl+Shift+E) records every edit; **Accept / Reject** them one by one.
- **Comments** for questions; **Compare** two versions of a document.
- **Restrict Editing** to allow only comments or forms.`)] },

    { n: "17", t: "Mail merge and templates", parts: ["17.1 Mail merge", "17.2 Templates and forms"], q: [], notes: [n(`
## Mail merge (Mailings tab)
One letter, many people: certificates, invitations, results letters, labels.
1. Keep the list in **Excel**: one row per person, clear headers (FirstName, Class, Mark).
2. In Word: Start Mail Merge > Letters (or Labels, Envelopes, Email).
3. **Select Recipients** > Use an Existing List > your Excel file.
4. **Insert Merge Field** where names and marks go.
5. **Preview Results**, then **Finish & Merge**.

Extras: **Rules > If…Then…Else** ("Congratulations" only for passes), and filter the recipient list.
Format numbers in Excel first (or use field codes), or 75.5 can show as 75.4999.`), n(`
## Templates
Save a document you reuse (letterhead, invoice, report layout) as a **Word Template** (\`.dotx\`). New documents from it start with the layout, styles and placeholders, and the template itself stays untouched.

## Simple forms
Turn on the **Developer** tab (File > Options > Customize Ribbon), then add **content controls**: text boxes, drop-downs, date pickers and check boxes. Then **Restrict Editing** > Filling in forms, so people can only fill the boxes.

## Building Blocks / Quick Parts
Save text you type often (a signature, a disclaimer) and insert it with a couple of keys.`)] },
  ],
}];
