-- microsoft-office-course (2026-12-10). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 1 of 3: run the parts in order.

insert into courses (id, slug, code, title, tier, exam_label, description, color, icon, sort) values ('b83f63da-c3a7-5903-a778-72936efd900f', 'o-microsoft-office', 'MS-OFFICE', 'Microsoft Office: Excel & Word', 'O', 'Skills course · Excel first, then Word', 'From your first spreadsheet to PivotTables, lookups and dashboards, then professional Word documents. Built around Microsoft Office Specialist skills.', '#16a34a', 'table', 10) on conflict (id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('bf2dec0a-598c-504b-a2e6-06723b57cfe9', 'b83f63da-c3a7-5903-a778-72936efd900f', '1', 'Getting started with Office', 0) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('6eeb5485-c44c-5520-a69b-8f090c48c56c', 'bf2dec0a-598c-504b-a2e6-06723b57cfe9', '1.1', 'Files, saving and OneDrive', 0, '## Files and versions
- **Excel** files: `.xlsx` (normal), `.xlsm` (with macros), `.csv` (plain data, no formatting, one sheet only).
- **Word** files: `.docx`; export to **PDF** when sending something that must not change (File > Save As > PDF).
- **Save** (Ctrl+S) often. **Save As** (F12) to make a copy with a new name.
- Good file names: `2026-12-Budget-v2.xlsx` beats `Book1 final FINAL.xlsx`.

## OneDrive and AutoSave
Saving to **OneDrive** turns on **AutoSave** and **version history** (File > Info > Version History), so you can go back to an older copy. It also lets you **share** a link and work on the same file with someone else at the same time.

> Habit: create one folder per course or project, and keep everything for it there.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('85041ce9-b25e-59e6-ac6d-db1a226f5e8f', 'bf2dec0a-598c-504b-a2e6-06723b57cfe9', '1.2', 'The ribbon and shortcuts', 1, '## The ribbon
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

> Tip: the **Quick Access Toolbar** (top left) can hold the buttons you use most.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('36e12cac-a57a-5027-ab9a-4690dc900a46', 'b83f63da-c3a7-5903-a778-72936efd900f', '2', 'Excel basics', 1) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('ff2b2ca9-9a67-5418-ab87-b8a011f41495', '36e12cac-a57a-5027-ab9a-4690dc900a46', '2.1', 'Workbooks, sheets and cells', 0, '## The building blocks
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
| Shift+Arrow | Extends the selection |') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('c0ec80c7-33d1-5d39-a0ed-bdfc4f5f3987', '36e12cac-a57a-5027-ab9a-4690dc900a46', '2.2', 'Entering and editing data', 1, '## Types of data
- **Numbers** line up on the right; **text** on the left. A number that lines up left is probably stored as text and won''t add up.
- **Dates** are really numbers (days since 1900), so you can subtract them.

## Editing
- Type over a cell to replace it; **F2** to edit inside it; **Delete** to clear it.
- **Fill handle** (small square at the bottom right of a selection): drag to copy, or to continue a pattern (Mon, Tue…; 1, 2, 3…).
- **Flash Fill** (Ctrl+E): type one example of the pattern you want (like first names from full names) and Excel fills the rest.
- Insert / delete rows and columns: right-click the row number or column letter.

> Rule: one type of thing per column, one record per row, no blank rows in the middle. Every later chapter depends on this.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('f9a59147-387b-5414-a970-a72321c7390e', '36e12cac-a57a-5027-ab9a-4690dc900a46', '2.3', 'Formatting cells', 2, '## Number formats (Home > Number)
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
- Column too narrow (#####)? Double-click the column border to **AutoFit**.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('519bb858-99c3-5d53-a60e-490bfedbdc46', 'b83f63da-c3a7-5903-a778-72936efd900f', '3', 'Formulas and cell references', 2) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('591d4134-b69e-5b0c-a954-a21c7810f6bd', '519bb858-99c3-5d53-a60e-490bfedbdc46', '3.1', 'Writing formulas', 0, '## Writing a formula
Every formula starts with **=**. Use cell references, not typed numbers, so results update when the data changes: `=B2*C2`, not `=5*20`.

## Operators and order
| Operator | Meaning |
|---|---|
| + − * / | Add, subtract, multiply, divide |
| ^ | Power (`=2^3` = 8) |
| & | Join text (`=A2&" "&B2`) |

Excel follows **BODMAS**: brackets, powers, × and ÷, then + and −. `=10+5*2` = 20, `=(10+5)*2` = 30.

## Other sheets
`=Sales!B4` reads B4 on the sheet named Sales.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('e398fac3-b32b-55ff-a17d-023e4091cba9', '519bb858-99c3-5d53-a60e-490bfedbdc46', '3.2', 'Relative, absolute and mixed references', 1, '## Relative references (A1)
When you copy a formula down, references **move with it**: `=B2*C2` in row 2 becomes `=B3*C3` in row 3. This is usually what you want.

## Absolute references ($A$1)
A **$** locks the column and/or row so it **doesn''t move** when copied. Use it for a single fixed cell such as a tax rate:
`=B2*$F$1` copied down still points at F1.
Press **F4** while the cursor is on a reference to cycle: A1 → $A$1 → A$1 → $A1.

## Mixed references
- **$A1**: column locked, row moves.
- **A$1**: row locked, column moves.
Used for grids like a multiplication table: `=$A2*B$1`.

## Named ranges
Name a cell (type in the Name Box, e.g. `TaxRate`), then write `=B2*TaxRate`. Clearer than $F$1.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('04e09da2-d72d-5bd7-afc8-467dd9cdcaec', '519bb858-99c3-5d53-a60e-490bfedbdc46', '3.3', 'Errors and checking formulas', 2, '## Common errors
| Error | Usually means |
|---|---|
| #DIV/0! | Dividing by zero or an empty cell |
| #NAME? | Function name spelt wrong, or text without quotes |
| #VALUE! | Wrong type, e.g. adding text |
| #REF! | A referenced cell was deleted |
| #N/A | A lookup didn''t find a match |
| ##### | Column too narrow (not really an error) |

## Checking your work
- **Ctrl+`** (grave accent) shows all formulas instead of results.
- **Trace Precedents / Dependents** (Formulas tab) draws arrows showing what feeds what.
- **Evaluate Formula** steps through a calculation one part at a time.
- Sanity check: does the answer roughly make sense? Estimate it in your head first.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('8fededaa-08d4-5de0-ab9c-ce7baf42cf4f', 'b83f63da-c3a7-5903-a778-72936efd900f', '4', 'Essential functions', 3) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('0eb18ca8-82b9-575e-aabe-9a7e64c48715', '8fededaa-08d4-5de0-ab9c-ce7baf42cf4f', '4.1', 'SUM, AVERAGE, MIN, MAX', 0, '## What a function is
A **function** is a built-in formula: `=NAME(arguments)`. Arguments go in brackets, separated by commas.

| Function | Gives | Example |
|---|---|---|
| SUM | Total | `=SUM(B2:B20)` |
| AVERAGE | Mean | `=AVERAGE(B2:B20)` |
| MIN / MAX | Smallest / largest | `=MAX(B2:B20)` |
| MEDIAN | Middle value | `=MEDIAN(B2:B20)` |

- **AutoSum** (Alt+=) writes a SUM for the cells above or to the left.
- The **status bar** (bottom right) shows sum, average and count of any selection without writing a formula.
- Empty cells are ignored by AVERAGE; zeros are not. That changes the answer.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('cc80c193-008a-5317-a6b6-9b732be574dc', '8fededaa-08d4-5de0-ab9c-ce7baf42cf4f', '4.2', 'COUNT, COUNTA, COUNTBLANK', 1, '## Counting
| Function | Counts |
|---|---|
| COUNT | Cells with **numbers** |
| COUNTA | Cells that are **not empty** (numbers or text) |
| COUNTBLANK | Empty cells |

Example: in a class list, `=COUNTA(A2:A40)` counts students; `=COUNT(C2:C40)` counts how many have a mark entered; `=COUNTBLANK(C2:C40)` shows who''s missing one.

> Counting with a condition (like "how many passed") is COUNTIF, in chapter 5.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('d314d353-5027-5aef-ae17-17e49bf9f0da', '8fededaa-08d4-5de0-ab9c-ce7baf42cf4f', '4.3', 'ROUND and simple maths functions', 2, '## Rounding properly
Formatting only **hides** decimals; ROUND actually **changes** the value.
| Function | Example | Result |
|---|---|---|
| ROUND | `=ROUND(3.456, 2)` | 3.46 |
| ROUNDUP / ROUNDDOWN | `=ROUNDUP(3.41, 0)` | 4 |
| INT | `=INT(7.9)` | 7 |

## Other useful maths
- **ABS**: size of a number without its sign (`=ABS(-5)` = 5).
- **MOD**: remainder (`=MOD(17, 5)` = 2). Handy for "every 3rd row".
- **SUMPRODUCT**: multiplies two ranges and adds the results, e.g. quantity × price for a whole order in one formula: `=SUMPRODUCT(B2:B10, C2:C10)`.
- **RAND / RANDBETWEEN**: random numbers for practice data.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('7b81a98d-c8f0-501d-a246-6b08e0c62e71', 'b83f63da-c3a7-5903-a778-72936efd900f', '5', 'Logical and conditional functions', 4) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('159d34f6-ba3a-5137-aa3f-0f74fa82f956', '7b81a98d-c8f0-501d-a246-6b08e0c62e71', '5.1', 'IF and comparisons', 0, '## Comparisons
`=`, `<>` (not equal), `>`, `<`, `>=`, `<=` give TRUE or FALSE.

## IF
`=IF(test, value_if_true, value_if_false)`

`=IF(C2>=50, "Pass", "Fail")`
`=IF(B2>1000, B2*5%, 0)` (5% bonus over 1,000)

- Text results need **quotes**; numbers and cell references don''t.
- Keep the pass mark in a cell (`$F$1`) instead of typing 50 inside every formula.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('47062117-a250-553d-a2f9-70972f3e0860', '7b81a98d-c8f0-501d-a246-6b08e0c62e71', '5.2', 'Nested IF, IFS, AND, OR', 1, '## More than two outcomes
**Nested IF**: `=IF(C2>=80,"A",IF(C2>=65,"B",IF(C2>=50,"C","U")))`. Check the highest first.
**IFS** (cleaner): `=IFS(C2>=80,"A", C2>=65,"B", C2>=50,"C", TRUE,"U")`

## Combining conditions
- **AND**: all must be true. `=IF(AND(C2>=50, D2>=50), "Pass both", "Retake")`
- **OR**: at least one true. `=IF(OR(E2="Absent", C2=""), "Check", "OK")`
- **NOT** flips TRUE/FALSE.

> For many grade bands, a lookup table with XLOOKUP (chapter 7) is easier to maintain than a long IFS.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('6883f4c8-60c7-57f3-a760-b0e5dc815471', '7b81a98d-c8f0-501d-a246-6b08e0c62e71', '5.3', 'COUNTIF(S), SUMIF(S), AVERAGEIF(S)', 2, '## Conditional counting and adding
| Function | Example | Meaning |
|---|---|---|
| COUNTIF | `=COUNTIF(C2:C40, ">=50")` | How many passed |
| SUMIF | `=SUMIF(A2:A100, "Rose Hill", D2:D100)` | Total sales in Rose Hill |
| AVERAGEIF | `=AVERAGEIF(B2:B40, "Form 4", C2:C40)` | Form 4''s average mark |
| COUNTIFS / SUMIFS / AVERAGEIFS | `=SUMIFS(D:D, A:A, "Rose Hill", B:B, "Mouse")` | Several conditions together |

- Conditions are text in quotes: `">=50"`. To use a cell: `">="&F1`.
- Wildcards: `"*mouse*"` = contains "mouse".
- In the **-IFS** versions the sum range comes **first**; in SUMIF it comes last. A common mix-up.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('d9b982dc-e433-5b86-a9df-92a07b6f0ce2', '7b81a98d-c8f0-501d-a246-6b08e0c62e71', '5.4', 'IFERROR', 3, '## Catching errors
`=IFERROR(formula, what_to_show_instead)`

`=IFERROR(B2/C2, 0)` shows 0 instead of #DIV/0!
`=IFERROR(XLOOKUP(...), "Not found")`

- **IFNA** only catches #N/A (lookups), so real mistakes still show.
- Don''t hide every error: an error is often telling you the data is wrong. Use IFERROR only where an error is expected and harmless.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('00f2bef6-b4df-5ea5-a55c-81bf7227c284', 'b83f63da-c3a7-5903-a778-72936efd900f', '6', 'Text and date functions', 5) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('12a6f2c4-dfb2-50bc-a325-c269cf56e3df', '00f2bef6-b4df-5ea5-a55c-81bf7227c284', '6.1', 'Cleaning and splitting text', 0, '## Cleaning text
| Function | Does | Example |
|---|---|---|
| TRIM | Removes extra spaces | `=TRIM(A2)` |
| UPPER / LOWER / PROPER | Changes case | `=PROPER("jOHN doe")` → John Doe |
| LEN | Number of characters | `=LEN(A2)` |
| SUBSTITUTE | Replaces text | `=SUBSTITUTE(A2,"-","")` |

## Splitting text
- **LEFT / RIGHT / MID**: `=LEFT(A2,3)`, `=MID(A2,4,2)`.
- **FIND / SEARCH**: position of a character, e.g. where the space is in a full name.
- **TEXTBEFORE / TEXTAFTER** (Microsoft 365): `=TEXTBEFORE(A2," ")` = first name.
- **TEXTSPLIT** splits into several cells; **Data > Text to Columns** does it without formulas.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('d8f3c793-ff69-56a8-a55b-788f594b2608', '00f2bef6-b4df-5ea5-a55c-81bf7227c284', '6.2', 'Joining text', 1, '## Joining
- **&**: `=A2&" "&B2`
- **CONCAT**: `=CONCAT(A2," ",B2)`
- **TEXTJOIN**: joins a whole range with a separator and can skip blanks: `=TEXTJOIN(", ", TRUE, A2:A10)`.

## Numbers inside text
`="Total: "&B10` loses the formatting. Use **TEXT**:
`="Total: Rs "&TEXT(B10,"#,##0.00")`
`=TEXT(A2,"dddd")` → the weekday name of a date.

## Text to numbers
Numbers stored as text (green triangle in the corner)? Use **VALUE**, or the warning menu''s "Convert to Number".') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('2b3528a8-4e98-5df0-a79b-7c850884a0be', '00f2bef6-b4df-5ea5-a55c-81bf7227c284', '6.3', 'Dates and times', 2, '## How Excel stores dates
A date is a **serial number** (1 = 1 Jan 1900), and a time is a **fraction of a day** (0.5 = midday). That''s why you can subtract dates to get days.

| Function | Gives |
|---|---|
| TODAY() / NOW() | Today''s date / date and time (updates every time the file recalculates) |
| DAY / MONTH / YEAR | Parts of a date |
| DATE(y,m,d) | Builds a date |
| EDATE(date, months) | Same day, n months later (due dates) |
| EOMONTH(date, 0) | Last day of that month |
| NETWORKDAYS(start, end) | Working days between two dates |
| WEEKDAY | Day number (1 = Sunday by default) |

Age in years: `=DATEDIF(B2, TODAY(), "Y")`.
Shortcuts: **Ctrl+;** puts in today''s date as a fixed value; **Ctrl+Shift+;** the time.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('63706bb7-d32f-5d5c-ab13-b662e60e589a', 'b83f63da-c3a7-5903-a778-72936efd900f', '7', 'Lookup functions', 6) on conflict (id) do nothing;
