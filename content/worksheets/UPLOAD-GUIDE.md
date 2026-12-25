# How to put the worksheets on the site (no code changes)

Every chapter has 3 PDFs: **Quick notes**, **Questions** (with answer lines and a score box) and **Answer scheme** (mark points + model answer).
The marks total is printed on each Questions sheet ("Score: __ / 25"), use it for "Marked out of".

## Quick notes: as a chapter resource (students see it straight away)
1. Tutor menu > **Content** > pick the level, then the chapter.
2. In the upload box: Section **Library (ready-made)**, Type **pdf**, Title e.g. `Ch 4 quick notes`.
3. Choose `Ch04 - Quick notes.pdf` > **Add file**.

## Questions + Answer scheme: as homework (answers stay hidden until you release them)
1. Tutor menu > **Homework** > **Set new work**.
2. Subject and Chapter, Title e.g. `Ch 4 practice questions`, Type **worksheet**, a due date,
   **Marked out of** = the total on the sheet, then **Question file** = `Ch04 - Questions.pdf` > **Set it**.
3. On that homework's row, put `Ch04 - Answer scheme.pdf` in **Mark scheme** > **Save files**.
4. After the deadline (or once you've marked), press **Release answers to students**.

Never upload an Answer scheme as a Content resource: resources are visible to students immediately.

## Changing a sheet
Edit the question in `scripts/bank/<course>.mjs`, then:
```
node scripts/bank/build-worksheets.mjs
bash scripts/bank/build-pdfs.sh ~/worksheets-pdf
```
(needs pandoc and LibreOffice installed on your PC). Re-upload the new PDF.
