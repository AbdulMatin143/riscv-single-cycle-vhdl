-- Data Memory: 64 bytes, byte addressed, little-endian.
-- Synchronous write (MemRW = '1', SW), combinational word read (LW).
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataMem is
  Port ( clk   : in  std_logic;
         Addr  : in  std_logic_vector(31 downto 0);
         DataW : in  std_logic_vector(31 downto 0);
         MemRW : in  std_logic;                       -- 1 = write (SW), 0 = read
         DataR : out std_logic_vector(31 downto 0) );
end DataMem;

architecture Behavioral of DataMem is
  type ram_array is array (0 to 63) of std_logic_vector(7 downto 0);
  signal ram : ram_array := (others => (others => '0'));
begin
  -- synchronous write
  process(clk)
    variable a : integer;
  begin
    if rising_edge(clk) then
      a := to_integer(unsigned(Addr(5 downto 0)));
      if MemRW = '1' and a <= 60 then
        ram(a)     <= DataW(7 downto 0);
        ram(a + 1) <= DataW(15 downto 8);
        ram(a + 2) <= DataW(23 downto 16);
        ram(a + 3) <= DataW(31 downto 24);
      end if;
    end if;
  end process;

  -- combinational read
  process(Addr, ram)
    variable a : integer;
  begin
    a := to_integer(unsigned(Addr(5 downto 0)));
    if a <= 60 then
      DataR <= ram(a + 3) & ram(a + 2) & ram(a + 1) & ram(a);
    else
      DataR <= (others => '0');
    end if;
  end process;
end Behavioral;
