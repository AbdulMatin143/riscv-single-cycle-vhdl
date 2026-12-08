-- Immediate Generator: builds the 12-bit immediate and sign-extends it to 32 bits.
--   ImmSel = '0' : I-type  imm = inst[31:20]
--   ImmSel = '1' : S-type  imm = inst[31:25] & inst[11:7]   (needed for SW)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ImmediateGen is
  Port ( inst   : in  std_logic_vector(31 downto 0);
         ImmSel : in  std_logic;
         output : out std_logic_vector(31 downto 0) );
end ImmediateGen;

architecture Behavioral of ImmediateGen is
  signal imm12 : std_logic_vector(11 downto 0);
begin
  imm12 <= inst(31 downto 20) when ImmSel = '0'
           else inst(31 downto 25) & inst(11 downto 7);

  process(imm12) begin
    if imm12(11) = '0' then
      output <= (19 downto 0 => '0') & imm12;
    else
      output <= (19 downto 0 => '1') & imm12;
    end if;
  end process;
end Behavioral;
