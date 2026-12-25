# Answer scheme
**O Level Computer Science (2210) · Chapter 5: The internet and its uses**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [2 marks]
*P1 style, syllabus 5.1*

Explain the difference between the internet and the World Wide Web.

**Mark points**

- 1 mark: the internet is a global network of interconnected networks / the infrastructure (hardware and connections)
- 1 mark: the World Wide Web is the collection of websites and web pages that are accessed using the internet

**Model answer**

- The **internet** is the global **network of networks**: the infrastructure of devices, cables and connections.
- The **World Wide Web** is the **collection of websites and web pages** that are accessed **using** the internet (through a browser using HTTP or HTTPS).

## 2. Describe [5 marks]
*P1 style, syllabus 5.1*

> Priya types the URL https://www.bloomscafe.mu/menu.html into her web browser.

Describe how the web page is located and displayed in her browser.

**Mark points**

- 1 mark: the browser sends the domain name (www.bloomscafe.mu) to a DNS server
- 1 mark: the DNS server looks up the matching IP address
- 1 mark: if it does not have it, the request is passed to another DNS server
- 1 mark: the IP address is returned to the browser
- 1 mark: the browser sends a request to the web server at that IP address for the page menu.html
- 1 mark: the web server sends the HTML for the page to the browser
- 1 mark: the browser renders / interprets the HTML to display the page
- Max 5

**Model answer**

- Priya's browser sends the **domain name** www.bloomscafe.mu to a **DNS server**.
- The DNS server finds the matching **IP address**. If it does not hold it, it **asks another DNS server**.
- The **IP address is returned** to the browser.
- The browser uses the IP address to send a request to the **web server** for **menu.html**, using HTTPS.
- The web server sends the **HTML** back and the browser **renders** it so Priya sees the menu.

## 3. Explain [4 marks]
*P1 style, syllabus 5.1*

> An online bookshop in Rose-Hill uses session cookies and persistent cookies on its website.

Explain the difference between session cookies and persistent cookies, giving one use of each for the bookshop.

**Mark points**

- 1 mark: session cookies are temporary / stored in memory and deleted when the browser is closed
- 1 mark: use, e.g. remembering the items in the shopping basket while the customer browses
- 1 mark: persistent cookies are saved on the user's device and stay until their expiry date or until deleted
- 1 mark: use, e.g. remembering login details / language preference / tracking browsing to show recommended books

**Model answer**

- A **session cookie** is **temporary**: it is deleted when the browser is **closed**. The bookshop uses it to remember the **books in the basket** while the customer moves between pages.
- A **persistent cookie** is **saved on the device** and stays until its **expiry date** (or until the user deletes it). The bookshop uses it to **remember the customer's login** or to **recommend books** based on what they looked at last time.

## 4. Explain [4 marks]
*P1 style, syllabus 5.2*

Explain how blockchain is used to make digital currency transactions secure.

**Mark points**

- 1 mark: blockchain is a decentralised digital ledger / record of all transactions
- 1 mark: copies of the blockchain are held on many computers in the network / no single central authority
- 1 mark: each block stores transaction data, a timestamp and a hash of the block
- 1 mark: each block also stores the hash of the previous block, linking the blocks
- 1 mark: if a block is changed, its hash changes and no longer matches the next block, so tampering is detected
- Max 4

**Model answer**

- A blockchain is a **decentralised digital ledger** of every transaction. Copies are held on **many computers**, so no single bank controls it.
- Each **block** stores the transaction data, a **timestamp**, its own **hash** and the **hash of the previous block**.
- If someone tries to change a transaction, that block's **hash changes**, so it **no longer matches** the hash stored in the next block. The chain is broken and the tampering is **detected**.

## 5. Describe [6 marks]
*P1 style, syllabus 5.3*

> The MauriSave bank in Port Louis is worried about three threats to its online banking customers: phishing, pharming and brute-force attacks.

For each threat, describe what it is and give one way the bank or its customers can help prevent it.

**Mark points**

- For each threat: 1 mark description, 1 mark matching prevention (max 2 per threat, 6 total)
- Phishing: legitimate-looking email/message sent to trick the user into clicking a link or giving personal details
- Phishing prevention: do not click links in unexpected emails / check the sender address and spelling / staff and customer training / spam filters
- Pharming: malicious code installed or DNS entry changed so the user is redirected to a fake website even when the correct URL is typed
- Pharming prevention: anti-malware to remove the code / check the URL and padlock (HTTPS certificate) before entering details
- Brute-force: trying many combinations of passwords until the correct one is found
- Brute-force prevention: lock the account after a set number of failed attempts / strong, long passwords / two-step verification
- Do not award the same prevention twice

**Model answer**

- **Phishing**: a criminal sends an email that **looks like it comes from MauriSave**, asking the customer to click a link and enter their login details on a fake page. **Prevention**: customers should **not click links in unexpected emails** and should check the sender's address and spelling.
- **Pharming**: **malicious code** on the customer's computer (or a changed DNS entry) **redirects** them to a fake bank site **even when they type the correct URL**. **Prevention**: use **anti-malware** to find and remove the code, and check the **URL and HTTPS padlock** before logging in.
- **Brute-force attack**: a program **tries many passwords** one after another until one works. **Prevention**: the bank **locks the account after a set number of failed attempts**, and customers use long, complex passwords.
