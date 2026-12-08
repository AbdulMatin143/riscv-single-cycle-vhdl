-- Testbench: free-running 10 ns clock. Change PROGRAM (1..4) to run another test program.
-- The clock stops after 16 cycles (one pass through IMEM), so the simulation ends by itself.
-- In the waveform, add U_RF/registers and U_DMEM/ram to check the results.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity RISCV_tb is
end RISCV_tb;

architecture behavior of RISCV_tb is
  constant PROGRAM    : integer := 1;      -- <== select test program here
  constant clk_period : time := 10 ns;

  signal clk  : std_logic := '0';
  signal done : boolean := false;
begin
  uut : entity work.RISCV
    generic map (PROGRAM => PROGRAM)
    port map (clk => clk);

  clk_gen : process
  begin
    while not done loop
      clk <= '0'; wait for clk_period / 2;
      clk <= '1'; wait for clk_period / 2;
    end loop;
    wait;
  end process;

  stimulus : process
  begin
    wait for 16 * clk_period;
    report "Simulation finished (program " & integer'image(PROGRAM) & ")" severity note;
    done <= true;
    wait;
  end process;
end behavior;
