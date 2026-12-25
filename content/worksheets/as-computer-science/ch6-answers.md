# Answer scheme
**AS Level Computer Science (9618) · Chapter 6: Security, privacy and data integrity**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [3 marks]
*P1 style, syllabus 6.1*

Explain the difference between data security, data privacy and data integrity.

**Mark points**

- 1 mark: data security: protecting data from loss, damage or unauthorised access
- 1 mark: data privacy: keeping personal data confidential / only seen by those who have the right to see it / controlled by law
- 1 mark: data integrity: data is accurate, complete and up to date / consistent

**Model answer**

- **Data security**: protecting data against **loss, damage or unauthorised access**.
- **Data privacy**: keeping **personal data confidential**, so it is only available to people with the right to see it.
- **Data integrity**: the data is **accurate, complete and consistent**.

## 2. Explain [4 marks]
*P1 style, syllabus 6.1*

Explain the difference between phishing and pharming, and give one way a user can reduce the risk of each.

**Mark points**

- 1 mark: phishing: an email/message that appears to come from a legitimate source, asking the user to click a link or give personal details
- 1 mark: pharming: malicious code on the computer/DNS server redirects the user to a fake website without their knowledge, even if the correct URL is typed
- 1 mark: phishing prevention: do not click links in unexpected emails / check the sender's address / spam filter / type the website address yourself
- 1 mark: pharming prevention: check the URL and that the site uses HTTPS with a valid certificate / anti-malware software / use a trusted DNS

**Model answer**

- **Phishing**: the user receives a **legitimate-looking email or message** that tries to get them to **click a link** or **reveal personal details**. The user has to take the action.
- **Pharming**: **malicious code** on the computer or a DNS server **redirects** the user to a **fake website**, even when they type the correct address. The user does nothing unusual.
- Reduce phishing: **do not click links** in unexpected emails; type the bank's address yourself and check the sender's address.
- Reduce pharming: check the site uses **HTTPS with a valid digital certificate** and run up-to-date **anti-malware** software.

## 3. Identify [3 marks]
*P1 style, syllabus 6.2*

> An online form for a driving school in Quatre Bornes asks learners for their age in years, which must be a whole number from 17 to 99.

(a) State the difference between validation and verification. [1]
(b) Identify two validation checks that should be used on the age field, and describe each one for this field. [2]

**Mark points**

- (a) 1 mark: validation checks the data is reasonable/sensible/follows rules; verification checks the data has been entered or copied accurately / matches the original
- (b) 1 mark each, max 2: range check: age is from 17 to 99 inclusive / type check: age is an integer / presence check: the field is not left empty / length check: 2 characters

**Model answer**

**(a)** **Validation** checks that data is **reasonable** and follows set rules. **Verification** checks that data has been **entered or copied accurately**, matching the original.

**(b)**

- **Range check**: the age must be **between 17 and 99 inclusive**.
- **Type check**: the age must be a **whole number** (integer), so 18.5 or "eighteen" is rejected.

## 4. Identify [4 marks]
*P1 style, syllabus 6.2*

> Four bytes and a parity byte are sent using even parity. The first bit of each byte is its parity bit. The parity byte gives even parity for each column. The block received is:
> 
> | | Bit 1 | Bit 2 | Bit 3 | Bit 4 | Bit 5 | Bit 6 | Bit 7 | Bit 8 |
> |---|---|---|---|---|---|---|---|---|
> | Byte 1 | 0 | 1 | 0 | 1 | 1 | 0 | 0 | 1 |
> | Byte 2 | 0 | 1 | 1 | 0 | 0 | 1 | 1 | 0 |
> | Byte 3 | 1 | 0 | 1 | 1 | 0 | 0 | 1 | 1 |
> | Byte 4 | 1 | 1 | 0 | 0 | 0 | 1 | 0 | 1 |
> | Parity byte | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 1 |

One bit has been changed during transmission. Identify the bit in error, explain how you found it, and write the corrected byte.

**Mark points**

- 1 mark: byte 3 has an odd number of 1s (5), so the error is in byte 3
- 1 mark: column/bit 5 has an odd number of 1s (1), so the error is in bit 5
- 1 mark: the error is where they cross: byte 3, bit 5
- 1 mark: corrected byte 3 is 10111011

**Model answer**

**Step 1, rows:** count the 1s in each byte. Bytes 1, 2 and 4 and the parity byte have an even number. **Byte 3** has **5** ones, which is odd, so the error is in byte 3.

**Step 2, columns:** count the 1s in each column, including the parity byte. Every column is even except **bit 5**, which has only **1** one.

**Step 3, cross:** the error is where the odd row and odd column meet: **byte 3, bit 5**. It was received as 0, so it should be 1.

Corrected byte 3: **10111011** (now 6 ones, even).

## 5. Explain [6 marks]
*P1 style, syllabus 6.1*

> KazPharma, an online pharmacy in Mauritius, stores customer names, addresses and prescription records on its own server.

Explain how KazPharma can protect this data from (a) loss and (b) unauthorised access.

**Mark points**

- (a) Loss, max 3: regular backups / stored off-site or in the cloud / disk mirroring or RAID so a second copy exists if one disk fails / uninterruptible power supply to prevent loss during a power cut / anti-malware to prevent ransomware destroying data
- (b) Unauthorised access, max 3: user accounts with strong passwords / biometrics or two-step verification / access rights so staff only see the records they need / firewall to filter incoming traffic / encryption so stolen data cannot be understood / anti-spyware / physical security of the server room
- Answers must explain how each measure protects, not only name it

**Model answer**

**(a) Protection from loss**

- Take **regular backups** of the database and keep a copy **off-site or in the cloud**, so the records can be restored after a fire or a server failure.
- Use **disk mirroring**, so data is written to two disks at once and a copy survives if one disk fails.
- Use an **uninterruptible power supply** so the server can shut down safely in a power cut without corrupting data.

**(b) Protection from unauthorised access**

- Give each member of staff a **user account** with a strong **password** or **biometric** login, and set **access rights** so, for example, a delivery driver can see addresses but not prescriptions.
- Use a **firewall** to filter incoming network traffic and block unauthorised connections to the server.
- **Encrypt** the stored records, so if the data is stolen it **cannot be understood** without the key.
