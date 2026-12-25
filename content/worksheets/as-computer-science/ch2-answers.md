# Answer scheme
**AS Level Computer Science (9618) · Chapter 2: Communication**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [2 marks]
*P1 style, syllabus 2.1*

Explain the difference between the internet and the World Wide Web (WWW).

**Mark points**

- 1 mark: the internet is the global network of interconnected networks / the hardware and infrastructure
- 1 mark: the WWW is the collection of web pages/websites/resources accessed using the internet (via HTTP/browsers)

**Model answer**

- The **internet** is the global **network of interconnected networks**: the physical infrastructure (cables, routers) that carries data.
- The **WWW** is a **collection of web pages and resources** that are accessed **using the internet**, through a web browser and HTTP(S).

## 2. Explain [4 marks]
*P1 style, syllabus 2.1*

> Ravi runs a gaming cafe in Rose-Hill. His 12 computers are connected by cables to a switch in a star topology. A router connects the cafe network to the internet.

Explain the role of the switch and the role of the router in Ravi's network.

**Mark points**

- Switch, max 2: connects the devices in the LAN / receives a frame and reads the destination MAC address / sends the frame only to the device it is meant for (not to all devices)
- Router, max 2: connects the cafe LAN to another network (the internet / ISP) / reads the destination IP address of a packet / forwards packets towards their destination by the best route / can assign private IP addresses / NAT

**Model answer**

**Switch**

- Connects the 12 computers together in the **LAN** (the centre of the star).
- Reads the **destination MAC address** of each frame and sends it **only to the computer it is meant for**, not to every computer.

**Router**

- Connects the cafe's LAN to **another network**, the internet, through the ISP.
- Reads the **destination IP address** of each packet and **forwards** it towards its destination.

## 3. Describe [4 marks]
*P1 style, syllabus 2.1*

Describe how CSMA/CD is used to manage the sending of data on a shared Ethernet network.

**Mark points**

- 1 mark: a device listens to check whether the medium/channel is idle (carrier sense) before transmitting
- 1 mark: if it is idle the device starts transmitting (if busy it waits)
- 1 mark: it keeps listening while transmitting to detect a collision
- 1 mark: if a collision is detected, transmission stops and a jam signal is sent
- 1 mark: each device waits a random time before trying again
- Max 4

**Model answer**

1. The device **listens** to the shared medium to check whether it is **idle** (carrier sense). If it is busy, it waits.
2. When the medium is idle, the device **starts transmitting**.
3. It **keeps listening** while transmitting so it can **detect a collision** (two devices sending at once).
4. If a collision is detected, it **stops** and sends a **jam signal** so all devices know.
5. Each device waits a **random time** before trying again, so they are unlikely to collide a second time.

## 4. Describe [4 marks]
*P1 style, syllabus 2.1*

> A customer in Ravi's cafe types the URL of a game shop website into a web browser.

Describe how the Domain Name Service (DNS) is used to display the web page.

**Mark points**

- 1 mark: the browser sends the domain name (from the URL) to a DNS server
- 1 mark: the DNS server looks up the domain name in its records/cache to find the matching IP address
- 1 mark: if not found it passes the request to another (higher level) DNS server
- 1 mark: the IP address is returned to the browser
- 1 mark: the browser sends a request to the web server at that IP address, which returns the web page
- Max 4

**Model answer**

1. The browser takes the **domain name** from the URL and sends it to a **DNS server**.
2. The DNS server searches its records/cache for the **matching IP address**.
3. If it does not have it, the request is passed on to **another DNS server** higher up the hierarchy until the address is found.
4. The **IP address is returned** to the browser.
5. The browser sends a request to the **web server at that IP address**, which sends back the web page to be displayed.

## 5. Explain [6 marks]
*P1 style, syllabus 2.1*

> Ravi wants to show football matches on a big screen as they happen, and also let customers watch old matches from an online library.

(a) State the type of streaming used for each of Ravi's two uses. [2]
(b) Explain how bit streaming and buffering allow the video to play smoothly, and what happens if the network connection is slow. [4]

**Mark points**

- (a) 1 mark: live matches = real-time streaming
- (a) 1 mark: old matches from a library = on-demand streaming
- (b) 1 mark: video is sent as a continuous stream of bits and played as it arrives (no need to download the whole file)
- (b) 1 mark: incoming data is stored in a buffer before it is played
- (b) 1 mark: playback starts when enough data is in the buffer, and data is taken from the buffer while more arrives
- (b) 1 mark: the bit rate of the video must be less than or equal to the available bandwidth
- (b) 1 mark: if the connection is slow the buffer empties faster than it fills, so playback pauses/buffers / quality is lowered
- (b) Max 4

**Model answer**

**(a)**

- Live matches: **real-time** streaming.
- Old matches: **on-demand** streaming.

**(b)**

- The video is sent as a **continuous stream of bits** and played **as it arrives**, so Ravi does not wait for the whole file to download.
- Arriving data is first stored in a **buffer**. Playback only starts once the buffer holds enough data, and the player then reads from the buffer while new data keeps filling it.
- This works smoothly only if the **bandwidth** is at least the **bit rate** of the video.
- If the connection is slow, the buffer **empties faster than it fills**, so the video **pauses** to refill, or the service switches to a lower quality (lower bit rate) stream.
