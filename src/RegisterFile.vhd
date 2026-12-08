-- Register File: 32 x 32-bit, two asynchronous read ports, one synchronous write port.
-- x0 is hardwired to zero.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RegisterFile is
  Port ( clk                        : in  std_logic;
         RegWEn                     : in  std_logic;
         AddressA, AddressB, AddressD : in  std_logic_vector(4 downto 0);
         DataD                      : in  std_logic_vector(31 downto 0);
         DataA                      : out std_logic_vector(31 downto 0);
         DataB                      : out std_logic_vector(31 downto 0) );
end RegisterFile;

architecture Behavioral of RegisterFile is
  type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
  signal registers : reg_array := (others => x"00000000");
begin
  DataA <= registers(to_integer(unsigned(AddressA)));
  DataB <= registers(to_integer(unsigned(AddressB)));

  process(clk) begin
    if rising_edge(clk) then
      if RegWEn = '1' and AddressD /= "00000" then
        registers(to_integer(unsigned(AddressD))) <= DataD;
      end if;
    end if;
  end process;
end Behavioral;
