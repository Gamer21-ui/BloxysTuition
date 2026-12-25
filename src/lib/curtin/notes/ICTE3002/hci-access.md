**Accessibility** means people with disabilities can use the product: blind and low-vision users, deaf users, people with motor or cognitive disabilities, and anyone in a hard situation (bright sunlight, one hand on a bus).

## WCAG

The **Web Content Accessibility Guidelines** are organised under four principles, **POUR**:

- **Perceivable**: text alternatives for images, captions, enough contrast.
- **Operable**: everything works with a keyboard, no time traps, nothing that flashes dangerously.
- **Understandable**: readable text, predictable behaviour, helpful errors.
- **Robust**: works with assistive technology like screen readers.

Levels: **A** (minimum), **AA** (the usual legal and industry target), **AAA** (strictest).

## Contrast

Contrast ratio goes from 1:1 (no contrast) to 21:1 (black on white).

| | AA | AAA |
|---|---|---|
| Normal text | 4.5:1 | 7:1 |
| Large text (about 18pt, or 14pt bold) | 3:1 | 4.5:1 |

Check colours in the browser's developer tools (the colour picker shows the ratio).

## Quick wins

- Every image has meaningful `alt` text (or empty `alt=""` if it's decoration).
- Buttons are real `<button>` elements with labels, not clickable `<div>`s.
- Visible focus outlines for keyboard users.
- Don't use colour alone to show meaning (add an icon or text: "correct" in green *and* a tick).
- Tap targets at least about 44 by 44 px on touch screens.

## Check yourself

1. What does POUR stand for?
2. What contrast does AA ask for large text?
3. Why is colour alone a bad way to show a wrong answer?
