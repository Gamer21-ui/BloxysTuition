# Quick notes
**A Level Computer Science (9618) · Chapter 17: Security**

## Must-know definitions

- **Symmetric encryption**: the same secret key encrypts and decrypts. Fast, but the key must be shared safely (**key distribution problem**).
- **Asymmetric encryption**: a mathematically linked **public key** and **private key**. What one key encrypts, only the other can decrypt.
- **Confidentiality**: encrypt with the **receiver's public key**, so only the receiver's private key can decrypt.
- **Digital signature**: a **message digest** (hash) of the message, encrypted with the **sender's private key**. Proves who sent it (authentication) and that it was not changed (integrity).
- **Digital certificate**: an electronic document from a **Certificate Authority (CA)** that links a public key to its owner. Contains: owner's name, owner's **public key**, CA's name, serial number, validity dates, and the **CA's digital signature**.
- **SSL/TLS**: protocols that give secure communication between client and server (encryption + authentication). TLS replaced SSL.
- **Quantum cryptography**: uses properties of photons (for example polarisation) to share a key; eavesdropping changes the photons, so it is detected.

## Common mistakes

- "The message is encrypted with the private key to keep it secret." No: anyone with the public key could read it. Secrecy uses the **receiver's public** key.
- Saying the whole message is encrypted to make a signature. Only the **digest** is encrypted.
- Forgetting that the receiver **recalculates** the digest and **compares** the two.

## Exam technique

- Name the owner of every key: "the **sender's private** key", never just "the private key". One mark per correct step, in order.
- TLS: client hello, server sends certificate, client checks it with the CA, session key agreed, symmetric encryption from then on.
