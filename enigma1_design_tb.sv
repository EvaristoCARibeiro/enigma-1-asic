// enigma1_design_tb.sv
// Testbench for enigma1_design

// BraSilicon
// Team 1 - CSE 30342 Final Project
// Evaristo Ribeiro and Everton Albuquerque

module enigma1_design_tb #(
  parameter int DELAY_NS = 50   // half clock period in ns
);

  logic       clk, rst, start, input_enable, mode_up, mode_dn;
  logic [4:0] x;
  logic [4:0] y;
  logic       output_valid;
  logic [1:0] rot;

  enigma1_design enigma1_design_uut(clk, rst, start, input_enable, mode_up, mode_dn,
                                    x, y, output_valid, rot);

  initial begin

    // Initial values, reset held (active low)
    clk = 0;
    rst = 0;
    start = 0;
    input_enable = 0;
    mode_up = 0;
    mode_dn = 0;
    x = 0;

    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end   // -> IDLE

    rst = 1; // Release reset

    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end   // IDLE -> IDLE (no start)

    start = 1;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;                         // IDLE -> INPUT
    start = 0;

    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end   // INPUT -> INPUT (no press)

    // AAA + AAAAA -> BDZGO

    x = 0; input_enable = 1;                                      // A -> expect B, rotors AAB
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;                                             // OUTPUT -> INPUT
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect D, rotors AAC
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect Z, rotors AAD
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect G, rotors AAE
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect O, rotors AAF
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // Z (25) is the last valid letter

    x = 25; input_enable = 1;                                     // Z -> expect G, rotors AAG
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // 26 is invalid -> ERROR

    x = 26; input_enable = 1;                                     // CHECK -> ERROR, ERROR -> ERROR (held)
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;                                             // output_valid = 0, rotors stay AAG

    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end   // ERROR waits for a press

    x = 0; input_enable = 1;                                      // ERROR -> INPUT
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // Holding the button for a long time counts as one press

    x = 0; input_enable = 1;                                      // A -> expect C, rotors AAH (one step only)
    repeat (8) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // Reset in OUTPUT -> IDLE, outputs cleared, rotors back to AAA

    rst = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 1;

    start = 1;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;                         // IDLE -> INPUT
    start = 0;

    // Largest invalid value, then reset in ERROR -> IDLE

    x = 31; input_enable = 1;                                     // -> ERROR
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    rst = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;                         // ERROR -> IDLE
    rst = 1;

    start = 1;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;                         // IDLE -> INPUT
    start = 0;

    // INPUT -> R1, set rotor I (left)

    mode_up = 1;                                                  // INPUT -> R1, rot = 01
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end   // R1 -> R1 (no press)

    x = 30; input_enable = 1;                                     // invalid position, ignored, stay in R1
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // rotor I = A
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // R1 -> R2, set rotor II (middle) = D

    mode_up = 1;                                                  // R1 -> R2, rot = 10
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 3; input_enable = 1;                                      // rotor II = D, rotors ADA
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_up = 1; mode_dn = 1;                                     // both at once: R2 -> R2
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    mode_up = 0; mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // R2 -> R3, set rotor III (right) = U

    mode_up = 1;                                                  // R2 -> R3, rot = 11
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 20; input_enable = 1;                                     // rotor III = U, rotors ADU
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end   // R3 -> R3 (no press)

    mode_up = 1;                                                  // R3 -> INPUT, rot = 00
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // Encrypt from ADU: AAAA -> EQIB, middle rotor double-steps

    x = 0; input_enable = 1;                                      // A -> expect E, rotors ADV
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect Q, rotors AEW (III at notch V)
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect I, rotors BFX (II double-steps at E)
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // A -> expect B, rotors BFY
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // mode_dn loop, setting the start position back to ADU on the way

    mode_dn = 1;                                                  // INPUT -> R3
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 20; input_enable = 1;                                     // rotor III = U
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_dn = 1;                                                  // R3 -> R2
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 3; input_enable = 1;                                      // rotor II = D
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_dn = 1;                                                  // R2 -> R1
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 0; input_enable = 1;                                      // rotor I = A
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_dn = 1;                                                  // R1 -> INPUT, rotors ADU
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    // Decrypt from ADU: EQIB -> AAAA (Enigma is reciprocal)

    x = 4; input_enable = 1;                                      // E -> expect A
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 16; input_enable = 1;                                     // Q -> expect A
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 8; input_enable = 1;                                      // I -> expect A
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    x = 1; input_enable = 1;                                      // B -> expect A, rotors BFY
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 1;
    repeat (3) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    input_enable = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_up = 1; mode_dn = 1;                                     // up + dn
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    mode_up = 0; mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    input_enable = 1; mode_up = 1;                                // enter + up
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 0; mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    input_enable = 1; mode_dn = 1;                                // enter + dn
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 0; mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    input_enable = 1; mode_up = 1; mode_dn = 1;                   // all three
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    input_enable = 0; mode_up = 0; mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_up = 1;                                                  // INPUT -> R1
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_up = 1; mode_dn = 1;                                     // R1 -> R1
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    mode_up = 0; mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_dn = 1;                                                  // R1 -> INPUT
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_dn = 1;                                                  // INPUT -> R3
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_up = 1; mode_dn = 1;                                     // R3 -> R3
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    mode_up = 0; mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    mode_up = 1;                                                  // R3 -> INPUT
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    rst = 0;                                                      // INPUT -> IDLE
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 1;

    start = 1;                                                    // IDLE -> INPUT
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    start = 0;
    mode_up = 1;                                                  // INPUT -> R1
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 0;                                                      // R1 -> IDLE
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 1;

    start = 1;                                                    // IDLE -> INPUT
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    start = 0;
    mode_up = 1;                                                  // INPUT -> R1
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    mode_up = 1;                                                  // R1 -> R2
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_up = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 0;                                                      // R2 -> IDLE
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 1;

    start = 1;                                                    // IDLE -> INPUT
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    start = 0;
    mode_dn = 1;                                                  // INPUT -> R3
    repeat (2) begin #DELAY_NS clk = 1; #DELAY_NS clk = 0; end
    mode_dn = 0;
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 0;                                                      // R3 -> IDLE
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 1;

    start = 1;                                                    // IDLE -> INPUT
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    start = 0;
    x = 0; input_enable = 1;                                      // INPUT -> CHECK
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 0;                                                      // CHECK -> IDLE, rotors stay AAA
    #DELAY_NS clk = 1; #DELAY_NS clk = 0;
    rst = 1;
    input_enable = 0;

    #DELAY_NS clk = 1; #DELAY_NS clk = 0;

    $finish;
  end

endmodule
