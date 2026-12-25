## DNS: names to addresses

You type `curtin.edu.au`; your computer needs an IP address. DNS is a distributed, cached, hierarchical directory.

1. Your computer asks its **resolver** (often your router or 1.1.1.1 / 8.8.8.8).
2. If the resolver hasn't cached it, it asks a **root server**, which points to the **.au** servers, which point to **edu.au**, then to **curtin.edu.au**'s own name servers, which answer.
3. Answers are cached for their **TTL**, so most lookups are instant.

Common record types: **A** (IPv4 address), **AAAA** (IPv6), **CNAME** (alias), **MX** (mail server), **NS** (name server), **TXT** (text, used for verification).

~~~
dig curtin.edu.au
dig MX gmail.com
~~~

DNS mostly runs over **UDP port 53**: one small question, one small answer.

## HTTP: the web

A request is plain text (in HTTP/1.1):

~~~
GET /index.html HTTP/1.1
Host: example.com
~~~

The reply has a status line (`200 OK`, `301 Moved`, `404 Not Found`, `500 Internal Server Error`), headers, then the body.

- **HTTPS** is HTTP inside **TLS** on port 443: encrypted and the server proves who it is with a certificate. In Wireshark you'll see a *Client Hello* instead of a readable GET.
- HTTP is **stateless**; logins use **cookies** to remember you between requests. That's how your Bloxy site keeps you signed in.

## Check yourself

1. Which DNS record type holds an IPv4 address?
2. Why is DNS usually UDP while HTTP is TCP?
3. What does the S in HTTPS add?
