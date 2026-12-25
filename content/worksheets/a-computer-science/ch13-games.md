# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 13: Data representation**

## Point Slider
**Idea:** A floating-point number is a binary point riding on a mantissa track, and the exponent is a lever that slides it.

**How it plays:** Students see a mantissa and exponent. They drag the binary point left or right the right number of places, then type the denary value. In 'normalise' mode the point is stuck and they must shift the bits while the exponent counter updates, scoring only when the pattern starts 0.1 or 1.0 with the same value.

**Teaches:** 13.3

## Hash Hotel
**Idea:** Guests (records) check into numbered rooms decided by a MOD hash, and collisions must be handled live.

**How it plays:** Booking numbers drop in one at a time. Students type the room the hash gives. If the room is taken they choose linear probing or the overflow wing and place the guest. Later rounds ask them to find a guest using the fewest room checks, showing why collisions slow searching.

**Teaches:** 13.2
