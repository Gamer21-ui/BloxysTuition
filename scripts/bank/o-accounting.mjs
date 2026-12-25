// O Level Accounting 7707 question bank. All questions are original, written in Cambridge style for Paper 2, not taken from past papers.
export default {
  course: "o-accounting",
  style: "accounting",
  chapters: {
    "1": {
      gaps: "The notes give the basic equation but not the expanded version with profit, drawings and capital introduced, and they do not define revenue and expenses in exam wording.",
      quick: `**Must-know definitions**
- **Book-keeping**: recording financial transactions in the books of account, in date order.
- **Accounting**: using those records to prepare financial statements, then analysing and interpreting them so users can make decisions.
- **Asset**: a resource owned or controlled by the business. **Liability**: an amount the business owes to others. **Capital (owner's equity)**: the owner's investment, equal to assets less liabilities.
- **Revenue**: income from the main activity of the business (sales). **Expense**: a cost of running the business that is used up in the period.
- **Expanded equation**: Closing capital = Opening capital + Capital introduced + Profit - Drawings.

**Common mistakes**
- Calling drawings an expense. Drawings reduce capital, not profit.
- Showing a bank overdraft as an asset. It is a liability.
- Thinking a sale only changes assets. A sale at a profit raises assets AND capital by the amount of the profit.
- Forgetting that some transactions only swap one asset for another (customer pays: bank up, trade receivables down, totals unchanged).

**Exam technique**
- In effect-of-transaction tables, fill every column (+, - or 0) and check Assets = Capital + Liabilities after each line.
- To find profit from two capital figures: change in capital, add back drawings, take off capital introduced.
- "State" = a short phrase. "Explain" = what it is plus why it matters to the owner or another user.`,
      questions: [
        {
          id: "o-accounting-1-1",
          part: "1.1",
          paper: "P2",
          cmd: "State",
          marks: 2,
          stem: "Priya Ramdin started Ramdin Florist in Rose-Hill on 1 March 2026. On that date the business had: premises $60 000, equipment $8 500, inventory $3 200, trade receivables $1 300, bank $2 400, trade payables $2 100 and a loan repayable in 2031 of $20 000.",
          q: "State two reasons why Priya should keep accounting records for Ramdin Florist.",
          scheme: [
            "1 mark each for any two valid reasons, max 2:",
            "To calculate the profit or loss for a period",
            "To know the assets of the business and the amounts owed to and by it",
            "To provide information to lenders such as the bank (e.g. for a loan)",
            "To help plan, control and make decisions",
            "To calculate tax payable",
            "To provide evidence/a record of transactions, helping detect errors or fraud",
          ],
          model: `Two separate reasons, one line each (a 'state' question, so no explanation needed):
1. To calculate the profit or loss made by Ramdin Florist for the year.
2. To know how much the business owes to its suppliers and to the lender, and how much customers owe to it.`,
        },
        {
          id: "o-accounting-1-2",
          part: "1.1",
          paper: "P2",
          cmd: "Explain",
          marks: 2,
          stem: null,
          q: "Explain the difference between book-keeping and accounting.",
          scheme: [
            "1 mark: book-keeping is the recording of financial transactions (in the books of prime entry and ledger)",
            "1 mark: accounting uses these records to prepare financial statements and to analyse/interpret them for decision making",
          ],
          model: `State each term, then show the link between them:
- **Book-keeping** is the day-to-day recording of financial transactions in the books of the business.
- **Accounting** takes those records further: it summarises them into financial statements (income statement, statement of financial position) and then analyses and interprets them so the owner and other users can make decisions.
So book-keeping provides the raw records, and accounting turns them into useful information.`,
        },
        {
          id: "o-accounting-1-3",
          part: "1.2",
          paper: "P2",
          cmd: "Calculate",
          marks: 3,
          stem: "Priya Ramdin started Ramdin Florist in Rose-Hill on 1 March 2026. On that date the business had: premises $60 000, equipment $8 500, inventory $3 200, trade receivables $1 300, bank $2 400, trade payables $2 100 and a loan repayable in 2031 of $20 000.",
          q: "Calculate Priya's capital on 1 March 2026. Show your workings.",
          scheme: [
            "1 mark: total assets $75 400",
            "1 mark: total liabilities $22 100",
            "1 mark: capital $53 300 (own figure rule)",
          ],
          model: `**Formula:** Capital = Assets - Liabilities

**Assets:** premises 60 000 + equipment 8 500 + inventory 3 200 + trade receivables 1 300 + bank 2 400 = **$75 400**

**Liabilities:** trade payables 2 100 + loan 20 000 = **$22 100**

**Capital** = 75 400 - 22 100 = **$53 300**`,
        },
        {
          id: "o-accounting-1-4",
          part: "1.2",
          paper: "P2",
          cmd: "Complete",
          marks: 6,
          stem: "During March 2026 Ramdin Florist had the following transactions:\n(i) bought equipment on credit, $900\n(ii) sold flowers which cost $400 for $650 on credit\n(iii) Priya took $150 from the business bank account for personal use\n(iv) repaid $1 000 of the loan by bank transfer\n(v) a customer paid $300 owed, into the bank\n(vi) paid wages of $200 by bank transfer",
          q: "Complete a table showing the effect of each transaction on the assets, liabilities and capital of the business. Show + for an increase, - for a decrease and 0 for no effect, with the amount.",
          scheme: [
            "1 mark per transaction with all three columns correct, max 6:",
            "(i) A +900, L +900, C 0",
            "(ii) A +250 (inventory -400, trade receivables +650), L 0, C +250",
            "(iii) A -150, L 0, C -150",
            "(iv) A -1 000, L -1 000, C 0",
            "(v) A 0 (bank +300, trade receivables -300), L 0, C 0",
            "(vi) A -200, L 0, C -200",
          ],
          model: `Method: for each transaction ask 'which two things change?', then check A = C + L still balances.

| Transaction | Assets $ | Liabilities $ | Capital $ |
|---|---|---|---|
| (i) Equipment on credit | +900 | +900 | 0 |
| (ii) Credit sale at a profit | +250 | 0 | +250 |
| (iii) Drawings | -150 | 0 | -150 |
| (iv) Loan repaid | -1 000 | -1 000 | 0 |
| (v) Customer pays | 0 | 0 | 0 |
| (vi) Wages paid | -200 | 0 | -200 |

Workings for (ii): inventory falls by 400, trade receivables rise by 650, so assets rise by 250. The extra 250 is profit, which belongs to the owner, so capital rises by 250.
Working for (v): bank +300 and trade receivables -300, one asset replaces another, so no overall change.
Wages in (vi) are an expense: they reduce profit and therefore capital.`,
        },
        {
          id: "o-accounting-1-5",
          part: "1.2",
          paper: "P2",
          cmd: "Calculate",
          marks: 4,
          stem: "Priya's capital was $53 300 on 1 March 2026 and $61 450 on 28 February 2027. During the year she paid an extra $2 000 of her savings into the business and took drawings of $9 600.",
          q: "Calculate the profit of Ramdin Florist for the year ended 28 February 2027.",
          scheme: [
            "1 mark: correct formula or method (closing capital - opening capital + drawings - capital introduced)",
            "1 mark: increase in capital $8 150",
            "1 mark: adding drawings and deducting capital introduced correctly",
            "1 mark: profit $15 750",
          ],
          model: `**Formula:** Profit = Closing capital - Opening capital + Drawings - Capital introduced

| | $ |
|---|---|
| Closing capital 28 Feb 2027 | 61 450 |
| Less opening capital 1 Mar 2026 | (53 300) |
| Increase in capital | 8 150 |
| Add drawings (they reduced capital, so add them back) | 9 600 |
| Less capital introduced (it raised capital but is not profit) | (2 000) |
| **Profit for the year** | **15 750** |`,
        },
      ],
      games: [
        {
          name: "Balance Beam",
          idea: "A see-saw with Assets on one side and Capital + Liabilities on the other. Every transaction must keep the beam level.",
          how: "A transaction card drops in (for example 'Bought a van on credit $8 000'). Players drag value blocks on or off either side. If they change both sides correctly the beam stays level and they score; if they change only one side the beam tips and flashes the side they missed. Later rounds add credit sales at a profit, drawings and expenses so players see capital move.",
          teaches: "1.2",
        },
        {
          name: "The Information Counter",
          idea: "Players run the front desk of a small accounting office where users of accounts queue with questions.",
          how: "Characters arrive one at a time: the owner, a bank lender, a supplier, a tax officer, an employee. Each asks something ('Can this shop repay me?'). Players pick the record or figure that answers it (profit figure, list of trade payables, cash book, statement of financial position) and the reason. A wrong match makes the visitor walk out and costs a star.",
          teaches: "1.1",
        },
      ],
    },
    "2": {
      gaps: "The notes list the documents and books but do not show how to work out an invoice with trade and cash discount, how a customer's account is written up from several documents, or how petty cash is restored under the imprest system.",
      quick: `**Must-know definitions**
- **Double entry**: every transaction has two aspects, recorded as a debit in one account and an equal credit in another.
- **Book of prime entry**: where a transaction is first recorded before posting to the ledger.
- **Trade discount**: a reduction from the list price given to trade buyers. It is shown on the invoice but never recorded in the ledger.
- **Cash discount**: a reduction for paying within a stated time. Discount allowed is an expense; discount received is income.
- **Imprest system**: the petty cashier starts each period with a fixed float; the amount spent is reimbursed at the end so the float is restored.

**Common mistakes**
- Recording the list price instead of the net price after trade discount.
- Working out cash discount on the list price. It is worked on the net amount actually owed, after returns.
- Writing the account's own name in the details column. Always write the name of the OTHER account.
- Treating goods taken by the owner as a sale. The entry is Dr Drawings, Cr Purchases (at cost).
- Recording a debit note in the books. Only the credit note that follows it is recorded.

**Exam technique**
- Say it out loud: what came in (or the expense)? Debit it. Where did it come from? Credit it.
- Journal: date, debit line first, credit line below, then a narrative.
- Balance accounts fully: Balance c/d, totals on the same line, Balance b/d on the next date.`,
      questions: [
        {
          id: "o-accounting-2-1",
          part: "2.2",
          paper: "P2",
          cmd: "Calculate",
          marks: 3,
          stem: "Kevin Li Wan Po owns Li Wan Po Hardware in Curepipe. He gives trade customers a trade discount of 20% and a cash discount of 5% for payment within 14 days.",
          q: "On 3 May 2026 Kevin sold goods with a list price of $2 500 on credit to Beau Bassin Builders. Calculate:\n(a) the amount that will be entered in Kevin's sales journal\n(b) the amount Beau Bassin Builders will pay if they settle the invoice in full within 14 days.",
          scheme: [
            "1 mark: trade discount $500",
            "1 mark: (a) net invoice value $2 000",
            "1 mark: (b) $1 900 (cash discount $100 on the net amount, own figure rule)",
          ],
          model: `**(a)** Trade discount = 20% x 2 500 = $500
Net invoice value = 2 500 - 500 = **$2 000** (this is what goes in the sales journal)

**(b)** Cash discount = 5% x 2 000 = $100
Amount paid = 2 000 - 100 = **$1 900**`,
        },
        {
          id: "o-accounting-2-2",
          part: "2.2",
          paper: "P2",
          cmd: "Name",
          marks: 3,
          stem: "Kevin Li Wan Po owns Li Wan Po Hardware in Curepipe.",
          q: "Name the business document that Kevin would:\n(a) send to a customer to reduce the amount owed after the customer returns goods\n(b) send to each credit customer at the end of the month showing the balance owed\n(c) receive from a supplier when he buys goods on credit.",
          scheme: [
            "1 mark: (a) credit note",
            "1 mark: (b) statement of account",
            "1 mark: (c) (purchase) invoice",
          ],
          model: `(a) **Credit note**
(b) **Statement of account**
(c) **Invoice** (a purchase invoice from Kevin's point of view)`,
        },
        {
          id: "o-accounting-2-3",
          part: "2.1",
          paper: "P2",
          cmd: "Prepare",
          marks: 8,
          stem: "Kevin gives trade customers a trade discount of 20% and a cash discount of 5% for payment within 14 days. Transactions with Beau Bassin Builders in May 2026:\nMay 1 Balance owed by Beau Bassin Builders $640\nMay 3 Sold goods, list price $2 500, on credit\nMay 8 Beau Bassin Builders returned goods with a list price of $250 from the 3 May sale\nMay 12 Received a cheque for the balance owed on 1 May (no cash discount)\nMay 16 Received a cheque for the amount owing on the 3 May invoice, after the return, less cash discount\nMay 25 Sold goods, list price $1 000, on credit",
          q: "Prepare the account of Beau Bassin Builders in Kevin's sales ledger for May 2026. Balance the account and bring down the balance on 1 June 2026.",
          scheme: [
            "1 mark: May 1 Balance b/d $640 (debit)",
            "1 mark: Sales $2 000 (May 3) and $800 (May 25), both debit",
            "1 mark: Sales returns $200 (credit)",
            "1 mark: Bank $640 (credit)",
            "1 mark: Bank $1 710 (credit)",
            "1 mark: Discount allowed $90 (credit)",
            "1 mark: Balance c/d $800 with totals $3 440",
            "1 mark: June 1 Balance b/d $800 (debit)",
            "Details must name the other account; dates required for full marks",
          ],
          model: `**Workings first** (net values after 20% trade discount):
- May 3 sale: 2 500 x 80% = 2 000
- May 8 return: 250 x 80% = 200
- May 16: amount owing on the invoice = 2 000 - 200 = 1 800; discount 5% x 1 800 = 90; cheque = 1 800 - 90 = 1 710
- May 25 sale: 1 000 x 80% = 800

Double entry check: the customer owes us more = debit; the customer owes us less (returns, payments, discount) = credit.

**Beau Bassin Builders account**
| Date | Details | $ | Date | Details | $ |
|---|---|---|---|---|---|
| May 1 | Balance b/d | 640 | May 8 | Sales returns | 200 |
| May 3 | Sales | 2 000 | May 12 | Bank | 640 |
| May 25 | Sales | 800 | May 16 | Bank | 1 710 |
| | | | May 16 | Discount allowed | 90 |
| | | | May 31 | Balance c/d | 800 |
| | | **3 440** | | | **3 440** |
| Jun 1 | Balance b/d | 800 | | | |`,
        },
        {
          id: "o-accounting-2-4",
          part: "2.3",
          paper: "P2",
          cmd: "Prepare",
          marks: 4,
          stem: "Kevin Li Wan Po owns Li Wan Po Hardware.",
          q: "Prepare journal entries, with narratives, to record the following:\n(a) 20 May 2026: Kevin bought a delivery van costing $18 000 on credit from Port Louis Motors\n(b) 31 May 2026: Kevin took goods costing $350 from the shop for his own use.",
          scheme: [
            "1 mark: (a) Dr Motor vehicles (delivery van) $18 000",
            "1 mark: (a) Cr Port Louis Motors $18 000",
            "1 mark: (b) Dr Drawings $350",
            "1 mark: (b) Cr Purchases $350",
            "Deduct 1 mark once if narratives are missing",
          ],
          model: `Think first: (a) an asset comes in (debit), and Port Louis Motors becomes a creditor (credit). (b) The owner takes value out (Dr Drawings), and the goods leave the purchases figure at cost (Cr Purchases).

**Journal**
| Date | Account | Dr $ | Cr $ |
|---|---|---|---|
| May 20 | Motor vehicles | 18 000 | |
| | Port Louis Motors | | 18 000 |
| | *Purchase of delivery van on credit* | | |
| May 31 | Drawings | 350 | |
| | Purchases | | 350 |
| | *Goods taken by owner for own use, at cost* | | |`,
        },
        {
          id: "o-accounting-2-5",
          part: "2.3",
          paper: "P2",
          cmd: "Calculate",
          marks: 6,
          stem: "Kevin uses the imprest system for petty cash, with a float of $200. During May 2026 the petty cashier paid: stationery $34, postage $18, cleaning $45 and travel $27.",
          q: "(a) Calculate the amount needed to restore the imprest on 31 May 2026.\n(b) State the double entry to record the restoring of the imprest.\n(c) Explain one advantage to Kevin of using the imprest system.",
          scheme: [
            "1 mark: (a) total spent $124",
            "1 mark: (a) amount to restore $124 (balance left $76)",
            "1 mark: (b) Dr Petty cash (book) $124",
            "1 mark: (b) Cr Bank (cash book) $124",
            "1 mark: (c) valid advantage, e.g. spending is checked against vouchers before the float is topped up",
            "1 mark: (c) development, e.g. so misuse or errors by the petty cashier are found quickly / the loss is limited to the float",
          ],
          model: `**(a)** Total spent = 34 + 18 + 45 + 27 = **$124**
Cash left = 200 - 124 = $76, so the amount needed to restore the float to $200 = **$124**

**(b)** Debit Petty cash book $124; Credit Bank (cash book) $124.

**(c)** State: the petty cashier only gets money back for what has been spent, and each payment must be backed by a petty cash voucher.
Explain: Kevin checks the vouchers before giving the $124, so any missing money or misuse is spotted each month, and the most that could ever be lost is the $200 float.`,
        },
      ],
      games: [
        {
          name: "Debit Door, Credit Door",
          idea: "Transaction cards ride a conveyor belt past a wall of T-account doors. Every card must be split into its debit half and credit half.",
          how: "A card such as 'Goods returned to supplier Ali $60' arrives. The player flicks the debit half into the correct account's left door and the credit half into the correct account's right door before it reaches the end of the belt. Correct pairs build a combo; one wrong half jams the belt and the game shows the rule ('a liability decreases on the debit side'). Later levels add drawings of goods and discounts.",
          teaches: "2.1",
        },
        {
          name: "Paper Trail",
          idea: "An in-tray of realistic mini documents for a Curepipe hardware shop: invoices, credit notes, debit notes, statements, receipts and petty cash vouchers.",
          how: "Players stamp each document with the book of prime entry it goes to, or 'not recorded' (debit notes, statements). Invoices printed with list price and trade discount need the net value typed before the stamp counts. A final round gives a pile of documents for one customer and the player builds that customer's ledger account from them.",
          teaches: "2.2, 2.3",
        },
      ],
    },
    "3": {
      gaps: "The notes explain each tool but do not show a suspense account being cleared to zero, a full corrected-profit statement, or what to do with a credit balance in the sales ledger control account.",
      quick: `**Must-know definitions**
- **Trial balance**: a list of ledger balances on a date, in debit and credit columns, to check the arithmetical accuracy of the double entry.
- **Suspense account**: a temporary account holding the trial balance difference until the errors are corrected.
- **Bank reconciliation statement**: explains the difference between the cash book (bank column) and bank statement balances on the same date.
- **Unpresented cheque**: in the cash book, not yet on the bank statement. **Uncredited deposit**: paid in and in the cash book, not yet on the statement.
- **Control account**: a summary account whose balance should equal the total of the balances in the related ledger.

**Common mistakes**
- Using the suspense account for an error that does not affect the trial balance (omission, commission, principle, original entry, complete reversal, compensating).
- Correcting a complete reversal with the original amount. Each account must move by double the amount.
- Putting unpresented cheques or uncredited deposits into the cash book. They only go in the reconciliation statement.
- Including cash sales, or the allowance for irrecoverable debts, in the sales ledger control account.
- Netting a small credit balance off against the debit balance. Show both balances separately.

**Exam technique**
- Write the journals first, then post only the suspense entries. Suspense must close at zero.
- Corrected profit: draft profit, then one line per error (+, - or no effect), then the corrected figure.
- Bank reconciliation: update the cash book first, then reconcile from the updated balance.`,
      questions: [
        {
          id: "o-accounting-3-1",
          part: "3.1",
          paper: "P2",
          cmd: "Identify",
          marks: 4,
          stem: "Anjali Seegobin runs Seegobin Textiles in Goodlands. Her trial balance at 31 October 2026 did not agree: the debit total was $86 420 and the credit total was $86 060. The difference was entered in a suspense account. Her draft profit for the year was $14 300. These errors were then found:\n1. Discount received of $120 had been entered correctly in the supplier's account but not posted to the discount received account.\n2. A payment of $540 for repairs to the shop's air conditioner had been debited to the equipment account.\n3. The sales journal had been undercast (under-totalled) by $300.\n4. Discount allowed of $60 had been entered correctly in the customer's account but not posted to the discount allowed account.\n5. A credit purchase of $650 from Grand Bay Fabrics had been completely omitted from the books.",
          q: "Identify the two errors (from 1 to 5) that did not affect the agreement of the trial balance. For each, name the type of error.",
          scheme: [
            "1 mark: error 2",
            "1 mark: error of principle",
            "1 mark: error 5",
            "1 mark: error of omission",
          ],
          model: `Test each error: did a debit and an equal credit still get recorded? If yes, the trial balance still agrees.

- **Error 2**: repairs $540 debited to equipment, bank credited $540. Both sides were recorded, just in the wrong class of account (revenue expense treated as a non-current asset), so this is an **error of principle**.
- **Error 5**: the purchase was left out completely, so neither side was recorded. This is an **error of omission**.`,
        },
        {
          id: "o-accounting-3-2",
          part: "3.2",
          paper: "P2",
          cmd: "Prepare",
          marks: 5,
          stem: "Use the information about Seegobin Textiles in the previous question (errors 1 to 5).",
          q: "Prepare journal entries to correct errors 1 to 5. Narratives are not required.",
          scheme: [
            "1 mark: 1 Dr Suspense $120, Cr Discount received $120",
            "1 mark: 2 Dr Repairs (maintenance) $540, Cr Equipment $540",
            "1 mark: 3 Dr Suspense $300, Cr Sales $300",
            "1 mark: 4 Dr Discount allowed $60, Cr Suspense $60",
            "1 mark: 5 Dr Purchases $650, Cr Grand Bay Fabrics $650",
          ],
          model: `For each error: what should have happened, what did happen, and what entry closes the gap?

| Error | Account | Dr $ | Cr $ |
|---|---|---|---|
| 1 | Suspense | 120 | |
| | Discount received | | 120 |
| 2 | Repairs | 540 | |
| | Equipment | | 540 |
| 3 | Suspense | 300 | |
| | Sales | | 300 |
| 4 | Discount allowed | 60 | |
| | Suspense | | 60 |
| 5 | Purchases | 650 | |
| | Grand Bay Fabrics | | 650 |

Reasoning for 1, 3 and 4: only one side was missing, so the other side of the correction goes to suspense. Errors 2 and 5 did not affect the trial balance, so suspense is not used.`,
        },
        {
          id: "o-accounting-3-3",
          part: "3.2",
          paper: "P2",
          cmd: "Prepare",
          marks: 8,
          stem: "Use the information about Seegobin Textiles (trial balance totals, draft profit $14 300 and errors 1 to 5).",
          q: "(a) Prepare the suspense account, showing clearly that it is cleared.\n(b) Prepare a statement of corrected profit for the year ended 31 October 2026.",
          scheme: [
            "(a) 1 mark: opening credit entry, difference on trial balance $360",
            "(a) 1 mark: Discount received $120 and Sales $300 on the debit side",
            "(a) 1 mark: Discount allowed $60 on the credit side, totals $420 both sides",
            "(b) 1 mark: draft profit $14 300 with +120 (discount received)",
            "(b) 1 mark: - $540 repairs",
            "(b) 1 mark: + $300 sales",
            "(b) 1 mark: - $60 discount allowed and - $650 purchases",
            "(b) 1 mark: corrected profit $13 470 (own figure rule)",
          ],
          model: `**(a)** Debits exceeded credits by 86 420 - 86 060 = $360, so suspense needed a **credit** of $360 to make the totals agree.

**Suspense account**
| Details | $ | Details | $ |
|---|---|---|---|
| Discount received | 120 | Difference on trial balance | 360 |
| Sales | 300 | Discount allowed | 60 |
| | **420** | | **420** |

The two sides are equal, so the suspense account is cleared.

**(b) Statement of corrected profit for the year ended 31 October 2026**
Rule: income up or expense down = profit up; expense up or income down = profit down; asset/liability only = no effect.

| | $ |
|---|---|
| Draft profit | 14 300 |
| 1 Add discount received omitted | 120 |
| 2 Less repairs wrongly capitalised | (540) |
| 3 Add sales undercast | 300 |
| 4 Less discount allowed omitted | (60) |
| 5 Less purchases omitted | (650) |
| **Corrected profit** | **13 470** |`,
        },
        {
          id: "o-accounting-3-4",
          part: "3.3",
          paper: "P2",
          cmd: "Prepare",
          marks: 8,
          stem: "On 30 November 2026 the bank column of Anjali's cash book showed a debit balance of $2 870. Her bank statement on that date showed a credit balance of $3 420. On comparing them she found:\n- bank charges of $45 on the statement, not in the cash book\n- a standing order for insurance of $250, not in the cash book\n- a credit transfer of $380 from a customer, Mahebourg Boutique, not in the cash book\n- a cheque for $210 from a customer, Rose Belle Stores, was dishonoured; it appears on the statement only\n- cheques paid to suppliers totalling $1 115 had not yet been presented\n- takings paid in on 30 November had not yet been credited by the bank.",
          q: "(a) Update the bank column of the cash book and bring down the corrected balance on 1 December 2026.\n(b) Prepare a bank reconciliation statement at 30 November 2026, calculating the amount of the takings not yet credited.",
          scheme: [
            "(a) 1 mark: Balance b/d $2 870 and credit transfer $380 on the debit side",
            "(a) 1 mark: bank charges $45 and insurance $250 on the credit side",
            "(a) 1 mark: dishonoured cheque Rose Belle Stores $210 on the credit side",
            "(a) 1 mark: corrected balance $2 745 c/d and b/d",
            "(b) 1 mark: starts with updated cash book balance $2 745 (own figure rule)",
            "(b) 1 mark: add unpresented cheques $1 115",
            "(b) 1 mark: less uncredited deposit",
            "(b) 1 mark: uncredited deposit $440 so balance per bank statement $3 420",
          ],
          model: `**Step 1: update the cash book** with items the bank knows about but Anjali did not.
- Money in (debit): credit transfer 380
- Money out (credit): bank charges 45, standing order 250, dishonoured cheque 210

**Cash book (bank column)**
| Date | Details | $ | Date | Details | $ |
|---|---|---|---|---|---|
| Nov 30 | Balance b/d | 2 870 | Nov 30 | Bank charges | 45 |
| Nov 30 | Mahebourg Boutique | 380 | Nov 30 | Insurance | 250 |
| | | | Nov 30 | Rose Belle Stores | 210 |
| | | | Nov 30 | Balance c/d | 2 745 |
| | | **3 250** | | | **3 250** |
| Dec 1 | Balance b/d | 2 745 | | | |

**Step 2: reconcile** the timing differences.

**Bank reconciliation statement at 30 November 2026**
| | $ |
|---|---|
| Balance per updated cash book | 2 745 |
| Add unpresented cheques | 1 115 |
| | 3 860 |
| Less uncredited deposit (takings) | (440) |
| **Balance per bank statement** | **3 420** |

Working: 2 745 + 1 115 - deposit = 3 420, so deposit = 3 860 - 3 420 = **$440**.`,
        },
        {
          id: "o-accounting-3-5",
          part: "3.4",
          paper: "P2",
          cmd: "Prepare",
          marks: 7,
          stem: "Anjali keeps a sales ledger control account. Information for November 2026:\n| | $ |\n|---|---|\n| Balances 1 November: debit | 12 600 |\n| Balances 1 November: credit | 140 |\n| Credit sales | 18 450 |\n| Cash sales | 3 200 |\n| Cheques received from credit customers | 16 980 |\n| Discount allowed | 420 |\n| Sales returns | 610 |\n| Irrecoverable debt written off | 350 |\n| Cheque dishonoured | 210 |\n| Set-off (contra) against purchases ledger | 500 |\n| Increase in allowance for irrecoverable debts | 90 |\n| Balances 30 November: credit | 75 |",
          q: "Prepare Anjali's sales ledger control account for November 2026. Balance the account and bring down the balances on 1 December 2026.",
          scheme: [
            "1 mark: opening balances, debit $12 600 and credit $140",
            "1 mark: credit sales $18 450 (debit)",
            "1 mark: dishonoured cheque $210 (debit)",
            "1 mark: bank $16 980 and discount allowed $420 (credit)",
            "1 mark: sales returns $610 and irrecoverable debts $350 (credit)",
            "1 mark: contra (purchases ledger control) $500 (credit)",
            "1 mark: closing balances, debit $12 335 and credit $75, both c/d and b/d",
            "Max 6 if cash sales or the allowance for irrecoverable debts appear in the account",
          ],
          model: `Sort first: only **credit** customer transactions belong here. Cash sales never involved a trade receivable, and the allowance is kept in its own account, so both are left out.

**Sales ledger control account**
| Date | Details | $ | Date | Details | $ |
|---|---|---|---|---|---|
| Nov 1 | Balance b/d | 12 600 | Nov 1 | Balance b/d | 140 |
| Nov 30 | Sales | 18 450 | Nov 30 | Bank | 16 980 |
| Nov 30 | Bank (dishonoured cheque) | 210 | Nov 30 | Discount allowed | 420 |
| Nov 30 | Balance c/d | 75 | Nov 30 | Sales returns | 610 |
| | | | Nov 30 | Irrecoverable debts | 350 |
| | | | Nov 30 | Purchases ledger control | 500 |
| | | | Nov 30 | Balance c/d | 12 335 |
| | | **31 335** | | | **31 335** |
| Dec 1 | Balance b/d | 12 335 | Dec 1 | Balance b/d | 75 |

Working: debit side 12 600 + 18 450 + 210 + 75 = 31 335; credits before the balance 140 + 16 980 + 420 + 610 + 350 + 500 = 19 000; closing debit balance = 31 335 - 19 000 = **$12 335**.`,
        },
      ],
      games: [
        {
          name: "Suspense Detective",
          idea: "Each level is a case file: a trial balance that does not agree and a set of evidence cards showing ledger extracts with hidden errors.",
          how: "Players inspect each evidence card and decide: does it affect the trial balance? If yes they post the correcting entry into the suspense account, and a meter shows how far it is from zero. If no, they name the error type to file it. A second dial shows draft profit moving with each correction. The case closes only when suspense is exactly zero and the corrected profit is right.",
          teaches: "3.1, 3.2",
        },
        {
          name: "Statement Match-Up",
          idea: "A split screen with a month of cash book entries on one side and the bank statement on the other.",
          how: "Players tick items that appear on both. Unmatched items must be dragged to 'Update cash book' or 'Reconciliation statement'; the two final balances agree only if every item is in the right place. A bonus round drops a month of sales ledger items (including cash sales and the allowance as traps) and players sort them into the debit side, credit side or 'not in the control account'.",
          teaches: "3.3, 3.4",
        },
      ],
    },
    "4": {
      gaps: "The notes miss the revaluation method of depreciation, how a business's policy for the year of purchase and sale changes the charge, the full double entry for recovering a debt already written off, and how to adjust an inventory count taken after the year end item by item.",
      quick: `**Must-know definitions**
- **Capital expenditure**: spending on buying, improving or extending non-current assets, including costs to get them ready for use. **Revenue expenditure**: day-to-day running costs, including maintaining non-current assets.
- **Depreciation**: the estimated loss in value of a non-current asset over its useful life, charged as an expense.
- **Net book value (NBV)**: cost less provision for depreciation.
- **Revaluation method**: depreciation = value at start of year + additions - value at end of year. Used for small items such as loose tools.
- **Net realisable value (NRV)**: estimated selling price less costs to complete and sell.

**Common mistakes**
- Applying the reducing balance % to cost every year. It is applied to the NBV brought forward.
- Ignoring the stated policy (e.g. full year in year of purchase, none in year of sale).
- Mixing up the disposal balance: a balancing figure on the debit side is a **profit**; on the credit side it is a **loss**.
- Charging the whole new allowance for irrecoverable debts. Only the increase (expense) or decrease (income) goes to the income statement.
- Comparing cost and NRV on the total inventory instead of item by item.

**Exam technique**
- Depreciation: write the policy, then one working line per asset per year.
- Expense for the year = paid - opening accrual + closing accrual + opening prepayment - closing prepayment.
- Recovered debt: Dr Customer, Cr Irrecoverable debts recovered; then Dr Bank, Cr Customer.
- Capital/revenue errors: give the effect on profit AND on non-current assets.`,
      questions: [
        {
          id: "o-accounting-4-1",
          part: "4.2",
          paper: "P2",
          cmd: "Calculate",
          marks: 9,
          stem: "Ravi Bhunjun owns Bhunjun Transport in Vacoas. His year ends on 31 December. Delivery vans are depreciated at 25% per annum using the reducing balance method. A full year's depreciation is charged in the year of purchase and none in the year of disposal.\n- 1 January 2024: bought van A for $24 000\n- 1 April 2025: bought van B for $32 000\n- 30 June 2026: sold van A for $11 500 by cheque",
          q: "(a) Calculate the depreciation charge on delivery vans for each of the years ended 31 December 2024, 2025 and 2026.\n(b) Prepare the disposal account for van A.",
          scheme: [
            "(a) 1 mark: 2024 $6 000",
            "(a) 1 mark: 2025 van A $4 500",
            "(a) 1 mark: 2025 van B $8 000 (total $12 500)",
            "(a) 1 mark: 2026 $6 000 (van B only)",
            "(b) 1 mark: debit Delivery vans (cost) $24 000",
            "(b) 1 mark: credit Provision for depreciation $10 500 (own figure rule)",
            "(b) 1 mark: credit Bank $11 500",
            "(b) 1 mark: loss on disposal $2 000",
            "(b) 1 mark: loss shown on the credit side, transferred to the income statement, totals $24 000",
          ],
          model: `**Policy:** 25% of NBV; full year in year of purchase; nothing in year of disposal.

**(a) Workings**
| Year | Van A | Van B | Total charge |
|---|---|---|---|
| 2024 | 25% x 24 000 = 6 000 (NBV 18 000) | - | **$6 000** |
| 2025 | 25% x 18 000 = 4 500 (NBV 13 500) | 25% x 32 000 = 8 000 (NBV 24 000) | **$12 500** |
| 2026 | none, year of disposal | 25% x 24 000 = 6 000 (NBV 18 000) | **$6 000** |

Van B gets a full year in 2025 even though it was bought in April, because that is the policy.

**(b)** Provision for depreciation on van A = 6 000 + 4 500 = 10 500. NBV = 24 000 - 10 500 = 13 500. Proceeds 11 500 are less than NBV, so a loss of 2 000.

**Disposal account (van A)**
| Date | Details | $ | Date | Details | $ |
|---|---|---|---|---|---|
| 2026 Jun 30 | Delivery vans | 24 000 | Jun 30 | Provision for depreciation | 10 500 |
| | | | Jun 30 | Bank | 11 500 |
| | | | Dec 31 | Income statement (loss on disposal) | 2 000 |
| | | **24 000** | | | **24 000** |`,
        },
        {
          id: "o-accounting-4-2",
          part: "4.1",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "In 2026 Ravi paid: (i) $1 800 to fit a refrigeration unit to van B so that it could carry frozen food; (ii) $650 for the regular servicing of the vans.",
          q: "(a) State whether each payment is capital expenditure or revenue expenditure.\n(b) Ravi recorded the $1 800 as an expense. Ignoring depreciation, explain the effect of this on the profit for the year and on the statement of financial position.",
          scheme: [
            "(a) 1 mark: (i) capital expenditure",
            "(a) 1 mark: (ii) revenue expenditure",
            "(b) 1 mark: profit for the year understated by $1 800",
            "(b) 1 mark: non-current assets (vans) understated by $1 800 (and so capital understated)",
          ],
          model: `**(a)**
- (i) **Capital expenditure**: the unit improves the van and adds a new use (carrying frozen food).
- (ii) **Revenue expenditure**: servicing only maintains the vans.

**(b)** Treating the unit as an expense puts an extra $1 800 into expenses, so **profit for the year is understated by $1 800**. The unit is missing from the vans figure, so **non-current assets are understated by $1 800**, and closing capital is understated by the same amount because profit is too low.`,
        },
        {
          id: "o-accounting-4-3",
          part: "4.3",
          paper: "P2",
          cmd: "Prepare",
          marks: 5,
          stem: "Ravi rents a garage for $300 a month. On 1 January 2026 he owed one month's rent. During 2026 he paid $4 200 rent by bank transfer.",
          q: "Prepare the rent account for the year ended 31 December 2026, showing the transfer to the income statement. Balance the account and bring down the balance on 1 January 2027.",
          scheme: [
            "1 mark: 1 Jan Balance b/d $300 on the credit side (accrual)",
            "1 mark: Bank $4 200 debit",
            "1 mark: Income statement $3 600 credit",
            "1 mark: Balance c/d $300 (prepayment) credit, totals $4 200",
            "1 mark: 1 Jan 2027 Balance b/d $300 debit",
          ],
          model: `**Step 1: how much belongs to 2026?** 12 x 300 = **$3 600** (this goes to the income statement).
**Step 2: find the closing balance.** Paid 4 200, of which 300 cleared last year's debt, leaving 3 900 for 2026 onwards. 3 900 - 3 600 = **$300 paid in advance** (January 2027).

**Rent account**
| Date | Details | $ | Date | Details | $ |
|---|---|---|---|---|---|
| 2026 | Bank | 4 200 | 2026 Jan 1 | Balance b/d | 300 |
| | | | Dec 31 | Income statement | 3 600 |
| | | | Dec 31 | Balance c/d | 300 |
| | | **4 200** | | | **4 200** |
| 2027 Jan 1 | Balance b/d | 300 | | | |

The opening $300 owed is a credit balance (a liability). The closing $300 prepaid is a debit balance b/d (an other receivable, a current asset).`,
        },
        {
          id: "o-accounting-4-4",
          part: "4.4",
          paper: "P2",
          cmd: "Prepare",
          marks: 7,
          stem: "At 31 December 2026 Ravi's trade receivables were $18 750 before the following:\n- a customer, Flic en Flac Hotel, owing $750 was declared bankrupt and the debt is to be written off\n- a debt of $280 from Curepipe Caterers, written off in 2025, was recovered in full by cheque during 2026 (not yet recorded)\nThe allowance for irrecoverable debts is to be 4% of trade receivables. On 1 January 2026 the allowance was $820.",
          q: "(a) Prepare journal entries to record the write-off and the recovery of the debt. Narratives are not required.\n(b) Calculate the change in the allowance for irrecoverable debts and state how it is shown in the income statement.\n(c) Show how trade receivables appear in the statement of financial position at 31 December 2026.",
          scheme: [
            "(a) 1 mark: Dr Irrecoverable debts $750, Cr Flic en Flac Hotel $750",
            "(a) 1 mark: Dr Curepipe Caterers $280, Cr Irrecoverable debts recovered $280",
            "(a) 1 mark: Dr Bank $280, Cr Curepipe Caterers $280",
            "(b) 1 mark: new allowance $720 (4% of $18 000)",
            "(b) 1 mark: decrease of $100",
            "(b) 1 mark: shown as income (added to gross profit) / reduces expenses",
            "(c) 1 mark: Trade receivables $18 000 less allowance $720 = $17 280",
          ],
          model: `**(a) Journal**
| Account | Dr $ | Cr $ |
|---|---|---|
| Irrecoverable debts | 750 | |
| Flic en Flac Hotel | | 750 |
| Curepipe Caterers | 280 | |
| Irrecoverable debts recovered | | 280 |
| Bank | 280 | |
| Curepipe Caterers | | 280 |

The recovered debt is first reinstated in the customer's account, so the record shows the customer did pay, then the cheque is recorded.

**(b)** Write off first: 18 750 - 750 = 18 000.
New allowance = 4% x 18 000 = **$720**
Change = 820 - 720 = **$100 decrease**
A decrease is shown as **income** in the income statement (added to gross profit), so it increases profit.

**(c) Statement of financial position (extract) at 31 December 2026**
| Current assets | $ | $ |
|---|---|---|
| Trade receivables | 18 000 | |
| Less allowance for irrecoverable debts | (720) | 17 280 |`,
        },
        {
          id: "o-accounting-4-5",
          part: "4.5",
          paper: "P2",
          cmd: "Calculate",
          marks: 7,
          stem: "Ameenah Joomun owns Joomun Electronics in Port Louis. Her year ended on 31 December 2026 but the inventory was counted on 4 January 2027, valued at cost, $15 600. Between 1 and 4 January 2027:\n- goods were sold for $1 200; Ameenah sells at cost plus 25%\n- goods costing $730 were received from suppliers\nThe count included three damaged tablets which cost $180 each. They can be sold for $150 each after repairs costing $20 each.",
          q: "(a) Calculate the correct value of inventory at 31 December 2026.\n(b) Name the accounting concept that is applied when the damaged tablets are valued below cost.",
          scheme: [
            "(a) 1 mark: method, cost of goods sold = 1 200 x 100/125",
            "(a) 1 mark: $960",
            "(a) 1 mark: $960 added to the count",
            "(a) 1 mark: $730 deducted",
            "(a) 1 mark: tablets reduced by $150 (cost $540, NRV $390)",
            "(a) 1 mark: inventory $15 680 (own figure rule)",
            "(b) 1 mark: prudence",
          ],
          model: `**(a) Workings**
- Goods sold after the year end were still in the shop on 31 December, so add them back **at cost**: cost = 1 200 x 100/125 = **$960**.
- Goods received after the year end were not there on 31 December, so deduct **$730**.
- Damaged tablets: cost 3 x 180 = 540; NRV = 3 x (150 - 20) = 390. Value at the lower, so reduce by 540 - 390 = **$150**.

| | $ |
|---|---|
| Inventory at cost, 4 January 2027 | 15 600 |
| Add goods sold 1 to 4 January, at cost | 960 |
| Less goods received 1 to 4 January | (730) |
| Less reduction of damaged tablets to NRV | (150) |
| **Inventory at 31 December 2026** | **15 680** |

**(b)** **Prudence**: assets and profit must not be overstated, so the expected loss on the tablets is recognised now.`,
        },
      ],
      games: [
        {
          name: "Value Drop",
          idea: "A timeline slider for one delivery van, with a bar showing its NBV shrinking year by year.",
          how: "Players choose the method (straight-line, reducing balance or revaluation) and the year-of-purchase policy, then must predict the next year's depreciation and NBV before it is revealed. Close guesses earn coins. In the last stage the van goes to auction: the hammer price appears and players build the disposal account and decide if it is a profit or a loss before the screen shows the answer.",
          teaches: "4.2",
        },
        {
          name: "Year-End Gatekeeper",
          idea: "A gate stands on 31 December. Bills, receipts, customer debts and stock items queue up on both sides of it.",
          how: "Round 1: invoices land and players sort them into 'capital' (statement of financial position) or 'revenue' (income statement). Round 2: rent and insurance payments spanning the year end must be sliced into 'this year' and 'next year or still owed'. Round 3: customer cards show who has gone bankrupt; players write off debts first, then set the new allowance and say if the change is an expense or income. Round 4: a shelf of goods shows cost and NRV labels and players price each item at the lower figure.",
          teaches: "4.1, 4.3, 4.4, 4.5",
        },
      ],
    },
    "5": {
      gaps: "The notes give layouts but miss the statement of changes in equity, preference shares and issued, called-up and paid-up capital, a subscriptions working, and the need to include discounts and irrecoverable debts when finding credit sales and purchases from incomplete records.",
      quick: `**Must-know definitions**
- **Appropriation account**: shows how partnership profit is shared out.
- **Limited liability**: shareholders can lose only the amount they paid, or agreed to pay, for their shares.
- **Issued** share capital: shares actually issued to shareholders. **Called-up**: the part of the issue price the company has asked for. **Paid-up**: the amount actually received.
- **Preference shares**: fixed rate of dividend, paid before ordinary dividends. **Ordinary shares**: dividend varies with profit; holders normally have voting rights.
- **Prime cost**: direct materials + direct labour + direct expenses. **Cost of production**: prime cost + factory overheads, adjusted for work in progress.
- **Accumulated fund**: a club's capital (assets less liabilities). **Surplus**: excess of income over expenditure.

**Common mistakes**
- Putting drawings, partners' salaries, interest on capital or dividends in the income statement.
- Using subscriptions received instead of subscriptions for the year in the income and expenditure account.
- Finding credit sales from receivables without adding discount allowed and irrecoverable debts.
- Charging all of a shared cost (rent, electricity) to the factory.
- Forgetting goods taken by the owner (deduct from purchases, add to drawings).

**Exam technique**
- Full headings: name, statement, "for the year ended" (income statement) or "at" (financial position).
- Number workings (W1, W2) and show them; method marks are given even if a figure is wrong.
- Mark-up to margin: margin = mark-up / (100 + mark-up). A 25% mark-up = 20% margin.`,
      questions: [
        {
          id: "o-accounting-5-1",
          part: "5.6",
          paper: "P2",
          cmd: "Prepare",
          marks: 14,
          stem: "Nadia Peerbux owns Peerbux Beauty Supplies, a sole trader business in Quatre Bornes. She does not keep full double-entry records.\n| | 1 Jan 2026 $ | 31 Dec 2026 $ |\n|---|---|---|\n| Inventory | 6 400 | 7 100 |\n| Trade receivables | 3 800 | 4 250 |\n| Trade payables | 2 900 | 3 350 |\n| Rent owing | 200 | - |\n| Rent prepaid | - | 150 |\n| Fixtures and fittings at net book value | 12 000 | ? |\nBank summary for 2026. Receipts: from credit customers $41 600; cash sales (all banked) $9 300. Payments: to suppliers $30 150; rent $2 750; wages $8 900; general expenses $1 640; drawings $7 200.\nAdditional information:\n- discount allowed $350 and discount received $420\n- an irrecoverable debt of $180 was written off\n- fixtures and fittings are depreciated at 10% per annum using the reducing balance method\n- Nadia took goods costing $300 for her own use; this has not been recorded",
          q: "Prepare Nadia's income statement for the year ended 31 December 2026. Show your workings for credit sales and credit purchases.",
          scheme: [
            "1 mark: method for credit sales including discount allowed and irrecoverable debt",
            "1 mark: credit sales $42 580",
            "1 mark: revenue $51 880",
            "1 mark: method for credit purchases including discount received",
            "1 mark: purchases $31 020",
            "1 mark: less goods for own use $300",
            "1 mark: opening and closing inventory, cost of sales $30 020",
            "1 mark: gross profit $21 860 (own figure rule)",
            "1 mark: discount received $420 added",
            "1 mark: rent $2 400",
            "1 mark: wages $8 900 and general expenses $1 640",
            "1 mark: discount allowed $350 and irrecoverable debts $180",
            "1 mark: depreciation $1 200",
            "1 mark: profit for the year $7 610 (own figure rule)",
          ],
          model: `**Workings**

(W1) Credit sales: think of a total trade receivables account. What customers owe at the end + everything that cleared their debts - what they owed at the start.
Credit sales = closing 4 250 + receipts 41 600 + discount allowed 350 + irrecoverable debt 180 - opening 3 800 = **$42 580**
Revenue = 42 580 + cash sales 9 300 = **$51 880**

(W2) Credit purchases = closing 3 350 + payments 30 150 + discount received 420 - opening 2 900 = **$31 020**

(W3) Rent = paid 2 750 - opening owing 200 - closing prepaid 150 = **$2 400**

(W4) Depreciation = 10% x 12 000 = **$1 200**

**Peerbux Beauty Supplies: Income statement for the year ended 31 December 2026**
| | $ | $ |
|---|---|---|
| Revenue (W1) | | 51 880 |
| Less cost of sales | | |
| Opening inventory | 6 400 | |
| Purchases (W2) | 31 020 | |
| Less goods for own use | (300) | |
| | 37 120 | |
| Less closing inventory | (7 100) | |
| | | (30 020) |
| **Gross profit** | | 21 860 |
| Add discount received | | 420 |
| | | 22 280 |
| Less expenses | | |
| Rent (W3) | 2 400 | |
| Wages | 8 900 | |
| General expenses | 1 640 | |
| Discount allowed | 350 | |
| Irrecoverable debts | 180 | |
| Depreciation of fixtures and fittings (W4) | 1 200 | |
| | | (14 670) |
| **Profit for the year** | | **7 610** |

Drawings ($7 200 plus the $300 of goods) are not expenses: they go in the capital section of the statement of financial position.`,
        },
        {
          id: "o-accounting-5-2",
          part: "5.2",
          paper: "P2",
          cmd: "Prepare",
          marks: 10,
          stem: "Arvind Gopee and Sophie Laval are partners in Gopee and Laval Tours, Grand Baie. Their partnership agreement provides for:\n- interest on capital at 5% per annum\n- a salary for Sophie of $9 000 per annum\n- interest on drawings: Arvind $180, Sophie $120\n- residual profit shared Arvind 3 : Sophie 2\nCapital accounts: Arvind $60 000, Sophie $40 000. Current accounts on 1 January 2026: Arvind $2 400 credit, Sophie $650 debit. Drawings for 2026: Arvind $16 000, Sophie $14 500. Profit for the year ended 31 December 2026 was $38 300.",
          q: "(a) Prepare the appropriation account for the year ended 31 December 2026.\n(b) Prepare the partners' current accounts in columnar form for the year, bringing down the balances on 1 January 2027.",
          scheme: [
            "(a) 1 mark: interest on drawings $300 added (or $180 and $120)",
            "(a) 1 mark: salary Sophie $9 000 deducted",
            "(a) 1 mark: interest on capital Arvind $3 000, Sophie $2 000",
            "(a) 1 mark: residual profit $24 600",
            "(a) 1 mark: shares Arvind $14 760, Sophie $9 840",
            "(b) 1 mark: opening balances, Arvind $2 400 credit, Sophie $650 debit",
            "(b) 1 mark: drawings and interest on drawings on the debit side",
            "(b) 1 mark: salary and interest on capital on the credit side",
            "(b) 1 mark: shares of profit on the credit side (own figure rule)",
            "(b) 1 mark: closing balances Arvind $3 980, Sophie $5 570, c/d and b/d (credit)",
          ],
          model: `**(a) Gopee and Laval Tours: Appropriation account for the year ended 31 December 2026**
Method: start with profit, add what partners pay in (interest on drawings), take off what they are rewarded first (salary, interest on capital), share what is left in the ratio.

| | $ | $ |
|---|---|---|
| Profit for the year | | 38 300 |
| Add interest on drawings: Arvind | 180 | |
| Sophie | 120 | 300 |
| | | 38 600 |
| Less salary: Sophie | | (9 000) |
| Less interest on capital: Arvind (5% x 60 000) | 3 000 | |
| Sophie (5% x 40 000) | 2 000 | (5 000) |
| **Residual profit** | | 24 600 |
| Share of profit: Arvind (3/5) | 14 760 | |
| Sophie (2/5) | 9 840 | 24 600 |

**(b) Current accounts**
| Details | Arvind $ | Sophie $ | Details | Arvind $ | Sophie $ |
|---|---|---|---|---|---|
| Balance b/d | | 650 | Balance b/d | 2 400 | |
| Drawings | 16 000 | 14 500 | Salary | | 9 000 |
| Interest on drawings | 180 | 120 | Interest on capital | 3 000 | 2 000 |
| Balance c/d | 3 980 | 5 570 | Share of profit | 14 760 | 9 840 |
| | **20 160** | **20 840** | | **20 160** | **20 840** |
| | | | Balance b/d | 3 980 | 5 570 |

Rule: anything that increases what the business owes the partner is a credit; drawings and interest on drawings reduce it, so they are debits.`,
        },
        {
          id: "o-accounting-5-3",
          part: "5.3",
          paper: "P2",
          cmd: "Prepare",
          marks: 7,
          stem: "Riviere Noire Foods Ltd had the following balances on 1 January 2026: ordinary shares of $1 each, fully paid, $200 000; 6% preference shares of $1 each, fully paid, $50 000; general reserve $30 000; retained earnings $41 500.\nDuring 2026:\n- 1 April: 40 000 ordinary shares of $1 each were issued at par, fully paid\n- profit for the year was $58 200\n- $10 000 was transferred to the general reserve\n- the preference dividend for the year was paid in full\n- 30 November: an ordinary dividend of $0.05 per share was paid on all ordinary shares in issue",
          q: "Prepare the statement of changes in equity for the year ended 31 December 2026.",
          scheme: [
            "1 mark: opening balances in all columns (total $321 500)",
            "1 mark: share issue $40 000 in ordinary share capital",
            "1 mark: profit for the year $58 200 in retained earnings",
            "1 mark: transfer $10 000 into general reserve and out of retained earnings",
            "1 mark: preference dividend $3 000",
            "1 mark: ordinary dividend $12 000",
            "1 mark: closing balances 240 000, 50 000, 40 000, 74 700 (total $404 700)",
          ],
          model: `**Workings**
- Preference dividend = 6% x 50 000 = **$3 000**
- Ordinary shares in issue on 30 November = 200 000 + 40 000 = 240 000; dividend = 240 000 x 0.05 = **$12 000**
- Dividends and the transfer to reserve come out of retained earnings, not the income statement.

**Riviere Noire Foods Ltd: Statement of changes in equity for the year ended 31 December 2026**
| | Ordinary share capital $ | Preference share capital $ | General reserve $ | Retained earnings $ | Total $ |
|---|---|---|---|---|---|
| At 1 January 2026 | 200 000 | 50 000 | 30 000 | 41 500 | 321 500 |
| Issue of ordinary shares | 40 000 | | | | 40 000 |
| Profit for the year | | | | 58 200 | 58 200 |
| Transfer to general reserve | | | 10 000 | (10 000) | - |
| Preference dividend paid | | | | (3 000) | (3 000) |
| Ordinary dividend paid | | | | (12 000) | (12 000) |
| **At 31 December 2026** | **240 000** | **50 000** | **40 000** | **74 700** | **404 700** |

Check: 321 500 + 40 000 + 58 200 - 3 000 - 12 000 = 404 700.`,
        },
        {
          id: "o-accounting-5-4",
          part: "5.4",
          paper: "P2",
          cmd: "Prepare",
          marks: 8,
          stem: "Kailash Doorgakant makes fruit juice at Tamarind Falls Juices. Information for the year ended 31 December 2026:\n| | $ |\n|---|---|\n| Inventory of raw materials: 1 January | 7 800 |\n| Inventory of raw materials: 31 December | 8 600 |\n| Work in progress: 1 January | 3 100 |\n| Work in progress: 31 December | 2 700 |\n| Purchases of raw materials | 64 500 |\n| Carriage inwards on raw materials | 1 400 |\n| Direct factory wages | 38 200 |\n| Royalties paid per bottle produced | 2 600 |\n| Indirect factory wages | 11 300 |\n| Rent and rates (factory 3/4, office 1/4) | 9 600 |\n| Electricity (factory 2/3, office 1/3) | 6 000 |\n| Depreciation of factory machinery | 5 500 |",
          q: "Prepare the manufacturing account for the year ended 31 December 2026.",
          scheme: [
            "1 mark: raw materials including carriage inwards ($73 700 before closing inventory)",
            "1 mark: cost of raw materials consumed $65 100",
            "1 mark: prime cost $105 900 (direct wages and royalties included)",
            "1 mark: indirect wages $11 300 and depreciation $5 500 as factory overheads",
            "1 mark: rent and rates $7 200",
            "1 mark: electricity $4 000",
            "1 mark: add opening WIP $3 100, less closing WIP $2 700",
            "1 mark: cost of production $134 300 (own figure rule)",
          ],
          model: `**Workings:** factory rent = 3/4 x 9 600 = 7 200; factory electricity = 2/3 x 6 000 = 4 000. The office shares go to the income statement, not here.

**Tamarind Falls Juices: Manufacturing account for the year ended 31 December 2026**
| | $ | $ |
|---|---|---|
| Inventory of raw materials 1 January | | 7 800 |
| Purchases of raw materials | | 64 500 |
| Carriage inwards | | 1 400 |
| | | 73 700 |
| Less inventory of raw materials 31 December | | (8 600) |
| **Cost of raw materials consumed** | | 65 100 |
| Direct factory wages | | 38 200 |
| Royalties | | 2 600 |
| **Prime cost** | | 105 900 |
| Factory overheads: | | |
| Indirect factory wages | 11 300 | |
| Rent and rates | 7 200 | |
| Electricity | 4 000 | |
| Depreciation of factory machinery | 5 500 | 28 000 |
| | | 133 900 |
| Add work in progress 1 January | | 3 100 |
| | | 137 000 |
| Less work in progress 31 December | | (2 700) |
| **Cost of production** | | **134 300** |

Royalties are a direct expense because they are paid for each bottle made, so they belong in prime cost.`,
        },
        {
          id: "o-accounting-5-5",
          part: "5.5",
          paper: "P2",
          cmd: "Calculate",
          marks: 4,
          stem: "The Flacq Chess Club charges members an annual subscription of $40. On 1 January 2026 subscriptions in arrears were $120 and subscriptions in advance were $200. During 2026 the club received $3 480 in subscriptions. On 31 December 2026 subscriptions in arrears were $160 and subscriptions in advance were $280.",
          q: "Calculate the subscriptions income to be shown in the income and expenditure account for the year ended 31 December 2026.",
          scheme: [
            "1 mark: deduct opening arrears $120",
            "1 mark: add opening advance $200",
            "1 mark: add closing arrears $160 and deduct closing advance $280",
            "1 mark: $3 440",
          ],
          model: `Start with cash received, then ask for each balance: does it belong to 2026?

| | $ |
|---|---|
| Subscriptions received | 3 480 |
| Less arrears for 2025 received this year | (120) |
| Add advance received in 2025 for 2026 | 200 |
| Add arrears for 2026 still owed | 160 |
| Less advance received for 2027 | (280) |
| **Subscriptions for 2026** | **3 440** |

Check: 3 440 / 40 = 86 members, a whole number, so the answer is sensible. Closing arrears $160 is a current asset and closing advance $280 is a current liability.`,
        },
      ],
      games: [
        {
          name: "Statement Builder",
          idea: "A jigsaw of financial statements: item tiles with amounts must be dropped into the right place in a skeleton statement.",
          how: "Each level gives a skeleton (sole trader income statement and statement of financial position, partnership appropriation and current accounts, company statement of changes in equity, or club income and expenditure account) and a pile of tiles. Tiles dropped in the wrong section bounce back with a hint ('Partners' salaries are not expenses'). Subtotals light up only when every tile above them is correct. Club levels swap the labels (surplus, accumulated fund) to train the vocabulary.",
          teaches: "5.1, 5.2, 5.3, 5.5",
        },
        {
          name: "Factory to Shelf, then the Shoebox",
          idea: "Two linked modes: a juice factory costing line, then a shopkeeper's shoebox of loose records to rebuild.",
          how: "Factory mode: cost cards (raw materials, carriage, wages, royalties, rent split) travel along a conveyor through stations labelled raw materials consumed, prime cost, factory overheads and work in progress; players route each card and split shared costs with a slider. Shoebox mode: a trader has only bank statements and lists of debts; players fill a total trade receivables account to find credit sales, then use a mark-up wheel to find missing figures before building the income statement.",
          teaches: "5.4, 5.6",
        },
      ],
    },
    "6": {
      gaps: "The notes list the formulas but do not show how to find average inventory and capital employed from given data, what working capital is, or a structured way to answer comparison and 'advise' questions with figures and a judgement.",
      quick: `**Must-know definitions**
- **Profitability**: the ability of a business to make profit in relation to its revenue or to the capital used.
- **Liquidity**: the ability of a business to pay its short-term debts as they fall due.
- **Working capital**: current assets less current liabilities.
- **Capital employed** (sole trader): owner's capital + non-current liabilities (the same as total assets less current liabilities).
- **Rate of inventory turnover**: the number of times the average inventory is sold and replaced in a year. Average inventory = (opening + closing) / 2.

**Common mistakes**
- Using closing inventory instead of average inventory for inventory turnover.
- Writing the current ratio as a percentage or without ": 1".
- Using total revenue when the question gives credit sales for trade receivables turnover.
- Describing a ratio ("it is higher") without saying why it might be so or what it means for the business.
- Saying a high current ratio is always good: it may mean idle cash, too much inventory or slow-paying customers.

**Exam technique**
- Each calculation: formula, figures substituted, answer with unit (%, : 1, times, days), 2 decimal places unless told otherwise.
- Comparison point = both figures + which is better + a likely reason + the effect.
- "Discuss" or "advise": points for, points against, then a clear judgement that follows from them.
- Name the user and link them to the ratio they care about (bank: liquidity and ability to pay interest).`,
      questions: [
        {
          id: "o-accounting-6-1",
          part: "6.1",
          paper: "P2",
          cmd: "Calculate",
          marks: 6,
          stem: "Rajesh Ramsurrun owns RR Electronics in Rose-Hill. Extracts for the year ended 31 March 2027:\n| | $ |\n|---|---|\n| Revenue (all credit sales) | 240 000 |\n| Cost of sales | 180 000 |\n| Profit for the year | 21 600 |\n| Inventory 1 April 2026 | 26 000 |\n| Inventory 31 March 2027 | 34 000 |\n| Trade receivables 31 March 2027 | 29 600 |\n| Other receivables 31 March 2027 | 400 |\n| Trade payables 31 March 2027 | 18 000 |\n| Other payables 31 March 2027 | 1 000 |\n| Bank overdraft 31 March 2027 | 6 000 |\n| Capital employed 31 March 2027 | 120 000 |",
          q: "Calculate the following ratios for RR Electronics:\n(i) gross margin\n(ii) profit margin\n(iii) return on capital employed.",
          scheme: [
            "(i) 1 mark: formula/working 60 000 / 240 000 x 100; 1 mark: 25%",
            "(ii) 1 mark: formula/working 21 600 / 240 000 x 100; 1 mark: 9%",
            "(iii) 1 mark: formula/working 21 600 / 120 000 x 100; 1 mark: 18%",
            "Answer mark requires the % sign",
          ],
          model: `**(i) Gross margin** = Gross profit / Revenue x 100
Gross profit = 240 000 - 180 000 = 60 000
= 60 000 / 240 000 x 100 = **25%**

**(ii) Profit margin** = Profit for the year / Revenue x 100
= 21 600 / 240 000 x 100 = **9%**

**(iii) Return on capital employed** = Profit for the year / Capital employed x 100
= 21 600 / 120 000 x 100 = **18%**`,
        },
        {
          id: "o-accounting-6-2",
          part: "6.1",
          paper: "P2",
          cmd: "Calculate",
          marks: 8,
          stem: "Use the information for RR Electronics in the previous question.",
          q: "Calculate the following ratios for RR Electronics, to two decimal places where appropriate:\n(i) current ratio\n(ii) liquid (acid test) ratio\n(iii) rate of inventory turnover\n(iv) trade receivables turnover in days.",
          scheme: [
            "(i) 1 mark: current assets $64 000 and current liabilities $25 000; 1 mark: 2.56 : 1",
            "(ii) 1 mark: (64 000 - 34 000) / 25 000; 1 mark: 1.20 : 1",
            "(iii) 1 mark: average inventory $30 000; 1 mark: 6 times",
            "(iv) 1 mark: 29 600 / 240 000 x 365; 1 mark: 45.02 days (accept 45 days)",
          ],
          model: `**Workings**
- Current assets = inventory 34 000 + trade receivables 29 600 + other receivables 400 = **64 000**
- Current liabilities = trade payables 18 000 + other payables 1 000 + bank overdraft 6 000 = **25 000**
- Average inventory = (26 000 + 34 000) / 2 = **30 000**

**(i) Current ratio** = Current assets : Current liabilities = 64 000 : 25 000 = **2.56 : 1**

**(ii) Liquid ratio** = (Current assets - Inventory) : Current liabilities = (64 000 - 34 000) : 25 000 = 30 000 : 25 000 = **1.20 : 1**

**(iii) Rate of inventory turnover** = Cost of sales / Average inventory = 180 000 / 30 000 = **6 times**

**(iv) Trade receivables turnover** = Trade receivables / Credit sales x 365 = 29 600 / 240 000 x 365 = **45.02 days**`,
        },
        {
          id: "o-accounting-6-3",
          part: "6.3",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: "Rajesh has found these ratios for Lam Electronics, a similar shop in Port Louis, for the year ended 31 December 2026:\n| Ratio | RR Electronics | Lam Electronics |\n|---|---|---|\n| Gross margin | 25% | 30% |\n| Profit margin | 9% | 8% |\n| Return on capital employed | 18% | 15% |\n| Current ratio | 2.56 : 1 | 1.60 : 1 |\n| Liquid ratio | 1.20 : 1 | 0.70 : 1 |\n| Rate of inventory turnover | 6 times | 9 times |\n| Trade receivables turnover | 45 days | 30 days |",
          q: "Rajesh says: 'RR Electronics performed better than Lam Electronics in every way.' Discuss whether you agree with Rajesh. Justify your answer.",
          scheme: [
            "1 mark per valid comparison using the figures, max 3",
            "1 mark per developed explanation of a likely cause or effect, max 3",
            "1 mark: a judgement (does not agree fully / partly agrees)",
            "1 mark: judgement supported by the analysis",
            "Max 4 if no figures are used",
          ],
          model: `**Points that support Rajesh**
- Profit margin: RR 9% v Lam 8%. Although RR's gross margin is lower, it keeps more of each $ of revenue as profit, so its expenses must be lower: expenses take 25 - 9 = 16% of revenue at RR but 30 - 8 = 22% at Lam.
- ROCE: RR 18% v Lam 15%. RR earns more profit for every $ invested, which is better for Rajesh as owner.
- Liquidity: RR's liquid ratio is 1.20 : 1 against Lam's 0.70 : 1. RR can pay its current liabilities without selling inventory; Lam would struggle to pay its debts quickly.

**Points against Rajesh**
- Gross margin: RR 25% v Lam 30%. RR either charges lower prices or pays more for its goods, so it earns less gross profit on each sale.
- Inventory turnover: RR 6 times v Lam 9 times. RR sells its inventory more slowly. In electronics this is a risk because goods go out of date and may have to be sold below cost.
- Receivables: RR 45 days v Lam 30 days. RR's customers take longer to pay, so cash is tied up and the risk of irrecoverable debts is higher.
- RR's high current ratio (2.56 : 1) is partly caused by the large inventory and receivables, so some of its 'liquidity' is idle resources.

**Judgement:** I do not fully agree. RR is more profitable overall and more liquid, but it is less efficient than Lam at managing inventory and collecting debts, and earns a lower gross margin. Rajesh should reduce inventory levels and tighten credit control, which would turn some of those idle current assets into cash.`,
        },
        {
          id: "o-accounting-6-4",
          part: "6.4",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Rajesh is applying to a bank for a loan to open a second shop.",
          q: "State two ratios the bank would be interested in and explain why each is important to the bank.",
          scheme: [
            "1 mark per relevant ratio, max 2: liquid ratio, current ratio, profit margin, ROCE",
            "1 mark per explanation linked to the bank, max 2: e.g. liquidity shows whether short-term debts and loan repayments can be met; profitability shows whether the business can afford interest and repayments from profit",
          ],
          model: `**1. Liquid (acid test) ratio.** The bank wants to know whether RR can pay its short-term debts, including loan repayments, without relying on selling inventory. RR's 1.20 : 1 suggests it can.

**2. Profit margin (or ROCE).** The bank needs RR to make enough profit to pay the interest and repay the loan. A steady 9% profit margin shows the business generates profit from its sales.`,
        },
        {
          id: "o-accounting-6-5",
          part: "6.5",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "RR Electronics' ratios are for the year ended 31 March 2027. Lam Electronics' ratios are for the year ended 31 December 2026.",
          q: "Explain two limitations of using these ratios to compare RR Electronics with Lam Electronics.",
          scheme: [
            "1 mark per limitation identified, max 2",
            "1 mark per explanation applied to the two businesses, max 2",
            "Valid limitations include: different year ends; different accounting policies (depreciation, inventory); different size or location; historic figures; ignore non-financial factors; one year only",
          ],
          model: `**1. Different year ends.** RR's year ends on 31 March and Lam's on 31 December, so the periods cover different months. Electronics sales may be seasonal (for example around the end-of-year holidays), and inventory levels on the two dates may not be typical, so the ratios are not measured on the same basis.

**2. Ratios ignore non-financial factors.** They do not show things like the shops' locations, staff skill or customer service. Lam may have a busier site in Port Louis, which could explain its faster inventory turnover rather than better management.`,
        },
      ],
      games: [
        {
          name: "Ratio Health Check",
          idea: "A clinic where sick businesses are the patients and ratios are the medical tests.",
          how: "Each patient arrives with a short set of statements and a complaint ('I never have cash on payday'). Players order tests by calculating chosen ratios with a built-in calculator; each test costs time, so choosing the right ratios matters. They then pick a diagnosis (slow inventory, poor credit control, falling gross margin, liquidity problem) and prescribe an action. A wrong prescription makes the patient's health bar drop next visit.",
          teaches: "6.1, 6.2",
        },
        {
          name: "Investor's Table",
          idea: "Players sit at a table as different users of accounts, deciding about two rival shops from their ratio cards.",
          how: "Each player gets a role card (bank, supplier, shareholder, employee) and must choose the two ratios that matter most to them before voting to lend, supply, invest or stay. Then a hidden fact card is turned over (different year ends, a different depreciation method, a new competitor next door) and players must say whether it weakens the comparison and whether they change their vote.",
          teaches: "6.3, 6.4, 6.5",
        },
      ],
    },
    "7": {
      gaps: "The notes table the concepts and list ethical principles but do not show how to apply a concept to a given situation in exam wording, how errors still happen with software, or how green choices change specific figures in the accounts.",
      quick: `**Must-know definitions**
- **Prudence**: profits and assets must not be overstated, and losses and liabilities must not be understated.
- **Realisation**: revenue is recognised when goods or services are passed to the customer, not when the cash is received.
- **Accruals (matching)**: income and expenses are recorded in the period to which they relate.
- **Going concern**: the business is expected to continue operating for the foreseeable future.
- **Materiality**: items too small to affect users' decisions need not be treated strictly (a cheap stapler is expensed).
- **Integrity**: being honest and straightforward. **Objectivity**: not letting bias or pressure affect judgement. **Confidentiality**: not sharing business information without permission.

**Common mistakes**
- Naming the concept but not linking it to the situation in the question.
- Confusing accruals (when an expense or income belongs) with realisation (when a sale is recognised).
- Confusing business entity (owner separate from business) with going concern (business will continue).
- Saying accounting software removes all errors: errors of principle, omission, commission and original entry can still happen.

**Exam technique**
- Concept answers: name it, define it in one line, then apply it to the case.
- Ethics answers: name the principle, say how it is broken, say who could be misled and the consequence.
- Technology and sustainability: one benefit, one risk with a control, the effect on the accounts, then a judgement for this business.`,
      questions: [
        {
          id: "o-accounting-7-1",
          part: "7.1",
          paper: "P2",
          cmd: "Name",
          marks: 4,
          stem: "Leena Ah-Kee runs Ah-Kee Stationers in Mahebourg. Her accountant made these decisions when preparing the accounts for the year ended 31 December 2026:\n(a) a family holiday paid from the business bank account was recorded as drawings\n(b) a $12 calculator bought for the office was treated as an expense, not a non-current asset\n(c) goods ordered by a school on 28 December but delivered on 5 January were recorded as a sale in January\n(d) the shop fittings were depreciated by the straight-line method, as in every previous year",
          q: "Name the accounting concept applied in each of (a) to (d).",
          scheme: [
            "1 mark: (a) business entity",
            "1 mark: (b) materiality",
            "1 mark: (c) realisation",
            "1 mark: (d) consistency",
          ],
          model: `Look for the key idea in each decision:
(a) The owner's private spending is kept separate from the business: **business entity**.
(b) The item is too small to be worth treating as a non-current asset: **materiality**.
(c) The sale is recognised when the goods pass to the customer (5 January), not when ordered: **realisation**.
(d) The same method is used every year so results can be compared: **consistency**.`,
        },
        {
          id: "o-accounting-7-2",
          part: "7.1",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Leena wants to value her closing inventory at selling price because 'that is what it is really worth'.",
          q: "Explain why the accountant should value inventory at the lower of cost and net realisable value rather than at selling price. Name the accounting concepts involved.",
          scheme: [
            "1 mark: names prudence",
            "1 mark: explains that profit and assets must not be overstated",
            "1 mark: names realisation",
            "1 mark: applies, e.g. valuing at selling price includes profit on goods not yet sold, so profit and inventory would be overstated",
          ],
          model: `**Prudence** says profits and assets must not be overstated. If Leena values unsold stationery at selling price, closing inventory is higher, cost of sales is lower and profit is overstated.

**Realisation** says profit is only earned when the goods pass to a customer. The difference between cost and selling price on unsold goods is profit that has not yet been made, so it cannot be included.

So inventory is valued at cost, or at net realisable value if that is lower (for example damaged goods), which gives users a figure they can rely on.`,
        },
        {
          id: "o-accounting-7-3",
          part: "7.2",
          paper: "P2",
          cmd: "Explain",
          marks: 6,
          stem: "Leena employs a book-keeper, Dev. Leena asked Dev to record a cash sale of $3 000 as a loan from a friend so that the profit for the year would be lower. Dev did this. Dev also told his cousin, who owns a rival stationery shop, Leena's monthly sales figures.",
          q: "Identify two ethical principles that Dev has broken. For each, explain how he broke it and one possible consequence.",
          scheme: [
            "1 mark: integrity",
            "1 mark: explanation, e.g. he knowingly recorded a false entry (a sale disguised as a liability)",
            "1 mark: consequence, e.g. profit and tax understated; lenders and tax authorities misled; legal penalties",
            "1 mark: confidentiality",
            "1 mark: explanation, e.g. he gave the business's information to an outsider without permission",
            "1 mark: consequence, e.g. the rival could undercut prices or target customers; Leena loses trust in Dev / he could lose his job",
            "Accept objectivity (gave in to pressure from his employer) as an alternative to integrity, max 3 per principle",
          ],
          model: `**1. Integrity (being honest and straightforward)**
- How broken: Dev knowingly recorded a $3 000 sale as a loan. Revenue is understated by $3 000 and liabilities are overstated by $3 000, so the accounts are false.
- Consequence: profit, and so tax, is understated. Anyone relying on the accounts (tax authorities, a bank) is misled, and both Leena and Dev could face penalties.

**2. Confidentiality (not sharing information without permission)**
- How broken: Dev passed Leena's monthly sales figures to a competitor.
- Consequence: the rival shop can use the figures to set prices or target Leena's busiest months, harming her sales, and Leena can no longer trust Dev with her records.`,
        },
        {
          id: "o-accounting-7-4",
          part: "7.3",
          paper: "P2",
          cmd: "Advise",
          marks: 8,
          stem: "Leena keeps handwritten books. She is thinking of changing to cloud accounting software that costs $40 a month. Dev has never used accounting software.",
          q: "Advise Leena whether she should change to cloud accounting software. Justify your answer.",
          scheme: [
            "1 mark per benefit identified, max 2; 1 mark per benefit developed/applied, max 2",
            "1 mark per drawback identified, max 2; 1 mark per drawback developed/applied, max 2",
            "Max 7 without a justified decision; 1 mark for a decision supported by the points made",
            "Benefits: faster and arithmetically accurate; automatic double entry, trial balance and statements; up-to-date information for decisions; easy sharing with accountant; backups held off-site",
            "Drawbacks: monthly cost $480 a year; training needed for Dev; errors of principle/omission still possible; depends on internet; risk of hacking so passwords and access controls needed",
          ],
          model: `**Benefits**
- The software posts both sides of each entry and adds up automatically, so arithmetical errors and a trial balance that does not agree become much less likely. This saves Dev time at the year end.
- Leena could see up-to-date figures (sales, bank balance, amounts owed by schools) at any time, helping her decide when to reorder stock or chase customers.

**Drawbacks**
- Cost: $40 x 12 = $480 a year, plus Dev's training time. For a small shop this is a real expense that reduces profit.
- Software only records what it is given: if Dev enters a transaction in the wrong account or leaves it out, the error remains. Data stored online could also be hacked, so Leena would need strong passwords, limited access and regular checks.

**Advice:** Leena should change to the software. The $480 a year is small compared with the time saved and the better information she gets, and the risks can be controlled with training for Dev, passwords and reviewing reports each month. However, she should only switch once Dev is trained, perhaps keeping the handwritten books for one month alongside the software to check the new records.`,
        },
        {
          id: "o-accounting-7-5",
          part: "7.3",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Leena wants Ah-Kee Stationers to become more sustainable. She is considering (i) sending all invoices and statements by email instead of on paper, and (ii) installing solar panels on the shop roof.",
          q: "For each proposal, explain how it would affect the financial statements of Ah-Kee Stationers.",
          scheme: [
            "(i) 1 mark: lower expenses (paper, printing, postage)",
            "(i) 1 mark: so profit for the year increases (or development, e.g. faster delivery of statements may speed up customer payments)",
            "(ii) 1 mark: capital expenditure, non-current asset increases on the statement of financial position",
            "(ii) 1 mark: depreciation charged each year but electricity expense falls, so profit changes by the difference",
          ],
          model: `**(i) Emailing invoices and statements**
- Stationery, printing and postage expenses fall, so **profit for the year increases**.
- Customers receive statements sooner, which may help them pay faster and reduce trade receivables days.

**(ii) Solar panels**
- The panels are **capital expenditure**: they appear as a non-current asset on the statement of financial position and are paid for once (reducing bank or adding a loan).
- Each year **depreciation** on the panels is charged as an expense, but the **electricity expense falls**. Profit rises only if the electricity saved is greater than the depreciation charge.`,
        },
      ],
      games: [
        {
          name: "Concept Courtroom",
          idea: "Players are judges ruling on short cases from a small Mahebourg shop's year-end decisions.",
          how: "Each case is read out ('A $12 calculator was expensed'). Two lawyer characters argue for different concepts, one right and one a tempting trap (accruals v realisation, entity v going concern). The player rules for one concept and must complete a one-line verdict linking it to the case. A correct verdict with a good link earns full points; the right concept with no link earns half.",
          teaches: "7.1",
        },
        {
          name: "The Book-keeper's Dilemma",
          idea: "A branching story where the player is a new book-keeper facing pressure, shortcuts and new technology.",
          how: "Scenes present choices: the owner asks to disguise a sale, a cousin asks for sales figures, the backup is skipped to save time, a supplier offers a gift. Meters track trust, legal risk and business health. At the end of each chapter the game names the ethical principle that was kept or broken. The final chapter asks the player to choose software controls and one green investment, then shows the effect on expenses, depreciation and profit.",
          teaches: "7.2, 7.3",
        },
      ],
    },
  },
};
