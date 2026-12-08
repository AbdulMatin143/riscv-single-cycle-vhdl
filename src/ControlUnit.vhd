-- Control Unit: decodes opcode / funct3 / funct7 into datapath control signals.
--   BSel   : 0 = register, 1 = immediate
--   ImmSel : 0 = I-type immediate, 1 = S-type immediate
--   ALUsel : 00 ADD, 01 SUB, 10 AND, 11 OR
--   RegWEn : register write enable
--   MemRW  : 1 = write data memory (SW)
--   WBSel  : 0 = ALU result, 1 = data memory
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ControlUnit is
  Port ( Instruction : in  std_logic_vector(31 downto 0);
         BSel        : out std_logic;
         ImmSel      : out std_logic;
         ALUsel      : out std_logic_vector(1 downto 0);
         RegWEn      : out std_logic;
         MemRW       : out std_logic;
         WBSel       : out std_logic );
end ControlUnit;

architecture Behavioral of ControlUnit is
  signal opcode : std_logic_vector(6 downto 0);
  signal funct3 : std_logic_vector(2 downto 0);
  signal funct7 : std_logic_vector(6 downto 0);
begin
  opcode <= Instruction(6 downto 0);
  funct3 <= Instruction(14 downto 12);
  funct7 <= Instruction(31 downto 25);

  process(opcode, funct3, funct7) begin
    -- defaults (NOP)
    BSel <= '0'; ImmSel <= '0'; ALUsel <= "00"; RegWEn <= '0'; MemRW <= '0'; WBSel <= '0';

    if opcode = "0110011" then                 -- R-type
      RegWEn <= '1';
      case funct3 is
        when "000" =>
          if funct7 = "0100000" then ALUsel <= "01";   -- SUB
          else                       ALUsel <= "00";   -- ADD
          end if;
        when "111"  => ALUsel <= "10";                 -- AND
        when "110"  => ALUsel <= "11";                 -- OR
        when others => RegWEn <= '0';
      end case;

    elsif opcode = "0010011" then              -- I-type
      BSel <= '1'; RegWEn <= '1';
      case funct3 is
        when "000"  => ALUsel <= "00";                 -- ADDI
        when "111"  => ALUsel <= "10";                 -- ANDI
        when "110"  => ALUsel <= "11";                 -- ORI
        when others => RegWEn <= '0';
      end case;

    elsif opcode = "0000011" and funct3 = "010" then   -- LW
      BSel <= '1'; ALUsel <= "00"; RegWEn <= '1'; WBSel <= '1';

    elsif opcode = "0100011" and funct3 = "010" then   -- SW
      BSel <= '1'; ImmSel <= '1'; ALUsel <= "00"; MemRW <= '1';
    end if;
  end process;
end Behavioral;
