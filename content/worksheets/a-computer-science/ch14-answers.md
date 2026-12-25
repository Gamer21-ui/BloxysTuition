# Answer scheme
**A Level Computer Science (9618) · Chapter 14: Communication and internet technologies**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [3 marks]
*P3 style, syllabus 14.1*

Explain why the protocols used for communication over the internet are arranged as a layered stack.

**Mark points**

- 1 mark: each layer has one specific function / the problem is broken into smaller parts
- 1 mark: a layer only communicates with the layer directly above and below it
- 1 mark: one layer can be changed or replaced without changing the other layers
- 1 mark: allows hardware and software from different manufacturers to work together / standardisation
- Max 3

**Model answer**

Each layer has **one specific job**, so a complicated communication problem is split into smaller parts. A layer only passes data to the layer **directly above or below** it, so a protocol in one layer can be **changed or replaced without affecting the other layers** (for example changing from wired Ethernet to Wi-Fi at the Link layer does not change HTTP). This also lets hardware and software from **different manufacturers** work together because each follows the standard for its layer.

## 2. Describe [6 marks]
*P3 style, syllabus 14.1*

> Anjali, in Curepipe, opens the website of DodoCraft, a Mauritian online shop. Her browser sends a request to the DodoCraft web server using the TCP/IP protocol suite.

Describe the role of each layer of the TCP/IP stack as Anjali's request is sent from her computer and received by the web server.

**Mark points**

- Application, 1 mark: browser creates an HTTP/HTTPS request for the web page
- Transport, 1 mark: TCP splits the data into packets/segments and adds sequence numbers and port numbers
- 1 mark: TCP checks delivery using acknowledgements and resends lost packets
- Internet, 1 mark: IP adds source and destination IP addresses to each packet
- 1 mark: packets are routed across networks by routers, possibly by different routes
- Link, 1 mark: data is put into frames with MAC addresses and transmitted over the physical medium
- Receiver, 1 mark: the server passes data up the layers in reverse, TCP reorders packets using sequence numbers and the HTTP request goes to the web server software
- Max 6

**Model answer**

**Sender (Anjali's computer), going down the stack:**

1. **Application layer**: the browser forms an **HTTPS request** for the DodoCraft page.
2. **Transport layer**: **TCP** splits the request into packets, adds **sequence numbers** (so they can be put back in order) and **port numbers** (so the right application gets them). It will wait for **acknowledgements** and resend any lost packet.
3. **Internet layer**: **IP** adds the **source and destination IP addresses**. Routers use the destination address to forward each packet, and packets may take different routes.
4. **Link layer**: each packet is put into a **frame** with **MAC addresses** and sent over the physical connection (Wi-Fi, cable).

**Receiver (DodoCraft server), going up the stack:** the Link layer receives the frames, IP checks the address, TCP **reassembles** the packets in sequence order and acknowledges them, and the Application layer passes the complete HTTP request to the web server software.

## 3. Explain [4 marks]
*P3 style, syllabus 14.1*

> A university club in Réduit shares a large open-source game installer with its members using the BitTorrent protocol.

Explain how BitTorrent allows a member to download the installer. Use the terms tracker, swarm and seed in your answer.

**Mark points**

- 1 mark: the file is split into small pieces
- 1 mark: the member's client contacts a tracker, which gives a list of peers in the swarm that hold the file
- 1 mark: the client downloads different pieces from several peers at the same time
- 1 mark: a seed has the complete file and uploads pieces to others
- 1 mark: as soon as the member has pieces, they upload them to other peers / become a seed when complete
- Max 4. Must use at least two of the three terms correctly for full marks

**Model answer**

The installer is split into many small **pieces**. The member opens a torrent file and their client contacts the **tracker**, a server that keeps a list of all peers in the **swarm** (every computer sharing this file). The client then downloads **different pieces from several peers at the same time**, which spreads the load. A **seed** is a peer that already has the whole file and only uploads. While downloading, the member's computer also uploads the pieces it already has to others, and once it has every piece it can become a seed itself.

## 4. State [3 marks]
*P3 style, syllabus 14.1*

> Kevin reads his work email on his phone and his laptop. He wants the same messages, read or unread, on both devices.

(a) State the protocol used to send an email from Kevin's laptop to his mail server. [1]
(b) State which retrieval protocol Kevin should use and give a reason. [2]

**Mark points**

- (a) 1 mark: SMTP
- (b) 1 mark: IMAP
- 1 mark: messages stay on the server and are synchronised, so both devices show the same mail / state (POP3 usually downloads and deletes from the server)

**Model answer**

(a) **SMTP** (Simple Mail Transfer Protocol).

(b) **IMAP**, because it keeps the messages **on the mail server** and **synchronises** them, so his phone and laptop show the same emails and the same read/unread status. POP3 normally downloads the mail to one device and removes it from the server.

## 5. Discuss [6 marks]
*P3 style, syllabus 14.2*

> Port Louis Telecom carries two kinds of traffic: live voice calls between customers, and large file downloads from a cloud storage service.

Discuss whether circuit switching or packet switching is more suitable for each type of traffic.

**Mark points**

- Circuit switching description, 1 mark: a dedicated path is set up between the two ends for the whole call
- Voice, 1 mark: circuit switching suits voice because data arrives in order with a constant, low delay (no jitter)
- Voice drawback, 1 mark: bandwidth is reserved even during silence, wasting capacity / setup time before the call
- Packet switching description, 1 mark: data is split into packets with headers, each routed independently through routers
- Files, 1 mark: packet switching suits files because the network is shared efficiently / packets can be rerouted around faults
- Files, 1 mark: out-of-order or lost packets do not matter because they are reordered and resent before the file is used
- Max 6. Max 4 if no judgement for each traffic type

**Model answer**

**Live voice calls: circuit switching is more suitable.** A **dedicated path** is reserved between the two callers for the whole call. Every piece of the conversation follows the same path, so it arrives **in order with a constant, small delay**, which matters for real-time speech. The drawback is that the bandwidth stays reserved even when nobody is speaking, and the path must be set up before the call starts.

**File downloads: packet switching is more suitable.** The file is split into **packets**, each with a header (destination address, sequence number), and each is routed independently. Many users share the same links, so the network is used **efficiently**, and packets can be **rerouted** if a link fails. Packets may arrive out of order or be lost, but this does not matter for a file because TCP reorders them and resends missing ones before the file is used.

**Judgement:** circuit switching for the calls (timing matters most), packet switching for downloads (efficiency and reliability matter most).
