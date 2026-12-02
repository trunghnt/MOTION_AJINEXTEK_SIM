# Exercise 01 - Init the AXL library & query the hardware configuration (Khởi tạo thư viện AXL & truy vấn cấu hình phần cứng)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 1 / 4

## Goal

Open the library, verify that a motion module exists and print a table of every axis (board, module position, module ID). Close the library correctly.

## Acceptance criteria

- `AxlOpen` returns 0 and `AxlIsOpened()` is TRUE.
- The program prints `axes: 8` and one line per axis 0-3 with board number, module position and module ID.
- A deliberately invalid axis number (99) is reported with return code 4101 and its text from `AxlGetReturnCodeInfo`.
- `AxlClose()` is called before the program ends.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxlOpen` | AXL p. 23 |
| `AxlIsOpened` | AXL p. 28 |
| `AxlGetLibVersion` | AXL p. 36 |
| `AxmInfoIsMotionModule` | AXM p. 199 |
| `AxmInfoGetAxisCount` | AXM p. 203 |
| `AxmInfoGetAxis` | AXM p. 197 |
| `AxmInfoGetFirstAxisNo` | AXM p. 205 |
| `AxlGetReturnCodeInfo` | header only |
| `AxlClose` | AXL p. 27 |

## Hints

- Always check the return value of `AxlOpen` (0 = `AXT_RT_SUCCESS`).
- `AxmInfoIsMotionModule` writes `STATUS_EXIST` into its output argument when a motion module is present.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
