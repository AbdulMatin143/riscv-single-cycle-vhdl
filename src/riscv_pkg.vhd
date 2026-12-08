-- Shared types and the four test programs from the project handout.
-- Machine code was generated with tools/riscv_model.py
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package riscv_pkg is
  subtype word_t is std_logic_vector(31 downto 0);
  type program_t is array (0 to 15) of word_t;    -- 16 instructions max
  type program_set_t is array (1 to 4) of program_t;

  constant NOP : word_t := x"00000000";

  constant PROGRAMS : program_set_t := (
    -- Code 1: expected x1=5, x2=10, x3=7, x4=15, x5=22
    1 => (0 => x"00500093",   -- addi x1, x0, 5
          1 => x"00A00113",   -- addi x2, x0, 10
          2 => x"00700193",   -- addi x3, x0, 7
          3 => x"00208233",   -- add  x4, x1, x2
          4 => x"003202B3",   -- add  x5, x4, x3
          others => NOP),
    -- Code 2: expected x1=12, x2=10, x3=8, x4=14
    2 => (0 => x"00C00093",   -- addi x1, x0, 12
          1 => x"00A00113",   -- addi x2, x0, 10
          2 => x"0020F1B3",   -- and  x3, x1, x2
          3 => x"0020E233",   -- or   x4, x1, x2
          others => NOP),
    -- Code 3: expected x1=20, x2=15, x3=4, x4=15
    3 => (0 => x"01400093",   -- addi x1, x0, 20
          1 => x"FFB08113",   -- addi x2, x1, -5
          2 => x"00F0F193",   -- andi x3, x1, 0x0F
          3 => x"00116213",   -- ori  x4, x2, 0x01
          others => NOP),
    -- Code 4 (bonus): expected x1=5, x2=42, Mem[8]=42, x3=42
    4 => (0 => x"00800093",   -- addi x1, x0, 8
          1 => x"02A00113",   -- addi x2, x0, 42
          2 => x"0020A023",   -- sw   x2, 0(x1)
          3 => x"FFD08093",   -- addi x1, x1, -3
          4 => x"0030A183",   -- lw   x3, 3(x1)
          others => NOP)
  );
end package riscv_pkg;
