# Answer scheme
**O Level Computer Science (2210) · Chapter 2: Data transmission**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Identify / Explain [4 marks]
*P1 style, syllabus 2.1*

> A computer at Sir Seewoosagur Ramgoolam airport sends flight information to a display screen 80 metres away. Data only ever travels from the computer to the screen.

(a) Identify the direction of data transmission being used. [1]
(b) Explain why serial transmission is more suitable than parallel transmission for this connection. [3]

**Mark points**

- (a) 1 mark: simplex
- (b) 1 mark: serial sends data one bit at a time down a single wire
- (b) 1 mark: so bits arrive in the order they were sent / there is no skew
- (b) 1 mark: parallel suffers from skew over long distances such as 80 m, which corrupts data
- (b) 1 mark: serial needs fewer wires so the cable is cheaper over a long distance
- (b) Max 3

**Model answer**

**(a)** **Simplex** (one direction only).

**(b)**

- Serial sends data **one bit at a time** along a **single wire**, so the bits arrive in the same order they were sent and there is **no skew**.
- Parallel sends several bits at once on several wires. Over **80 metres** the bits arrive at slightly different times (**skew**), so the data could be corrupted.
- Serial also needs **fewer wires**, so an 80 m cable is **cheaper**.

## 2. Describe [5 marks]
*P1 style, syllabus 2.1*

> Kevin sends a large video file from his laptop in Flacq to his cousin in Mumbai over the internet. Packet switching is used.

Describe how packet switching is used to send the file.

**Mark points**

- 1 mark: the file is broken down into packets
- 1 mark: each packet has a header containing the destination (and source) IP address
- 1 mark: each packet has a packet number / sequence number
- 1 mark: each packet is sent independently / may take a different route
- 1 mark: routers decide the route for each packet / forward packets towards the destination
- 1 mark: packets may arrive out of order
- 1 mark: packets are reassembled into the correct order using the packet numbers
- 1 mark: a missing or corrupted packet is requested again
- Max 5

**Model answer**

- The video file is **broken down into packets**.
- Each packet has a **header** holding the **destination IP address**, the source IP address and a **packet number**.
- Each packet is sent **independently**, so packets can take **different routes** across the internet.
- At each **router**, the router reads the destination address and sends the packet on along the best available route.
- Packets can therefore **arrive out of order**. Kevin's cousin's computer uses the **packet numbers to reassemble** the file in the right order.
- If a packet is missing, it is **requested again** (resent).

## 3. Identify / Explain [3 marks]
*P1 style, syllabus 2.2*

> Four bytes are received. The system uses even parity.
> Byte A: 10110010
> Byte B: 01101101
> Byte C: 11100001
> Byte D: 00000110

(a) Identify the byte that has been received with an error and explain how you know. [2]
(b) State one limitation of a parity check. [1]

**Mark points**

- (a) 1 mark: Byte B
- (a) 1 mark: it has an odd number of 1s (five) but even parity needs an even number
- (b) 1 mark: if two bits (an even number of bits) are flipped the parity is still correct so the error is not detected
- (b) 1 mark: it cannot show which bit is wrong (unless a parity block is used)
- (b) Max 1

**Model answer**

Count the 1s in each byte: A = 4, B = 5, C = 4, D = 2.

**(a)** **Byte B** has an error. It has **five** 1s, an **odd** number, but the system uses **even parity**, so every byte should have an even number of 1s.

**(b)** If **two bits** are changed, the number of 1s stays even, so the error is **not detected**.

## 4. Explain [4 marks]
*P1 style, syllabus 2.2*

Explain how an automatic repeat request (ARQ) is used to make sure data is received correctly.

**Mark points**

- 1 mark: the receiver checks the data for errors (e.g. using a check such as a checksum)
- 1 mark: if correct, the receiver sends a positive acknowledgement back to the sender
- 1 mark: if an error is found, the receiver sends a negative acknowledgement / requests the data again
- 1 mark: the sender starts a timer (timeout) when it sends the data
- 1 mark: if no acknowledgement is received before the timeout, the data is sent again
- 1 mark: this repeats until a positive acknowledgement is received (or a set number of attempts)
- Max 4

**Model answer**

- When the sender sends a packet it starts a **timer** (the **timeout**).
- The receiver **checks the data for errors**.
- If the data is correct it sends a **positive acknowledgement**. If there is an error it sends a **negative acknowledgement**, asking for the data again.
- If the sender gets **no acknowledgement before the timeout**, it assumes the data was lost and **resends** it.
- This repeats until a positive acknowledgement arrives.

## 5. Explain [6 marks]
*P1 style, syllabus 2.3*

> Island Gadgets is an online shop in Mauritius. Customers type their card details into the shop's website, and the details are sent over the internet to the shop's server.

Explain how symmetric and asymmetric encryption work, and why asymmetric encryption is more suitable for sending the customers' card details.

**Mark points**

- 1 mark: encryption uses an algorithm and a key to turn plaintext into ciphertext
- 1 mark: intercepted ciphertext cannot be understood without the key
- 1 mark: symmetric encryption uses the same key to encrypt and decrypt
- 1 mark: so the key must be shared / sent, and could be intercepted
- 1 mark: asymmetric uses a matching pair of keys: a public key and a private key
- 1 mark: the shop's public key is available to anyone and is used to encrypt the card details
- 1 mark: only the shop's private key can decrypt them, and it is never sent / kept secret
- 1 mark: so even if the data and the public key are intercepted, the card details cannot be read
- Max 6

**Model answer**

- **Encryption** uses an algorithm and a **key** to turn **plaintext** into **ciphertext**. If ciphertext is intercepted it is **meaningless** without the key.
- **Symmetric**: the **same key** is used to encrypt and decrypt. The problem is that the key has to be **shared** with the shop, and if it is intercepted on the way, anyone can decrypt the card details.
- **Asymmetric**: uses a matching **pair** of keys. Island Gadgets publishes its **public key**, and the customer's browser uses it to **encrypt** the card details.
- Only Island Gadgets' **private key** can **decrypt** them, and the private key is **never sent** anywhere.
- So asymmetric is more suitable: even if a hacker intercepts the data **and** the public key, they still cannot read the card details.
