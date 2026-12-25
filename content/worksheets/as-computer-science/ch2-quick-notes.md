# Quick notes
**AS Level Computer Science (9618) · Chapter 2: Communication**

**Must-know definitions**

- **Bit streaming**: data is sent as a continuous sequence of bits and played as it arrives, without downloading the whole file first.
- **Real-time streaming**: an event is encoded and sent live as it happens. **On-demand streaming**: a stored file is streamed whenever the user asks for it.
- **Buffer**: memory that temporarily stores data so playback continues smoothly while new data arrives.
- **Thin client**: relies on the server for processing and storage. **Thick client**: does much of its own processing and storage.
- **Private IPv4 ranges**: 10.x.x.x, 172.16.x.x to 172.31.x.x, 192.168.x.x. These are not routed on the internet.

**Common mistakes**

- Saying a switch "sends data to all devices". That is a hub. A switch sends a frame only to the device with the matching MAC address.
- Mixing up router and modem: a router forwards packets between networks using IP addresses; a modem converts between digital and analogue signals.
- Writing that IPv6 has "more numbers". Say: 128-bit addresses, so far more unique addresses.

**Exam technique**

- For "describe" questions on CSMA/CD or DNS, give the steps **in order**, one mark per step.
- Streaming answers score with: bit rate vs bandwidth, buffer fills before playback starts, playback pauses if the buffer empties.
- Always link a topology choice to the scenario (cost, reliability, a single point of failure).
