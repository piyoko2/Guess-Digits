# Guess Digits

A four-digit number guessing game built with Flutter.

## How to Play

The computer picks a four-digit number (no repeated digits, no leading zero). You have 8 guesses to figure it out.

After each guess, you get:
- **Hits** — digits in the correct position
- **Misses** — correct digits, wrong position

Use the built-in tools to track your progress:
- **Checkboxes** (left) — mark which digits can be in which position
- **Strategy panel** (center) — your guesses with totals (hits + misses)
- **Notepad** — scratch space for working theories
- **Position tracker** — candidates per position, with auto-red for eliminated digits
- **Generate** — list all combinations from your top row candidates
- **Fill** — auto-populate the position tracker from your checkboxes

## Building

### Linux
```bash
flutter build linux --release   
