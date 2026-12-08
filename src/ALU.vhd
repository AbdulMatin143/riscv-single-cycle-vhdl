-- ALU: ALUsel 00=ADD, 01=SUB, 10=AND, 11=OR
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
  Port ( A, B   : in  std_logic_vector(31 downto 0);
         ALUsel : in  std_logic_vector(1 downto 0);
         Output : out std_logic_vector(31 downto 0) );
end ALU;

architecture Behavioral of ALU is
begin
  process(A, B, ALUsel) begin
    case ALUsel is
      when "00"   => Output <= std_logic_vector(signed(A) + signed(B));
      when "01"   => Output <= std_logic_vector(signed(A) - signed(B));
      when "10"   => Output <= A and B;
      when "11"   => Output <= A or B;
      when others => Output <= (others => '0');
    end case;
  end process;
end Behavioral;
