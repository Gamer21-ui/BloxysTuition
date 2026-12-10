-- microsoft-office-course (2026-12-10). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 3 of 3: run the parts in order.

insert into parts (id, chapter_id, number, title, sort, body) values ('a29d4506-d61d-53bb-abc5-a99039ce5bdd', 'd5933e38-14ec-556b-a16d-84fc3357ade0', '13.2', 'Page layout and printing', 1, '## Before printing
- **Page Layout view** or **Page Break Preview** shows where the pages split.
- **Set Print Area** to print only part of a sheet.
- **Fit to 1 page wide** (Page Setup > Scaling): no more one column on page 2.
- **Print Titles**: repeat the header row on every page.
- **Headers and footers**: page numbers, file name, date.
- Landscape for wide tables; **gridlines** on or off.

Always check **Print Preview** (Ctrl+P) first, or export to **PDF** to send.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('07129d37-263f-5052-a7d4-5b5e3cac4e1c', 'd5933e38-14ec-556b-a16d-84fc3357ade0', '13.3', 'Sharing and collaboration', 2, '## Working with others
- **Share** from OneDrive: choose who can edit or only view.
- **Co-authoring**: several people edit at once; you see their cursors.
- **Comments** (@mention someone to notify them) vs **Notes** (simple sticky notes).
- **Version History** to roll back.
- **Sheet View** (View tab) lets you sort or filter for yourself without changing it for everyone else.

## Hand-over checklist
Clear sheet names, inputs coloured, no #errors, one "Read me" sheet explaining the file, unneeded sheets deleted.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('cba58197-0c93-5c3c-a3ce-5bb0f69c0205', 'b83f63da-c3a7-5903-a778-72936efd900f', '14', 'Word basics', 13) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('93510994-8a66-539b-a28d-acf7f71c3450', 'cba58197-0c93-5c3c-a3ce-5bb0f69c0205', '14.1', 'Typing, editing and formatting text', 0, '## Text formatting (Home tab)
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

**Show/Hide ¶** (Ctrl+Shift+8) shows hidden marks: spaces, tabs, paragraph breaks. Use it whenever the layout misbehaves.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('ae7048af-6ec8-5b52-a454-2af7bd3405c8', 'cba58197-0c93-5c3c-a3ce-5bb0f69c0205', '14.2', 'Paragraphs, lists and styles', 1, '## Paragraph formatting
- **Alignment**: left, centre, right, justified.
- **Line and paragraph spacing**: use "spacing after" instead of pressing Enter twice.
- **Indents** on the ruler instead of spaces or tabs.
- **Bullets and numbering**, with multilevel lists for outlines.

## Styles (the most important Word skill)
**Styles** (Normal, Heading 1, Heading 2, Title…) apply a whole set of formatting at once.
- Change the style once and **every** heading updates.
- Headings feed the **Navigation Pane** (View > Navigation Pane) and the automatic **table of contents** (chapter 16).
- Never make a heading by just making text big and bold: use Heading 1/2.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('79c3e2b8-ff1d-5fcf-aba3-533cc6239ef2', 'b83f63da-c3a7-5903-a778-72936efd900f', '15', 'Word layout: tables, pictures and pages', 14) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('77ba6519-2a83-5012-a8a2-0cd38f3045b7', '79c3e2b8-ff1d-5fcf-aba3-533cc6239ef2', '15.1', 'Page setup', 0, '## Page setup (Layout tab)
- **Margins, orientation, size** (A4 in Mauritius).
- **Columns** for newsletters.
- **Breaks**: a **page break** (Ctrl+Enter) instead of pressing Enter many times; **section breaks** when one part needs a different layout (a landscape page, different headers).
- **Headers, footers and page numbers** (Insert tab). "Different first page" removes the number from the cover.

## Design tab
Themes, colour sets, watermarks ("DRAFT"), page borders.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('76af2235-3e56-5515-abd3-1f1e54349feb', '79c3e2b8-ff1d-5fcf-aba3-533cc6239ef2', '15.2', 'Tables', 1, '## Tables
- Insert > Table, or **convert text to a table** (separated by tabs or commas).
- **Table Design**: styles, header row, banded rows.
- **Layout**: insert/delete rows and columns, merge/split cells, align text, AutoFit.
- **Repeat Header Rows** for tables that run over a page.
- Sort a table, and simple formulas (=SUM(ABOVE)). For real calculations, use Excel and paste it in.

## From Excel to Word
Paste options: keep formatting, **link** (updates when the Excel file changes), or picture (can''t change).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('d4421cc6-6adf-512f-ac72-7131d7cc75a0', '79c3e2b8-ff1d-5fcf-aba3-533cc6239ef2', '15.3', 'Pictures, shapes and SmartArt', 2, '## Pictures
- Insert > Pictures. **Wrap Text**: In Line with Text (moves with the text, the safest), Square, Tight, Behind/In Front.
- Crop, resize from the corners (keeps the shape), **Alt Text** for accessibility.
- **Compress Pictures** shrinks a huge file.

## Shapes, icons, SmartArt
- **SmartArt** turns a list into a diagram: process, cycle, hierarchy (an org chart!).
- **Text boxes** and **shapes** for callouts.
- Use **Align** and **Group** (Shape Format tab) to keep things tidy.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('487113ec-ae02-561d-a1ae-eddcde1181a6', 'b83f63da-c3a7-5903-a778-72936efd900f', '16', 'Long documents and reports', 15) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('52c1fcff-e04e-5ee6-ae29-e30310813358', '487113ec-ae02-561d-a1ae-eddcde1181a6', '16.1', 'Headings and table of contents', 0, '## Structure first
Use **Heading 1** for chapters, **Heading 2** for sections, **Heading 3** for sub-sections. Then:
- **Navigation Pane** to jump around and drag sections to reorder them.
- **Table of contents** (References > Table of Contents) builds itself from the headings. After editing, **Update Table**.
- **Multilevel numbering** linked to headings gives 1, 1.1, 1.2, 2…

## Cover and sections
Insert > Cover Page; a section break after the cover and the contents so page numbering can start at 1 on the first real page.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('b8be8995-3b29-5c3d-a600-8bd7f99e2c1f', '487113ec-ae02-561d-a1ae-eddcde1181a6', '16.2', 'Captions, footnotes and references', 1, '## References tab
- **Captions**: "Figure 1", "Table 2" numbered automatically; **Table of Figures** lists them.
- **Cross-references**: "see Figure 3" that updates when numbers change.
- **Footnotes** (Alt+Ctrl+F) and endnotes.
- **Citations & Bibliography**: pick a style (APA, Harvard), add sources once, insert citations, then a bibliography is built for you.
- **Bookmarks and hyperlinks** for clickable documents.

> At university these save hours: no more renumbering figures by hand.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('cc9e1199-ce41-56b0-ae6a-519ab4121923', '487113ec-ae02-561d-a1ae-eddcde1181a6', '16.3', 'Reviewing and checking', 2, '## Checking
- **Editor** (Review tab): spelling, grammar, clarity.
- **Word Count**, **Read Aloud** (hear mistakes you can''t see).
- **Check Accessibility**: headings, alt text, contrast.
- **Inspect Document** (File > Info) removes hidden comments and personal info before sending.

## Working with others
- **Track Changes** (Ctrl+Shift+E) records every edit; **Accept / Reject** them one by one.
- **Comments** for questions; **Compare** two versions of a document.
- **Restrict Editing** to allow only comments or forms.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into chapters (id, course_id, number, title, sort) values ('e9661bcd-a58c-5b57-a775-7cba7044c66f', 'b83f63da-c3a7-5903-a778-72936efd900f', '17', 'Mail merge and templates', 16) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('8f9dd918-ca4b-55bd-aa5b-b68d53322243', 'e9661bcd-a58c-5b57-a775-7cba7044c66f', '17.1', 'Mail merge', 0, '## Mail merge (Mailings tab)
One letter, many people: certificates, invitations, results letters, labels.
1. Keep the list in **Excel**: one row per person, clear headers (FirstName, Class, Mark).
2. In Word: Start Mail Merge > Letters (or Labels, Envelopes, Email).
3. **Select Recipients** > Use an Existing List > your Excel file.
4. **Insert Merge Field** where names and marks go.
5. **Preview Results**, then **Finish & Merge**.

Extras: **Rules > If…Then…Else** ("Congratulations" only for passes), and filter the recipient list.
Format numbers in Excel first (or use field codes), or 75.5 can show as 75.4999.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('a0733e90-095e-5737-ac1d-9e8f6f9e382a', 'e9661bcd-a58c-5b57-a775-7cba7044c66f', '17.2', 'Templates and forms', 1, '## Templates
Save a document you reuse (letterhead, invoice, report layout) as a **Word Template** (`.dotx`). New documents from it start with the layout, styles and placeholders, and the template itself stays untouched.

## Simple forms
Turn on the **Developer** tab (File > Options > Customize Ribbon), then add **content controls**: text boxes, drop-downs, date pickers and check boxes. Then **Restrict Editing** > Filling in forms, so people can only fill the boxes.

## Building Blocks / Quick Parts
Save text you type often (a signature, a disclaimer) and insert it with a couple of keys.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);
