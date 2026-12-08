-- ALU operand B multiplexer: Sel = '0' -> register DataB, '1' -> immediate
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALU_MUX is
  Port ( DataB, Imm : in  std_logic_vector(31 downto 0);
         Sel        : in  std_logic;
         MUXout     : out std_logic_vector(31 downto 0) );
end ALU_MUX;

architecture Behavioral of ALU_MUX is
begin
  process(DataB, Imm, Sel) begin
    if Sel = '0' then
      MUXout <= DataB;
    else
      MUXout <= Imm;
    end if;
  end process;
end Behavioral;
