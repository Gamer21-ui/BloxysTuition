# Answer scheme
**A Level Computer Science (9618) · Chapter 17: Security**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [4 marks]
*P3 style, syllabus 17.1*

> Nadia, in Rose-Hill, wants to send her exam board registration form to Bloxy's College so that only the college can read it. Both use asymmetric encryption.

Explain how asymmetric encryption makes sure that only Bloxy's College can read Nadia's form.

**Mark points**

- 1 mark: the college has a public key and a private key (key pair)
- 1 mark: the college's public key is shared / Nadia obtains the college's public key
- 1 mark: Nadia encrypts the form with the college's public key
- 1 mark: only the college's private key can decrypt it
- 1 mark: the private key is never shared, so anyone intercepting the form cannot decrypt it
- Max 4. Key owner must be stated

**Model answer**

Bloxy's College has a **key pair**: a **public key** it gives to anyone and a **private key** it keeps secret. Nadia gets the **college's public key** and uses it to **encrypt** the form. Data encrypted with the college's public key can **only be decrypted with the college's private key**. Because the private key is never shared, anyone who intercepts the ciphertext cannot read it.

## 2. Describe [6 marks]
*P3 style, syllabus 17.1*

> Chaumière Law Chambers emails a contract to a client. The client must be sure the contract really came from the law firm and has not been altered on the way.

Describe how a digital signature is created by the law firm and checked by the client.

**Mark points**

- Creating, 1 mark: the contract is put through a hashing algorithm to produce a message digest
- 1 mark: the digest is encrypted with the law firm's private key to form the digital signature
- 1 mark: the contract and signature (and the firm's digital certificate / public key) are sent to the client
- Checking, 1 mark: the client decrypts the signature with the law firm's public key to get the original digest
- 1 mark: the client hashes the received contract with the same algorithm to make a new digest
- 1 mark: the two digests are compared; if they match, the contract is from the firm and unchanged
- Max 6

**Model answer**

**Creating the signature (law firm)**

1. The contract is put through a **hashing algorithm**, giving a short **message digest**.
2. The digest is **encrypted with the law firm's private key**. This encrypted digest is the **digital signature**.
3. The contract is sent with the signature (and the firm's digital certificate holding its public key).

**Checking the signature (client)**

4. The client **decrypts the signature with the law firm's public key**, recovering the original digest. This works only if the firm's private key made it, so it proves **who sent it**.
5. The client **hashes the received contract** with the same algorithm, making a new digest.
6. The client **compares** the two digests. If they are the same, the contract **has not been altered**; if they differ, it was changed or did not come from the firm.

## 3. Explain [4 marks]
*P3 style, syllabus 17.1*

> TropikPay, an online payment company, needs a digital certificate for its website.

(a) Explain how TropikPay obtains a digital certificate. [2]
(b) State two items of data held in the digital certificate. [2]

**Mark points**

- (a) 1 mark: TropikPay sends its public key and proof of identity to a Certificate Authority (CA)
- 1 mark: the CA checks the identity and then issues the certificate, signed with the CA's private key
- (b) 1 mark each, max 2: owner's name/organisation; owner's public key; name of the CA; serial number; validity / expiry date; CA's digital signature; hashing/signing algorithm used
- Do not accept 'private key'

**Model answer**

**(a)** TropikPay sends its **public key** and **proof of its identity** to a **Certificate Authority**. The CA **verifies** that TropikPay is who it claims to be, then creates the certificate and **signs it with the CA's own private key**, so browsers can check it is genuine.

**(b)** Any two of: TropikPay's **public key**; the **organisation's name**; the **CA's name**; the **validity (expiry) dates**; the **serial number**; the **CA's digital signature**.

## 4. Describe [5 marks]
*P3 style, syllabus 17.1*

Describe how TLS is used to set up a secure connection when a browser connects to a shopping website using HTTPS.

**Mark points**

- 1 mark: browser (client) contacts the server and requests a secure connection, sending the encryption methods/versions it supports
- 1 mark: server replies with the chosen method and its digital certificate (containing its public key)
- 1 mark: browser checks the certificate is valid and issued by a trusted CA
- 1 mark: a symmetric session key is generated and exchanged securely using asymmetric encryption (e.g. encrypted with the server's public key)
- 1 mark: all further data is encrypted and decrypted with the session key (symmetric), because it is faster
- Max 5

**Model answer**

1. The browser sends a request to the server for a secure connection, listing the **TLS versions and encryption methods** it supports.
2. The server chooses a method and sends its **digital certificate**, which contains the server's **public key**.
3. The browser **checks the certificate**: that it is in date, for this website, and signed by a **trusted Certificate Authority**.
4. A **session key** is created and shared securely using **asymmetric encryption** (for example the browser encrypts it with the server's public key, so only the server can decrypt it).
5. From then on all data is encrypted with the **symmetric session key**, because symmetric encryption is much faster for large amounts of data.

## 5. Explain [3 marks]
*P3 style, syllabus 17.1*

Explain how quantum cryptography can detect an eavesdropper, and give one drawback of using it.

**Mark points**

- 1 mark: the key is sent as photons whose polarisation represents the bits
- 1 mark: measuring (observing) a photon changes its state, so an eavesdropper introduces errors that the sender and receiver can detect by comparing part of the key
- 1 mark, drawback: needs specialist, expensive equipment / limited distance (fibre or line of sight) / photons can be lost or changed by noise

**Model answer**

The key is sent as a stream of **photons**, with each bit stored in the photon's **polarisation**. Measuring a photon **disturbs its state**, so if an eavesdropper reads the photons, errors appear. The sender and receiver compare part of the key, and a high error rate shows that someone was listening, so the key is thrown away.

Drawback: it needs **specialist, expensive hardware** and only works over **limited distances**.
