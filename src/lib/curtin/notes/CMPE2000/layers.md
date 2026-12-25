Networks are built in **layers**. Each layer does one job and relies on the layer below, so you can change Wi-Fi to Ethernet without changing your web browser.

## OSI (7 layers) and TCP/IP (4 or 5 layers)

| # | OSI | TCP/IP | Unit of data | Example |
|---|---|---|---|---|
| 7 | Application | Application | message | HTTP, DNS, SMTP |
| 6 | Presentation | (Application) | | encryption, encoding |
| 5 | Session | (Application) | | session setup |
| 4 | Transport | Transport | segment (TCP) / datagram (UDP) | TCP, UDP, ports |
| 3 | Network | Internet | packet | IP, routers |
| 2 | Data link | Link | frame | Ethernet, Wi-Fi, MAC addresses, switches |
| 1 | Physical | (Link) | bits | cables, radio, voltages |

A way to remember OSI from the bottom: *Please Do Not Throw Sausage Pizza Away*.

## Encapsulation

Going down the stack, each layer wraps the data with its own **header**:

~~~
[ Ethernet | IP | TCP | HTTP request ] FCS
   L2        L3   L4     L7          L2 trailer
~~~

Each device only looks at the layers it needs: a **switch** reads the Ethernet header (layer 2), a **router** reads the IP header (layer 3), and only the two end computers read TCP and HTTP.

## Addresses at each layer

- **Port** (layer 4): which program on the computer (80 HTTP, 443 HTTPS, 53 DNS).
- **IP address** (layer 3): which computer on the internet. Stays the same end to end (apart from NAT).
- **MAC address** (layer 2): which network card on *this* link. Changes at every router hop.

## Check yourself

1. Which layer does a switch work at, and which does a router?
2. Which address changes at every hop: IP or MAC?
3. What does encapsulation add at each layer?
