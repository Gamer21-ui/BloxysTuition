import type { Viz } from "./types";

/** Scene for the Data transmission lesson (Topic 2). */
export type NetScene = {
  mode: "packets" | "parity" | "modes" | "crypto";
  hi?: string[];                     // packets: header payload trailer
  route?: boolean;                   // packets travel by different routes
  arrived?: boolean;                 // packets have arrived (show reassembly)
  sorted?: boolean;                  // reassembled in order
  bits?: number[];                   // parity: the 8 bits (left one = parity bit)
  parity?: "even" | "odd";
  flip?: number;                     // index of a flipped bit (shown after the reveal)
  arq?: boolean;                     // show the acknowledgement / timeout / resend
  tx?: "serial" | "parallel";
  dir?: "simplex" | "half" | "full";
  crypto?: "symmetric" | "asymmetric";
};

export const NETWORK_VIZ: Viz<NetScene> = {
  id: "network-packets",
  course: "o-computer-science",
  chapter: "2",
  title: "Data Transmission: Packets, Errors & Encryption",
  emoji: "📦",
  blurb: "Split a photo into packets, send them across the network by different routes, catch a flipped bit and lock the data with encryption.",
  steps: [
    {
      title: "Data is sent in packets",
      caption: "A file isn't sent in one go. It's split into small PACKETS. Each one travels across the network on its own, then they're put back together at the other end.",
      scene: { mode: "packets" },
    },
    {
      title: "Inside a packet",
      caption: "Every packet has 3 parts: the HEADER (source and destination IP addresses, packet number), the PAYLOAD (the actual data) and the TRAILER (end-of-packet marker and an error check).",
      scene: { mode: "packets", hi: ["header", "payload", "trailer"] },
      task: { kind: "tap", prompt: "Tap the part that holds the destination IP address and the packet number.", targets: ["header", "payload", "trailer"], answer: "header" },
      why: "The header is like the envelope: who it's from, where it's going, and which number it is.",
    },
    {
      title: "Packet switching",
      caption: "Routers send each packet the best way available at that moment, so packets from the SAME file can take DIFFERENT routes. If one route is busy or broken, packets go around it.",
      scene: { mode: "packets", route: true },
      task: { kind: "choice", prompt: "Why can packets from one file take different routes?", options: ["Each router sends each packet the best way available right now", "Every packet is sent to a different receiver", "The file is too big for one cable", "The sender chooses one route per packet type"], answer: 0 },
      why: "Routers decide per packet, which avoids busy or broken routes and makes the network reliable.",
    },
    {
      title: "Back in order",
      caption: "Packets can arrive OUT OF ORDER. The receiver uses the packet number in each header to put them back in the right order. Missing packets can be requested again.",
      scene: { mode: "packets", route: true, arrived: true, sorted: true },
      task: { kind: "choice", prompt: "How does the receiver know the right order?", options: ["The packet number in each header", "The size of each packet's payload", "The time each packet was sent", "The trailer's error check"], answer: 0 },
      why: "The header holds the packet number, so the file can be rebuilt in order.",
    },
    {
      title: "Serial vs parallel",
      caption: "SERIAL sends bits one at a time down one wire: reliable over long distances (USB uses serial). PARALLEL sends several bits at once down several wires: fast, but only over short distances, because the bits drift out of step (skew).",
      scene: { mode: "modes", tx: "parallel" },
      task: { kind: "choice", prompt: "Why is parallel transmission bad over long distances?", options: ["Bits sent together arrive at different times (skew)", "It can only send one bit at a time", "It only works in one direction", "It can't carry any error checks"], answer: 0 },
      why: "Over long wires the bits that left together arrive slightly apart, so the data can be corrupted.",
    },
    {
      title: "Which direction?",
      caption: "SIMPLEX: one direction only (computer → printer). HALF-DUPLEX: both ways, one at a time (walkie-talkie). FULL-DUPLEX: both ways at the same time (phone call).",
      scene: { mode: "modes", tx: "serial", dir: "half" },
      task: { kind: "choice", prompt: "A walkie-talkie lets you talk both ways, but not at the same time. This is…", options: ["Half-duplex", "Full-duplex", "Simplex", "Parallel"], answer: 0 },
      why: "Both directions, but only one at a time = half-duplex.",
    },
    {
      title: "Parity check",
      caption: "With EVEN parity the sender adds a parity bit (on the left) so the total number of 1s is even. The receiver counts the 1s again: an odd count means a bit was flipped on the way.",
      scene: { mode: "parity", parity: "even", bits: [1, 0, 1, 1, 0, 1, 1, 0] },
      task: { kind: "choice", prompt: "Even parity is used. The byte 1 0110110 arrives. What should the receiver decide?", options: ["Error: there are five 1s (odd)", "Correct: there are five 1s", "Error: there are four 1s", "Correct: there are four 1s"], answer: 0 },
      why: "1+0+1+1+0+1+1+0 = 5. Five is odd, but even parity needs an even count, so there is an error.",
    },
    {
      title: "ARQ: ask again",
      caption: "Automatic repeat request: the receiver sends an ACKNOWLEDGEMENT when data arrives correctly. If the sender gets no acknowledgement before a TIMEOUT, it sends the data again.",
      scene: { mode: "parity", parity: "even", bits: [1, 0, 1, 1, 0, 1, 1, 0], flip: 6, arq: true },
      task: { kind: "order", prompt: "Put ARQ in order.", items: ["The sender transmits the data and starts a timer", "The receiver checks the data for errors", "The receiver sends an acknowledgement if it's correct", "No acknowledgement before the timeout: the data is resent"], answer: [0, 1, 2, 3] },
      why: "Acknowledgement + timeout = the sender knows when to send again.",
    },
    {
      title: "Other error checks",
      caption: "CHECKSUM: a value calculated from the data is sent too, and the receiver recalculates it. ECHO CHECK: the receiver sends the data back to compare. CHECK DIGIT: the last digit of a barcode or ISBN, used when data is typed or scanned.",
      scene: { mode: "parity", parity: "even", bits: [0, 1, 1, 0, 1, 0, 0, 1] },
      task: { kind: "choice", prompt: "The receiver sends the data straight back so the sender can compare it. Which check is this?", options: ["Echo check", "Checksum", "Check digit", "Parity check"], answer: 0 },
      why: "Sending the data back and comparing it with the original is an echo check.",
    },
    {
      title: "Encryption",
      caption: "Encryption scrambles plaintext into CIPHERTEXT so intercepted data can't be understood. SYMMETRIC: one shared key locks and unlocks. ASYMMETRIC: a PUBLIC key encrypts and only the matching PRIVATE key decrypts.",
      scene: { mode: "crypto", crypto: "asymmetric" },
      task: { kind: "choice", prompt: "With asymmetric encryption, which key decrypts the message?", options: ["The receiver's private key", "The receiver's public key", "The same key used to encrypt", "Any key the sender chooses"], answer: 0 },
      why: "Anyone can lock with the public key, but only the private key's owner can unlock.",
    },
  ],
};
