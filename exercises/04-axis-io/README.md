# Exercise 04 - Universal axis I/O: bit and word access (Điều khiển ngõ vào/ra đa năng trên trục)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 1 / 4

## Goal

Write and read the universal output bits of axis 0 and read its universal inputs, both bit-wise and as a word.

## Acceptance criteria

- `AxmSignalWriteOutput(0, 0x05)` makes `AxmSignalReadOutput` return 0x05.
- Bits are switched individually with `AxmSignalWriteOutputBit` and verified with `AxmSignalReadOutputBit`.
- Input bit 0 is read with `AxmSignalReadInputBit` and the whole word with `AxmSignalReadInput`.
- The program prints a two-row table (outputs, inputs) with bits 0-3.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmSignalWriteOutput` | AXM p. 361 |
| `AxmSignalReadOutput` | AXM p. 364 |
| `AxmSignalWriteOutputBit` | AXM p. 366 |
| `AxmSignalReadOutputBit` | AXM p. 369 |
| `AxmSignalReadInput` | AXM p. 371 |
| `AxmSignalReadInputBit` | AXM p. 374 |

## Hints

- Toggle input bits with the DI buttons of the I/O card in the Simulator tab while the program waits.
- Bit numbers start at 0; the word value is the sum of the bit weights.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
