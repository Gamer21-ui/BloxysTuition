import type { Viz } from "./types";

/** Scene for "The internet and its uses" lesson (Topic 5). */
export type WebScene = {
  mode: "url" | "journey" | "threat";
  stage?: number;                    // journey: 0 typed … 5 rendered
  https?: boolean;
  cookies?: boolean;
  threat?: "phishing" | "pharming" | "ddos" | "firewall";
};

export const JOURNEY = [
  "You type the URL into the browser",
  "The browser asks a DNS server for the IP address",
  "The DNS server sends back the IP address",
  "The browser sends a request to the web server at that IP",
  "The web server sends back the page's HTML",
  "The browser renders the HTML into the page you see",
];

export const WEB_VIZ: Viz<WebScene> = {
  id: "web-journey",
  course: "o-computer-science",
  chapter: "5",
  title: "The Internet: How a Web Page Reaches You (and Who Attacks It)",
  emoji: "🌐",
  blurb: "Follow a URL through DNS to a web server and back, see what HTTPS and cookies do, then spot phishing, pharming and DDoS.",
  steps: [
    {
      title: "Internet vs World Wide Web",
      caption: "The INTERNET is the global network of connected computers: the cables, routers and hardware. The WORLD WIDE WEB is the web pages and resources you reach OVER the internet, using a browser.",
      scene: { mode: "journey", stage: 0 },
      task: { kind: "choice", prompt: "Which statement is correct?", options: ["The WWW is the web pages; the internet is the network they travel on", "The internet is the web pages; the WWW is the network", "They are two names for the same thing", "The WWW is only used for email"], answer: 0 },
      why: "Internet = infrastructure. WWW = the content (web pages) accessed over it.",
    },
    {
      title: "Reading a URL",
      caption: "A URL is a web page's text address. It has a PROTOCOL (https), a DOMAIN NAME (www.mauribank.mu) and a path to the file (/accounts/login.html).",
      scene: { mode: "url" },
      task: { kind: "tap", prompt: "Tap the DOMAIN NAME in this URL.", targets: ["protocol", "domain", "path"], answer: "domain" },
      why: "www.mauribank.mu is the domain name. https is the protocol; /accounts/login.html is the path and file name.",
    },
    {
      title: "DNS: the internet's phone book",
      caption: "Computers find each other by IP address, not by name. The browser asks a DNS server: 'What's the IP address for www.mauribank.mu?' If that DNS server doesn't know, it asks another one.",
      scene: { mode: "journey", stage: 2 },
      task: { kind: "choice", prompt: "What does the DNS do?", options: ["Finds the IP address for a domain name", "Encrypts the page sent to the browser", "Stores copies of web pages", "Displays the HTML as a web page"], answer: 0 },
      why: "DNS turns a domain name into the web server's IP address.",
    },
    {
      title: "The full journey",
      caption: "With the IP address, the browser sends a request to the web server. The server sends back the HTML, and the browser renders it into the page you see.",
      scene: { mode: "journey", stage: 5 },
      task: { kind: "order", prompt: "Put the journey in order.", items: ["The browser asks a DNS server for the IP address", "The DNS server returns the IP address", "The browser sends a request to the web server", "The web server sends back the HTML", "The browser renders the page"], answer: [0, 1, 2, 3, 4] },
      why: "Type URL → DNS → IP address → request → HTML → render.",
    },
    {
      title: "HTTP vs HTTPS",
      caption: "HTTP transfers web pages as plain text, so anyone intercepting it can read it. HTTPS adds SSL/TLS ENCRYPTION, shown by the padlock. Never type a password on a plain HTTP page.",
      scene: { mode: "journey", stage: 4, https: true },
      task: { kind: "choice", prompt: "What makes HTTPS more secure than HTTP?", options: ["Data is encrypted with SSL/TLS", "Pages load faster than HTTP", "It hides the website's domain name", "It blocks all adverts on the page"], answer: 0 },
      why: "The S = secure: SSL/TLS encrypts data between the browser and the server.",
    },
    {
      title: "Cookies",
      caption: "A cookie is a small text file the website stores in your browser. SESSION cookies are deleted when the browser closes (e.g. your basket). PERSISTENT cookies stay until they expire (e.g. 'remember me', your preferences).",
      scene: { mode: "journey", stage: 5, https: true, cookies: true },
      task: { kind: "choice", prompt: "A site remembers your login the next day. Which cookie does this?", options: ["A persistent cookie", "A session cookie", "A DNS cookie", "A firewall cookie"], answer: 0 },
      why: "It survives the browser closing, so it's persistent.",
    },
    {
      title: "Phishing",
      caption: "PHISHING: a fake email or message that looks real and tricks you into clicking a link and typing personal details. Clues: urgency, spelling mistakes, a strange sender domain, a request for passwords or PINs.",
      scene: { mode: "threat", threat: "phishing" },
      task: { kind: "choice", prompt: "Which is the strongest sign this email is phishing?", options: ["It asks you to log in through a link because your account 'will close'", "It comes from your bank's official domain", "It tells you to open the bank's app as usual", "It has no links and no attachments"], answer: 0 },
      why: "Urgency + a login link is the classic phishing pattern.",
    },
    {
      title: "Pharming",
      caption: "PHARMING: malicious code (or a poisoned DNS entry) sends you to a FAKE website even when you type the CORRECT address. You don't have to click anything.",
      scene: { mode: "threat", threat: "pharming" },
      task: { kind: "choice", prompt: "What's the key difference between phishing and pharming?", options: ["Pharming redirects you even if you type the correct address", "Pharming always arrives as an email attachment", "Phishing changes the DNS server's records", "Phishing can only happen on mobile phones"], answer: 0 },
      why: "Phishing needs you to click a link; pharming redirects you behind the scenes.",
    },
    {
      title: "DDoS attack",
      caption: "A DDoS (distributed denial of service) attack uses MANY infected computers (a botnet) to flood a web server with requests, so it slows down or crashes and real users can't get in.",
      scene: { mode: "threat", threat: "ddos" },
      task: { kind: "choice", prompt: "What is the main effect of a DDoS attack?", options: ["Real users can't access the website", "The user's files are encrypted", "The user's passwords are guessed", "The website's domain name is changed"], answer: 0 },
      why: "The server is overwhelmed, so legitimate users are denied service.",
    },
    {
      title: "Defences",
      caption: "A FIREWALL checks traffic in and out against rules and blocks what isn't allowed. Also: anti-malware, strong passwords + two-step verification, automatic updates, access levels, a proxy server, and checking URLs before clicking.",
      scene: { mode: "threat", threat: "firewall" },
      task: { kind: "choice", prompt: "What does a firewall do?", options: ["Blocks traffic that breaks its rules", "Deletes viruses inside files", "Encrypts every web page you visit", "Backs up all of your files"], answer: 0 },
      why: "Firewalls filter network traffic. Anti-malware is what scans and removes viruses.",
    },
  ],
};
