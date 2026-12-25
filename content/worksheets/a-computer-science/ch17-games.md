# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 17: Security**

## Key Courier
**Idea:** Every player holds a coloured padlock (public) and its matching key (private), and must choose the right lock for each job.

**How it plays:** Mission cards say 'send a secret to Ravi' or 'prove this message is from you'. Students pick whose key and which one (public or private) to lock the box or seal the digest. Wrong choices are shown being opened by the eavesdropper. Later missions combine both: sign then encrypt.

**Teaches:** 17.1

## Handshake Builder
**Idea:** The TLS handshake as a cartoon conversation between a browser and a server, with speech bubbles out of order.

**How it plays:** Students drag bubbles (client hello, certificate sent, certificate checked with CA, session key exchanged, encrypted data) into order. A fake-certificate round shows an expired or wrong-site certificate, and they must spot the step where the browser should stop.

**Teaches:** 17.1
