import "server-only";
/**
 * 🎓 Tutor-only teaching notes, one entry per step: what to say, what to ask, what to watch for.
 * Server-only: only ever sent to the tutor's browser.
 */
export type Note = { say: string[]; ask?: string[]; watch?: string };

export const NOTES: Record<string, Note[]> = {
  "cpu-fde": [
    { say: ["CPU = the brain that runs every program.", "Point at each part: CU (boss), ALU (calculator), registers (tiny, super-fast storage).", "Buses = the roads between the CPU and RAM."], ask: ["Where have you heard 'CPU' before? Phone, laptop, console…"] },
    { say: ["Von Neumann = stored program concept.", "Instructions (0–3) and data (4–5) sit in the SAME memory.", "The CPU fetches them one at a time."], ask: ["Why is it useful that programs live in memory? (load a different program = new job)"], watch: "Students who think the program lives inside the CPU." },
    { say: ["The PC holds the ADDRESS of the next instruction, not the instruction itself.", "It starts at 0."], ask: ["If PC = 0, which instruction runs first?"], watch: "Mixing up PC (address of next instruction) and CIR (the instruction itself)." },
    { say: ["Fetch starts: PC → MAR.", "MAR = Memory ADDRESS Register: holds the address we want."], ask: ["Before revealing: which bus carries addresses?"] },
    { say: ["Address bus: CPU → RAM (one way).", "Data bus brings LOAD 4 back into the MDR.", "MDR = Memory DATA Register."], ask: ["What do you think happens to the PC now?"], watch: "MAR = address, MDR = data. Say it twice." },
    { say: ["PC + 1, so it's ready for the next cycle.", "MDR → CIR: the CIR holds the instruction we're working on."], ask: ["Why increment now and not at the end?"] },
    { say: ["The CU decodes: works out what LOAD 4 means.", "Then it sends control signals (control bus) to make it happen."] },
    { say: ["LOAD needs DATA from memory, so we use MAR/MDR again.", "12 lands in the ACC (accumulator).", "Notice: data came from the SAME memory as instructions = von Neumann."], ask: ["Which register holds the result?"] },
    { say: ["The cycle repeats for every instruction.", "Quick version: PC → MAR → address bus → RAM → data bus → MDR → CIR, PC + 1."], ask: ["Get them to say the fetch steps out loud before the ordering task."] },
    { say: ["Decode: ADD 5 = add the data at address 5.", "30 is fetched into the MDR."], ask: ["Which part does the actual adding?"] },
    { say: ["ALU = Arithmetic Logic Unit: maths AND logic (comparisons, AND/OR).", "Result goes back into the ACC: 42."] },
    { say: ["STORE writes TO memory: data travels CPU → RAM on the data bus.", "Data bus = two-way. Address bus = one-way. Control bus = two-way (signals like read/write)."], ask: ["Which bus would carry the 'write' signal? (control)"] },
    { say: ["Exam favourites: clock speed, cores, cache.", "Clock speed = cycles per second (GHz).", "More cores = more instructions in parallel (if the software supports it).", "Bigger cache = fewer slow trips to RAM."], ask: ["Which would you upgrade for gaming and why?"], watch: "'More RAM makes the CPU faster': not one of the three CPU factors." },
  ],
  "software-layers": [
    { say: ["Hardware = the parts you can touch. Software = the programs.", "Point at the stack bottom to top: hardware → firmware → OS → apps."], ask: ["What happens to the apps if there's no OS?"] },
    { say: ["System software looks after the computer (OS + utilities).", "Application software does a job for the USER."], ask: ["Is a web browser system or application? (application)"], watch: "Utilities (anti-virus, backup) are SYSTEM software, not applications." },
    { say: ["OS jobs: memory, files, peripherals/drivers, multitasking, security, interrupts, user interface.", "Exam: name the function AND say what it does."], ask: ["How does the OS let you run music and a game at once? (multitasking)"] },
    { say: ["Firmware = the bootloader in ROM: it runs first and loads the OS into RAM.", "Why ROM? It's non-volatile, so it survives power off."], ask: ["Why can't the OS start itself?"] },
    { say: ["Interrupt = a signal asking the CPU for attention.", "Hardware: key press, mouse, printer out of paper. Software: divide by zero, memory clash."], watch: "Students giving two hardware examples when asked for one of each." },
    { say: ["The CPU checks for interrupts at the end of EACH FDE cycle.", "Save state → ISR → restore. Show the stack box lighting up."], ask: ["Why save the registers first? (so Program A carries on exactly where it stopped)"] },
    { say: ["High-level: English-like, portable, easy to debug.", "Assembly: mnemonics, direct hardware control, efficient; needs an assembler."], ask: ["Which one would a games console's sound chip be programmed in?"] },
    { say: ["Compiler: WHOLE program → executable; errors listed at the end.", "Good for releasing: no source code given away, no translator needed, runs fast."] },
    { say: ["Interpreter: line by line, stops at the first error, no executable.", "Good while developing and testing."], ask: ["Compiler or interpreter to SELL the game? Why?"], watch: "'Interpreter is faster' is wrong: compiled programs run faster." },
    { say: ["IDE features: editor, translator, run-time environment, error diagnostics, auto-completion, auto-correction, prettyprint.", "Exam: name the feature + how it helps."] },
  ],
  "network-packets": [
    { say: ["Files are split into packets: smaller pieces, sent separately.", "Why? If one goes missing, only that piece is resent."] },
    { say: ["Header = the envelope (from, to, packet number). Payload = the letter. Trailer = end marker + error check."], ask: ["Which part would a router read? (header)"] },
    { say: ["Watch the packets: they take different routes.", "Routers pick the best route for each packet at that moment."], ask: ["What happens if a router breaks? (packets go around it)"] },
    { say: ["They can arrive out of order: the packet NUMBER in the header sorts them.", "Missing packets are requested again."] },
    { say: ["Serial: one wire, one bit at a time, long distance (USB).", "Parallel: many wires, fast, short distance only, because of skew."], watch: "'Parallel is better' without saying short distances." },
    { say: ["Simplex = one way (TV, printer). Half-duplex = walkie-talkie. Full-duplex = phone call."], ask: ["What's a video call? (full-duplex)"] },
    { say: ["Count the 1s INCLUDING the parity bit.", "Even parity: the count must be even. Here: five 1s → error."], watch: "Students forgetting to count the parity bit itself." },
    { say: ["ARQ = acknowledgement + timeout + resend.", "Parity can't tell WHICH bit flipped, and misses two flipped bits."] },
    { say: ["Checksum: a calculated value compared at both ends.", "Echo: data sent back and compared. Check digit: for typed/scanned data (barcodes, ISBN)."] },
    { say: ["Plaintext → ciphertext. Interceptors can't read it.", "Symmetric: one shared key (the problem: sharing it safely). Asymmetric: public key locks, private key unlocks."], ask: ["Why can everyone have your public key safely?"] },
  ],
  "web-journey": [
    { say: ["Internet = hardware network. WWW = web pages on it.", "Email and games use the internet but aren't the WWW."] },
    { say: ["URL = protocol + domain name + path/file."], ask: ["What does .mu tell you? (country: Mauritius)"] },
    { say: ["Computers use IP addresses. DNS turns names into IPs.", "If one DNS server doesn't know, it asks another."] },
    { say: ["Full journey: URL → DNS → IP → request → HTML → render.", "Get them to say it out loud before the ordering task."] },
    { say: ["HTTPS = HTTP + SSL/TLS encryption. Look for the padlock.", "Never enter passwords on plain HTTP."] },
    { say: ["Cookies: small text files the site stores in your browser.", "Session = deleted when the browser closes. Persistent = stays (remember me, preferences, tracking)."] },
    { say: ["Phishing = fake EMAIL + link. Read the red clue tags out loud.", "Golden rule: a real company never asks for your password or PIN."] },
    { say: ["Pharming = redirected to a fake site even when you type the CORRECT address.", "Defence: check the padlock and certificate, anti-malware, trusted DNS."] },
    { say: ["DDoS = a botnet floods the server, so real users can't get in.", "It doesn't steal data: it denies service."] },
    { say: ["Firewall filters traffic against rules. Anti-malware scans files.", "Exam: match the defence to the threat (e.g. brute force → strong passwords + account lockout + 2-step)."] },
  ],
  "control-lab": [
    { say: ["Control system = sensor → microprocessor → actuator.", "Real examples: greenhouses, street lights, alarms, washing machines, traffic lights."], ask: ["Name a control system at home."] },
    { say: ["Sensors only MEASURE: they never decide or act.", "List types: temperature, light, infrared/motion, pressure, moisture, gas, pH, sound."], watch: "'Heat sensor' should be 'temperature sensor' in exams." },
    { say: ["Real world = analogue. Computers = digital.", "ADC converts the sensor's analogue signal into binary."], ask: ["What would convert digital back to analogue? (DAC, e.g. for a motor)"] },
    { say: ["The microprocessor stores a PRESET value and compares readings against it.", "Reading < preset → heater ON."], ask: ["What if the reading is exactly 22?"] },
    { say: ["Actuator = output device that causes physical movement or action.", "Heater, motor, pump, valve, light, siren, buzzer."], watch: "Students calling the microprocessor or sensor an actuator." },
    { say: ["Feedback: the heater changes the temperature, which changes the next reading.", "It repeats continuously.", "Drag the slider up and down: show the heater switching at 22 °C."], ask: ["Why does it need to loop forever?"] },
    { say: ["Same pattern, different sensor + actuator.", "Slide the light level down: the lamp switches on below 30%."], ask: ["Why not just use a timer? (sunset changes; cloudy days)"] },
    { say: ["Infrared/motion sensor + siren.", "Slide the movement level: the siren triggers above 3."], ask: ["What else could the microprocessor do? (send a text, switch on lights)"] },
    { say: ["Monitoring = measure + record/display only.", "Control = measure + ACT using actuators.", "Exam: name the sensor, describe the comparison with a preset, name the actuator, mention it repeats continuously."] },
  ],
};
