-- Instruction Memory: 64 bytes, byte addressed, little-endian (RISC-V).
-- Reading address N returns bytes N+3 & N+2 & N+1 & N as one 32-bit word.
-- The generic PROGRAM selects one of the four test programs in riscv_pkg.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.riscv_pkg.all;

entity InstMem is
  Generic ( PROGRAM : integer range 1 to 4 := 1 );
  Port ( Address     : in  std_logic_vector(5 downto 0);
         Instruction : out std_logic_vector(31 downto 0) );
end InstMem;

architecture Behavioral of InstMem is
  type memory_array is array (0 to 63) of std_logic_vector(7 downto 0);

  -- split each 32-bit instruction into 4 bytes, least significant byte first
  function load_program(p : program_t) return memory_array is
    variable m : memory_array := (others => x"00");
  begin
    for i in 0 to 15 loop
      m(4*i)     := p(i)(7 downto 0);
      m(4*i + 1) := p(i)(15 downto 8);
      m(4*i + 2) := p(i)(23 downto 16);
      m(4*i + 3) := p(i)(31 downto 24);
    end loop;
    return m;
  end function;

  constant rom : memory_array := load_program(PROGRAMS(PROGRAM));
begin
  process(Address)
    variable a : integer;
  begin
    a := to_integer(unsigned(Address));
    if a <= 60 then
      Instruction <= rom(a+3) & rom(a+2) & rom(a+1) & rom(a);
    else
      Instruction <= (others => '0');
    end if;
  end process;
end Behavioral;
