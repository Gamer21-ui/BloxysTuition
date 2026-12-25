# Quick notes
**A Level Computer Science (9618) · Chapter 14: Communication and internet technologies**

## Must-know definitions

- **Protocol**: a set of rules that govern how data is transmitted between devices, so devices from different makers can communicate.
- **Protocol stack**: protocols arranged in layers. Each layer does one job and only passes data to the layer directly above or below, so one layer can be changed without changing the others.
- **Application layer**: provides services to the user's software (HTTP, FTP, SMTP, POP3, IMAP).
- **Transport layer** (TCP): splits data into packets/segments, adds **port numbers** and **sequence numbers**, checks delivery and resends lost packets.
- **Internet layer** (IP): adds **source and destination IP addresses** and routes packets between networks.
- **Link layer**: moves the data across the physical network as frames, using **MAC addresses**.
- **BitTorrent**: a peer-to-peer protocol. **Tracker** = server that keeps a list of peers in the **swarm**. **Seed** = peer with the whole file. **Leech** = peer downloading (or downloading more than it uploads).

## Common mistakes

- Saying SMTP downloads email. SMTP **sends/pushes** mail to a server; POP3 and IMAP **retrieve** it. IMAP keeps mail on the server and syncs devices; POP3 normally downloads and deletes.
- Mixing up IP addresses (Internet layer) and MAC addresses (Link layer).
- Saying circuit switching "sends packets on one route". Circuit switching does not use packets: a **dedicated path** is reserved for the whole call.

## Exam technique

- For "describe how data is sent", go down the stack on the sender (Application to Link), across the network, then up the stack on the receiver. One mark per layer job.
- Compare questions: name the method that suits the use and give the reason tied to that use (real-time needs constant delay; files need efficient, robust delivery).
