// enigma1_design.sv

// University of Notre Dame 
// Department of Computer Science and Engineering
// CSE 30342 - Digital Integrated Circuits
// Team 1 - BraSilicon
// Evaristo Ribeiro and Everton Albuquerque
// Prof. Matthew Morrison

// Original design and implementation of the Enigma 1 from WWII on an ASIC
// Rotor order I-II-III, reflector UKW-B, ring settings AAA (no offset), start position AAA, no plugboard
// Taped out on the TSMC 180nm process

// Module for addMod26
// Adds rotor relative position to letter
// Wraps around Z->A like the physical rotor would
module addMod26(inNum, posNum, outNum);S
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;

  logic [5:0] sum; // 6-bit intermediate to store sum (inNum + posNum <= 50)
  
  always_comb
    begin
      sum = inNum + posNum;
    end
  
  always_comb
    begin
      if (sum < 26)
        outNum = sum;
      else
        outNum = (sum-26);
    end
  
endmodule

// Module for subMod26
// Subtracts rotor relative position from letter
// Wraps around A->Z like the physical rotor would
module subMod26(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;

  logic [5:0] diff; // 6-bit intermediate to store sum (inNum + posNum <= 50)
  
  always_comb
    begin
      if (inNum >= posNum)
        diff = (inNum - posNum);
      else
        diff = (26 + inNum - posNum);
    end
  
  always_comb
    begin
      outNum = diff;
    end
  
endmodule

// Module for Reflector UKW-B
module reflectorB(inNum, outNum);
  
  input logic [4:0] inNum;
  output logic [4:0] outNum;
  
  // Reflector B Operations
  always_comb
    begin
      // Lookup Table for YRUHQSLDPXNGOKMIEBFZCWVJAT
      case (inNum)
        5'd0: outNum = 5'd24; // A -> Y
        5'd1: outNum = 5'd17; // B -> R
        5'd2: outNum = 5'd20; // C -> U
        5'd3: outNum = 5'd7; // D -> H
        5'd4: outNum = 5'd16; // E -> Q
        5'd5: outNum = 5'd18; // F -> S
        5'd6: outNum = 5'd11; // G -> L
        5'd7: outNum = 5'd3; // H -> D
        5'd8: outNum = 5'd15; // I -> P
        5'd9: outNum = 5'd23; // J -> X
        5'd10: outNum = 5'd13; // K -> N
        5'd11: outNum = 5'd6; // L -> G
        5'd12: outNum = 5'd14; // M -> O
        5'd13: outNum = 5'd10; // N -> K
        5'd14: outNum = 5'd12; // O -> M
        5'd15: outNum = 5'd8; // P -> I
        5'd16: outNum = 5'd4; // Q -> E
        5'd17: outNum = 5'd1; // R -> B
        5'd18: outNum = 5'd5; // S -> F
        5'd19: outNum = 5'd25; // T -> Z
        5'd20: outNum = 5'd2; // U -> C
        5'd21: outNum = 5'd22; // V -> W
        5'd22: outNum = 5'd21; // W -> V
        5'd23: outNum = 5'd9; // X -> J
        5'd24: outNum = 5'd0; // Y -> A
        5'd25: outNum = 5'd19; // Z -> T
        default: outNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
endmodule

// Module for Rotor III (from WWII), input version (before reflector)
module rotorIII_in(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;
  
  logic [4:0] shiftedNum; // letter after adding the rotor position
  logic [4:0] mappedNum; // letter after the lookup table
  
  // Add the rotor position to the letter
  addMod26 ADD(inNum, posNum, shiftedNum);
  
  // RIII Operations
  always_comb
    begin
      // Lookup Table for BDFHJLCPRTXVZNYEIWGAKMUSQO
      case (shiftedNum)
        5'd0: mappedNum = 5'd1; // A -> B
        5'd1: mappedNum = 5'd3; // B -> D
        5'd2: mappedNum = 5'd5; // C -> F
        5'd3: mappedNum = 5'd7; // D -> H
        5'd4: mappedNum = 5'd9; // E -> J
        5'd5: mappedNum = 5'd11; // F -> L
        5'd6: mappedNum = 5'd2; // G -> C
        5'd7: mappedNum = 5'd15; // H -> P
        5'd8: mappedNum = 5'd17; // I -> R
        5'd9: mappedNum = 5'd19; // J -> T
        5'd10: mappedNum = 5'd23; // K -> X
        5'd11: mappedNum = 5'd21; // L -> V
        5'd12: mappedNum = 5'd25; // M -> Z
        5'd13: mappedNum = 5'd13; // N -> N
        5'd14: mappedNum = 5'd24; // O -> Y
        5'd15: mappedNum = 5'd4; // P -> E
        5'd16: mappedNum = 5'd8; // Q -> I
        5'd17: mappedNum = 5'd22; // R -> W
        5'd18: mappedNum = 5'd6; // S -> G
        5'd19: mappedNum = 5'd0; // T -> A
        5'd20: mappedNum = 5'd10; // U -> K
        5'd21: mappedNum = 5'd12; // V -> M
        5'd22: mappedNum = 5'd20; // W -> U
        5'd23: mappedNum = 5'd18; // X -> S
        5'd24: mappedNum = 5'd16; // Y -> Q
        5'd25: mappedNum = 5'd14; // Z -> O
        default: mappedNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
  // Subtract the rotor position from the letter
  subMod26 SUB(mappedNum, posNum, outNum);
  
endmodule

// Module for Rotor II (from WWII), input version (before reflector)
module rotorII_in(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;
  
  logic [4:0] shiftedNum; // letter after adding the rotor position
  logic [4:0] mappedNum; // letter after the lookup table
  
  // Add the rotor position to the letter
  addMod26 ADD(inNum, posNum, shiftedNum);
  
  // RII Operations
  always_comb
    begin
      // Lookup Table for AJDKSIRUXBLHWTMCQGZNPYFVOE
      case (shiftedNum)
        5'd0: mappedNum = 5'd0; // A -> A
        5'd1: mappedNum = 5'd9; // B -> J
        5'd2: mappedNum = 5'd3; // C -> D
        5'd3: mappedNum = 5'd10; // D -> K
        5'd4: mappedNum = 5'd18; // E -> S
        5'd5: mappedNum = 5'd8; // F -> I
        5'd6: mappedNum = 5'd17; // G -> R
        5'd7: mappedNum = 5'd20; // H -> U
        5'd8: mappedNum = 5'd23; // I -> X
        5'd9: mappedNum = 5'd1; // J -> B
        5'd10: mappedNum = 5'd11; // K -> L
        5'd11: mappedNum = 5'd7; // L -> H
        5'd12: mappedNum = 5'd22; // M -> W
        5'd13: mappedNum = 5'd19; // N -> T
        5'd14: mappedNum = 5'd12; // O -> M
        5'd15: mappedNum = 5'd2; // P -> C
        5'd16: mappedNum = 5'd16; // Q -> Q
        5'd17: mappedNum = 5'd6; // R -> G
        5'd18: mappedNum = 5'd25; // S -> Z
        5'd19: mappedNum = 5'd13; // T -> N
        5'd20: mappedNum = 5'd15; // U -> P
        5'd21: mappedNum = 5'd24; // V -> Y
        5'd22: mappedNum = 5'd5; // W -> F
        5'd23: mappedNum = 5'd21; // X -> V
        5'd24: mappedNum = 5'd14; // Y -> O
        5'd25: mappedNum = 5'd4; // Z -> E
        default: mappedNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
  // Subtract the rotor position from the letter
  subMod26 SUB(mappedNum, posNum, outNum);
  
endmodule

// Module for Rotor I (from WWII), input version (before reflector)
module rotorI_in(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;
  
  logic [4:0] shiftedNum; // letter after adding the rotor position
  logic [4:0] mappedNum; // letter after the lookup table
  
  // Add the rotor position to the letter
  addMod26 ADD(inNum, posNum, shiftedNum);
  
  // RI Operations
  always_comb
    begin
      // Lookup Table for EKMFLGDQVZNTOWYHXUSPAIBRCJ
      case (shiftedNum)
        5'd0: mappedNum = 5'd4; // A -> E
        5'd1: mappedNum = 5'd10; // B -> K
        5'd2: mappedNum = 5'd12; // C -> M
        5'd3: mappedNum = 5'd5; // D -> F
        5'd4: mappedNum = 5'd11; // E -> L
        5'd5: mappedNum = 5'd6; // F -> G
        5'd6: mappedNum = 5'd3; // G -> D
        5'd7: mappedNum = 5'd16; // H -> Q
        5'd8: mappedNum = 5'd21; // I -> V
        5'd9: mappedNum = 5'd25; // J -> Z
        5'd10: mappedNum = 5'd13; // K -> N
        5'd11: mappedNum = 5'd19; // L -> T
        5'd12: mappedNum = 5'd14; // M -> O
        5'd13: mappedNum = 5'd22; // N -> W
        5'd14: mappedNum = 5'd24; // O -> Y
        5'd15: mappedNum = 5'd7; // P -> H
        5'd16: mappedNum = 5'd23; // Q -> X
        5'd17: mappedNum = 5'd20; // R -> U
        5'd18: mappedNum = 5'd18; // S -> S
        5'd19: mappedNum = 5'd15; // T -> P
        5'd20: mappedNum = 5'd0; // U -> A
        5'd21: mappedNum = 5'd8; // V -> I
        5'd22: mappedNum = 5'd1; // W -> B
        5'd23: mappedNum = 5'd17; // X -> R
        5'd24: mappedNum = 5'd2; // Y -> C
        5'd25: mappedNum = 5'd9; // Z -> J
        default: mappedNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
  // Subtract the rotor position from the letter
  subMod26 SUB(mappedNum, posNum, outNum);
  
endmodule

// Module for Rotor III (from WWII), output version (after reflector)
module rotorIII_out(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;
  
  logic [4:0] shiftedNum; // letter after adding the rotor position
  logic [4:0] mappedNum; // letter after the lookup table
  
  // Add the rotor position to the letter
  addMod26 ADD(inNum, posNum, shiftedNum);
  
  // RIII Operations
  always_comb
    begin
      // Lookup Table for TAGBPCSDQEUFVNZHYIXJWLRKOM
      case (shiftedNum)
        5'd0: mappedNum = 5'd19; // A -> T
        5'd1: mappedNum = 5'd0; // B -> A
        5'd2: mappedNum = 5'd6; // C -> G
        5'd3: mappedNum = 5'd1; // D -> B
        5'd4: mappedNum = 5'd15; // E -> P
        5'd5: mappedNum = 5'd2; // F -> C
        5'd6: mappedNum = 5'd18; // G -> S
        5'd7: mappedNum = 5'd3; // H -> D
        5'd8: mappedNum = 5'd16; // I -> Q
        5'd9: mappedNum = 5'd4; // J -> E
        5'd10: mappedNum = 5'd20; // K -> U
        5'd11: mappedNum = 5'd5; // L -> F
        5'd12: mappedNum = 5'd21; // M -> V
        5'd13: mappedNum = 5'd13; // N -> N
        5'd14: mappedNum = 5'd25; // O -> Z
        5'd15: mappedNum = 5'd7; // P -> H
        5'd16: mappedNum = 5'd24; // Q -> Y
        5'd17: mappedNum = 5'd8; // R -> I
        5'd18: mappedNum = 5'd23; // S -> X
        5'd19: mappedNum = 5'd9; // T -> J
        5'd20: mappedNum = 5'd22; // U -> W
        5'd21: mappedNum = 5'd11; // V -> L
        5'd22: mappedNum = 5'd17; // W -> R
        5'd23: mappedNum = 5'd10; // X -> K
        5'd24: mappedNum = 5'd14; // Y -> O
        5'd25: mappedNum = 5'd12; // Z -> M
        default: mappedNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
  // Subtract the rotor position from the letter
  subMod26 SUB(mappedNum, posNum, outNum);
  
endmodule

// Module for Rotor II (from WWII), output version (after reflector)
module rotorII_out(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;
  
  logic [4:0] shiftedNum; // letter after adding the rotor position
  logic [4:0] mappedNum; // letter after the lookup table
  
  // Add the rotor position to the letter
  addMod26 ADD(inNum, posNum, shiftedNum);
  
  // RII Operations
  always_comb
    begin
      // Lookup Table for AJPCZWRLFBDKOTYUQGENHXMIVS
      case (shiftedNum)
        5'd0: mappedNum = 5'd0; // A -> A
        5'd1: mappedNum = 5'd9; // B -> J
        5'd2: mappedNum = 5'd15; // C -> P
        5'd3: mappedNum = 5'd2; // D -> C
        5'd4: mappedNum = 5'd25; // E -> Z
        5'd5: mappedNum = 5'd22; // F -> W
        5'd6: mappedNum = 5'd17; // G -> R
        5'd7: mappedNum = 5'd11; // H -> L
        5'd8: mappedNum = 5'd5; // I -> F
        5'd9: mappedNum = 5'd1; // J -> B
        5'd10: mappedNum = 5'd3; // K -> D
        5'd11: mappedNum = 5'd10; // L -> K
        5'd12: mappedNum = 5'd14; // M -> O
        5'd13: mappedNum = 5'd19; // N -> T
        5'd14: mappedNum = 5'd24; // O -> Y
        5'd15: mappedNum = 5'd20; // P -> U
        5'd16: mappedNum = 5'd16; // Q -> Q
        5'd17: mappedNum = 5'd6; // R -> G
        5'd18: mappedNum = 5'd4; // S -> E
        5'd19: mappedNum = 5'd13; // T -> N
        5'd20: mappedNum = 5'd7; // U -> H
        5'd21: mappedNum = 5'd23; // V -> X
        5'd22: mappedNum = 5'd12; // W -> M
        5'd23: mappedNum = 5'd8; // X -> I
        5'd24: mappedNum = 5'd21; // Y -> V
        5'd25: mappedNum = 5'd18; // Z -> S
        default: mappedNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
  // Subtract the rotor position from the letter
  subMod26 SUB(mappedNum, posNum, outNum);
  
endmodule

// Module for Rotor I (from WWII), output version (after reflector)
module rotorI_out(inNum, posNum, outNum);
  
  input logic [4:0] inNum;
  input logic [4:0] posNum;
  output logic [4:0] outNum;
  
  logic [4:0] shiftedNum; // letter after adding the rotor position
  logic [4:0] mappedNum; // letter after the lookup table
  
  // Add the rotor position to the letter
  addMod26 ADD(inNum, posNum, shiftedNum);
  
  // RI Operations
  always_comb
    begin
      // Lookup Table for UWYGADFPVZBECKMTHXSLRINQOJ
      case (shiftedNum)
        5'd0: mappedNum = 5'd20; // A -> U
        5'd1: mappedNum = 5'd22; // B -> W
        5'd2: mappedNum = 5'd24; // C -> Y
        5'd3: mappedNum = 5'd6; // D -> G
        5'd4: mappedNum = 5'd0; // E -> A
        5'd5: mappedNum = 5'd3; // F -> D
        5'd6: mappedNum = 5'd5; // G -> F
        5'd7: mappedNum = 5'd15; // H -> P
        5'd8: mappedNum = 5'd21; // I -> V
        5'd9: mappedNum = 5'd25; // J -> Z
        5'd10: mappedNum = 5'd1; // K -> B
        5'd11: mappedNum = 5'd4; // L -> E
        5'd12: mappedNum = 5'd2; // M -> C
        5'd13: mappedNum = 5'd10; // N -> K
        5'd14: mappedNum = 5'd12; // O -> M
        5'd15: mappedNum = 5'd19; // P -> T
        5'd16: mappedNum = 5'd7; // Q -> H
        5'd17: mappedNum = 5'd23; // R -> X
        5'd18: mappedNum = 5'd18; // S -> S
        5'd19: mappedNum = 5'd11; // T -> L
        5'd20: mappedNum = 5'd17; // U -> R
        5'd21: mappedNum = 5'd8; // V -> I
        5'd22: mappedNum = 5'd13; // W -> N
        5'd23: mappedNum = 5'd16; // X -> Q
        5'd24: mappedNum = 5'd14; // Y -> O
        5'd25: mappedNum = 5'd9; // Z -> J
        default: mappedNum = 5'd0; // unused inputs 26-31
      endcase
    end
  
  // Subtract the rotor position from the letter
  subMod26 SUB(mappedNum, posNum, outNum);
  
endmodule

// Module for rotor stepping logic
module stepping(posI, posII, posIII, next_posI, next_posII, next_posIII);
  input logic [4:0] posI;
  input logic [4:0] posII;
  input logic [4:0] posIII;
  output logic [4:0] next_posI;
  output logic [4:0] next_posII;
  output logic [4:0] next_posIII;
  
  localparam logic [4:0] notch_III = 5'd21; // V
  localparam logic [4:0] notch_II = 5'd4; // E
  
  logic III_at_notch;
  logic II_at_notch;
  
  assign III_at_notch = (posIII == notch_III);
  assign II_at_notch  = (posII  == notch_II);
  
  logic [4:0] posI_plus1;
  logic [4:0] posII_plus1;
  logic [4:0] posIII_plus1;
  
  addMod26 inc_I  (posI,   5'd1, posI_plus1);
  addMod26 inc_II (posII,  5'd1, posII_plus1);
  addMod26 inc_III(posIII, 5'd1, posIII_plus1);
  
  always_comb
    begin
      next_posI   = posI;
      next_posII  = posII;
      next_posIII = posIII;
      
      next_posIII = posIII_plus1;
      
      if (III_at_notch || II_at_notch)
        next_posII = posII_plus1;
      
      if (II_at_notch)
        next_posI = posI_plus1;
    end
  
endmodule

////

// Top module, steps from fsm_design example

// Step 0a - Create a module with input / output variables
module enigma1_design (
  // Step 1a - Define parameters, if necessary (not needed)
  // Step 1b - Define all inputs and outputs
  input logic clk,
  input logic rst, // rst is active LOW
  input logic start,
  input logic input_enable,
  input logic mode_up,
  input logic mode_dn,
  input logic [4:0] x,
  output logic [4:0] y,
  output logic output_valid,
  output logic [1:0] rot
);
  
  // step 2 - Create the State Machine Information
  // Step 2a - Create the enum for all the states
  typedef enum logic [2:0] {
    IDLE, INPUT, CHECK, OUTPUT, ERROR, R1, R2, R3
  } state_t;
  
  // Step 2b - Create the state variables for the current and next states
   state_t state, next_state;
  
  // Step 3 - Set up pipeline logics (to represent registers)
  // Step 3a - Set logic to hold inputs that are the full length
  logic [4:0] x_reg;
  logic ie_prev, up_prev, dn_prev;
  
  // Step 3b - Set logic to hold results
  logic [4:0] y_reg;
  logic [4:0] posI, posII, posIII;
  logic output_valid_reg;
  logic [1:0] rot_reg;
  
  // Step 4 - Get intermediate result wires for the outputs for each state
  logic ie_press, up_press, dn_press;
  logic x_valid;
  logic [4:0] next_posI, next_posII, next_posIII;
  logic [4:0] fwdIII, fwdII, fwdI;
  logic [4:0] refl;
  logic [4:0] backI, backII, backIII;

  assign ie_press = input_enable & ~ie_prev;
  assign up_press = mode_up & ~up_prev;
  assign dn_press = mode_dn & ~dn_prev;

  assign x_valid = (x_reg <= 5'd25);
  
  // Step 5 - Create the combinational operations
  stepping step_logic(posI, posII, posIII, next_posI, next_posII, next_posIII);
  rotorIII_in rIII_in_inst (x_reg, next_posIII, fwdIII);
  rotorII_in rII_in_inst (fwdIII, next_posII, fwdII);
  rotorI_in rI_in_inst (fwdII, next_posI, fwdI);
  reflectorB reflector_in_inst (fwdI, refl);
  rotorI_out rI_out_inst (refl, next_posI, backI);
  rotorII_out rII_out_inst (backI, next_posII, backII);
  rotorIII_out rIII_out_inst (backII, next_posIII, backIII);
   
  // Step 6 - No counter needed
   
  // Step 7 - Set up the State Function
  always_ff @(posedge clk) begin
    if (!rst)
      state <= IDLE;
    else
      state <= next_state;
  end
  
  // Step 8 - Set up the Combinational Operations
  // Step 8a - Set the next state to state
  always_comb begin
    next_state = state;

  // Step 8b - Implement the Finite State Machine
    case (state)
      IDLE: begin
        if (start) next_state = INPUT;
        else next_state = IDLE;
      end

      INPUT: begin
        if (up_press && ~dn_press && ~ie_press) next_state = R1;
        else if (dn_press && ~up_press && ~ie_press) next_state = R3;
        else if (ie_press && ~up_press && ~dn_press) next_state = CHECK;
        else next_state = INPUT;
      end

      CHECK: begin
        if (x_valid) next_state = OUTPUT;
        else next_state = ERROR;
      end

      OUTPUT: begin
        if (ie_press) next_state = INPUT;
        else next_state=OUTPUT;
      end

      ERROR: begin
        if (ie_press) next_state = INPUT;
        else next_state=ERROR;
      end

      R1: begin
        if      (up_press && ~dn_press) next_state = R2;
        else if (dn_press && ~up_press) next_state = INPUT;
        else next_state = R1;
      end

      R2: begin
        if      (up_press && ~dn_press) next_state = R3;
        else if (dn_press && ~up_press) next_state = R1;
        else next_state = R2;
      end

      R3: begin
        if      (up_press && ~dn_press) next_state = INPUT;
        else if (dn_press && ~up_press) next_state = R2;
        else next_state = R3;
      end
    endcase
  end
  
  // Step 9 - Initialize the Pipelining for the button history
  always_ff @(posedge clk) begin

  // Step 9a - Start clean at 0
    if (!rst) begin
      ie_prev <= 1'b0;
      up_prev <= 1'b0;
      dn_prev <= 1'b0;
    end

  // Step 9b - Every clock, remember each button's value
    else begin
      ie_prev <= input_enable;
      up_prev <= mode_up;
      dn_prev <= mode_dn;
    end

  end
  
  // Step 10 - Read in the values themselves
  always_ff @(posedge clk) begin

    // 10a - Reset the input to 0 on reset
    if (!rst) begin
      x_reg <= 5'd0;
    end

    // 10b - If it is IDLE, reset the input register
    else if (state == IDLE) begin
      x_reg <= 5'd0;
    end

    // 10c - Capture the letter on the press that moves INPUT -> CHECK
    else if (state == INPUT && next_state == CHECK) begin
      x_reg <= x;
    end
  end
  
  // Step 11 - Set up printing out the output value
  always_comb begin

    // Step 11a - For the negative edge rst, rst the output
    if (!rst) begin
      y = 5'd0;
    end

    // Step 11b - Otherwise, if in output, set the value to the output
    else if (state == OUTPUT) begin
      y = y_reg;
    end

    // Cover all other cases
    else begin
      y = 5'd0;
    end
  end
  
  // Step 12 - Storing values in the result registers
  always_ff @(posedge clk) begin

  // Step 12a - For the negative edge rst, rst all result registers
    if (!rst) begin
      posI   <= 5'd0;
      posII  <= 5'd0;
      posIII <= 5'd0;
      y_reg  <= 5'd0;
    end

    else begin
      case (state)
  // Step 12b - Valid letter: step the rotors, store the encrypted letter
  // (CHECK lasts exactly one clock, so the rotors step exactly once)
        CHECK: begin
          if (x_valid) begin
            posI   <= next_posI;
            posII  <= next_posII;
            posIII <= next_posIII;
            y_reg  <= backIII;
          end
        end

  // Step 12c - Position-set states: a press stores x into that rotor
        R1: if (ie_press && x <= 5'd25) posI   <= x;
        R2: if (ie_press && x <= 5'd25) posII  <= x;
        R3: if (ie_press && x <= 5'd25) posIII <= x;

  // Step 12d - IDLE / INPUT / OUTPUT / ERROR: hold
        default: ;
      endcase
    end

  end
  
  // Step 13 - Set up printing the output valid and rotor LED values
  // Step 13a - Output valid
  always_comb begin

    if (!rst) begin
      output_valid_reg = 1'b0;
    end

    else if (state == OUTPUT) begin
      output_valid_reg = 1'b1;
    end

    else begin
      output_valid_reg = 1'b0;
    end

  end

  // Step 13b - Rotor LEDs (which rotor is being set)
  always_comb begin
    case (state)
      R1:      rot_reg = 2'b01;
      R2:      rot_reg = 2'b10;
      R3:      rot_reg = 2'b11;
      default: rot_reg = 2'b00;
    endcase
  end

  // Step 14 - Set up printing out the output value
  assign output_valid = output_valid_reg;
  assign rot          = rot_reg;
  
// Step 0b - Close the module    
endmodule