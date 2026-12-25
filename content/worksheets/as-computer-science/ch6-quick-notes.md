# Quick notes
**AS Level Computer Science (9618) · Chapter 6: Security, privacy and data integrity**

**Must-know definitions**

- **Phishing**: a legitimate-looking email or message that tricks the user into clicking a link or giving personal details.
- **Pharming**: malicious code installed on the computer or DNS server **redirects** the user to a fake website, even when they type the correct URL.
- **Checksum**: a value is calculated from a block of data and sent with it. The receiver **recalculates** it; if the two values differ, an error has occurred.
- **Check digit**: an extra digit **calculated from the other digits** (e.g. in an ISBN or barcode) and checked when the number is entered.
- **Parity block**: a parity bit for each byte and a parity byte for each column, so the row and column that are wrong locate the **exact bit** in error.

**Common mistakes**

- Saying validation makes data "correct". It only makes data **reasonable**. A valid date of birth can still be the wrong one.
- Saying a single parity bit finds all errors. If **two bits** change, the parity is still correct and the error is missed.
- Writing "firewall stops viruses". A firewall filters **network traffic**; anti-virus software detects and removes viruses.

**Exam technique**

- Threat questions: **name the threat + what it does + a specific counter-measure**.
- Parity block questions: count 1s across each row and down each column, then circle the crossing point.
- Name the exact validation check (range, format, length, presence, existence, type, check digit) and apply it to the field.
