-- Program Counter: 6-bit register, PC <= PC + 4 on every rising edge.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity PC is
  Port ( clk     : in  std_logic;
         curr_PC : out std_logic_vector(5 downto 0) );
end PC;

architecture Behavioral of PC is
  signal PC_reg : std_logic_vector(5 downto 0) := (others => '0');
begin
  process(clk) begin
    if rising_edge(clk) then
      PC_reg <= std_logic_vector(unsigned(PC_reg) + 4);
    end if;
  end process;
  curr_PC <= PC_reg;
end Behavioral;
