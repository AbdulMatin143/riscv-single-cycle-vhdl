-- Top module: single-cycle RISC-V datapath.
-- The generic PROGRAM (1..4) selects which test program is loaded into IMEM.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RISCV is
  Generic ( PROGRAM : integer range 1 to 4 := 1 );
  Port ( clk : in std_logic );
end RISCV;

architecture RTL of RISCV is
  -- Fetch
  signal PC_out : std_logic_vector(5 downto 0);
  signal Instr  : std_logic_vector(31 downto 0);

  -- Decode fields
  signal rs1, rs2, rd : std_logic_vector(4 downto 0);

  -- Register file
  signal DataA, DataB, RegWData : std_logic_vector(31 downto 0);

  -- Control
  signal BSel, ImmSel, RegWEn, MemRW, WBSel : std_logic;
  signal ALUsel : std_logic_vector(1 downto 0);

  -- Execute / Memory
  signal Imm32, ALUinB, ALUres, DMEM_out : std_logic_vector(31 downto 0);
begin
  rs1 <= Instr(19 downto 15);
  rs2 <= Instr(24 downto 20);
  rd  <= Instr(11 downto 7);

  -- Fetch
  U_PC   : entity work.PC
    port map (clk => clk, curr_PC => PC_out);
  U_IMEM : entity work.InstMem
    generic map (PROGRAM => PROGRAM)
    port map (Address => PC_out, Instruction => Instr);

  -- Decode
  U_CU  : entity work.ControlUnit
    port map (Instruction => Instr, BSel => BSel, ImmSel => ImmSel, ALUsel => ALUsel,
              RegWEn => RegWEn, MemRW => MemRW, WBSel => WBSel);
  U_RF  : entity work.RegisterFile
    port map (clk => clk, RegWEn => RegWEn,
              AddressA => rs1, AddressB => rs2, AddressD => rd,
              DataD => RegWData, DataA => DataA, DataB => DataB);
  U_Imm : entity work.ImmediateGen
    port map (inst => Instr, ImmSel => ImmSel, output => Imm32);

  -- Execute
  U_AM  : entity work.ALU_MUX
    port map (DataB => DataB, Imm => Imm32, Sel => BSel, MUXout => ALUinB);
  U_ALU : entity work.ALU
    port map (A => DataA, B => ALUinB, ALUsel => ALUsel, Output => ALUres);

  -- Memory
  U_DMEM : entity work.DataMem
    port map (clk => clk, Addr => ALUres, DataW => DataB, MemRW => MemRW, DataR => DMEM_out);

  -- Write-back
  RegWData <= DMEM_out when WBSel = '1' else ALUres;
end RTL;
