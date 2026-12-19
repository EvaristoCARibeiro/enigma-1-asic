# Enigma AS1C: Enigma on a Chip

A hardware version of the WWII Enigma I cipher machine, written in SystemVerilog and taken through verification and physical layout as the final project for Digital Integrated Circuits (CSE 30342, Fall 2026).

<p align="center">
  <img src="images/layout.png" alt="Top view of the final chip layout" width="500">
</p>

## Background

<p align="center">
  <img src="images/enigma.jpg" alt="An Enigma machine at the Imperial War Museum" width="300">
  <br><em>Enigma machine at the Imperial War Museum, London.</em>
</p>

Enigma was the electromechanical cipher machine used by Germany in World War II. Pressing a key sent current through three scrambling rotors, off a reflector, and back through the rotors to light a different letter. The rotors advanced with every key press, so the same letter encrypted differently each time. Codebreakers in Poland and later at Bletchley Park famously broke it.

Our chip recreates that signal path in digital logic. It uses rotors I, II and III with reflector B, and omits the plugboard and ring settings.

## How it works

![Circuit diagram of a three-rotor Enigma](images/enigma_circuit.png)

*Diagram from [Crypto Museum](https://www.cryptomuseum.com/crypto/enigma/i/index.htm).*

- **Letters** are 5-bit numbers (A = 0 ... Z = 25).
- **Rotors** are lookup tables. The rotor's position is added to the letter before the lookup and subtracted after it (mod 26).
- **Stepping** happens before each letter is encrypted, including the real machine's "double step" of the middle rotor.
- **Reciprocity** means one operation both encrypts and decrypts: start from the same rotor positions and type the ciphertext to get the message back.

### Controls

| Signal | Direction | Purpose |
|---|---|---|
| `clk`, `rst` | in | Clock and reset (active-low, synchronous) |
| `start` | in | Leave idle |
| `x[4:0]` | in | Input letter or rotor position |
| `input_enable` | in | "Enter" button |
| `mode_up`, `mode_dn` | in | Cycle through rotor setting modes |
| `y[4:0]` | out | Output letter |
| `output_valid` | out | `y` is ready |
| `rot[1:0]` | out | Rotor being set (`01` I, `10` II, `11` III, `00` none) |

### State machine

![Hand-drawn state machine diagram](images/state_machine.png)

## Design Obstacle

A person holds a button for many clock cycles, which would send the state machine racing through its states. The chip compares each button with its value one clock earlier, so one press counts once, however long it is held.

## Verification

![Simulation waveform: typing AAAAA produces BDZGO](images/waveform.png)

*Pressing `A` five times from start position AAA gives `BDZGO`. The letter row is a label added under the simulator's numeric output.*

The testbench drives the chip the way a user would, and results are compared against known Enigma I outputs.

| Test | Start | Input | Expected |
|---|---|---|---|
| Simple Encryption | AAA | `AAAAA` | `BDZGO` |
| Double Step Encryption | ADU | `AAAA` | `EQIB` |
| Decryption | ADU | `EQIB` | `AAAA` |

It also covers invalid letters, simultaneous button presses and reset from every state.

- **FSM coverage:** 100% of states and transitions
- **Block coverage:** over 95% (97.35%)

## Physical design

The design was taken through synthesis, place and route in a TSMC 180 nm process using Cadence tools, inside a 32-pad frame. In the layout above, the small speckled cluster near the top left is the Enigma logic, surrounded by the pad ring, seal ring and dummy fill.

- **Pins:** 19 signal pins, plus test and power pads
- **Design for test:** 8 scan chains, 98.84% fault coverage from automatic test pattern generation
- **Equivalence checking:** passed after synthesis mapping and optimization

## Files

| File | Contents |
|---|---|
| `design.sv` | Rotors, reflector, stepping logic and state machine |
| `design_tb.sv` | Testbench |

To simulate with Cadence Xcelium:

```sh
xrun design.sv design_tb.sv
```

## Team

**BraSilicon** (Team 1): Evaristo Ribeiro and Everton Albuquerque

University of Notre Dame, instructor Dr. Matthew Morrison
