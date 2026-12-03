-- Testbench du SoC : horloge, reset et recepteur UART
library ieee;
use ieee.std_logic_1164.all;

entity tb_top is
  generic (
    BAUD_RATE : natural := 19200 -- doit correspondre au programme C
  );
end entity;

architecture sim of tb_top is

  constant CLOCK_FREQUENCY : natural := 50000000;
  constant CLK_PERIOD      : time    := 20 ns;

  signal clk  : std_ulogic := '0';
  signal rstn : std_ulogic := '0';
  signal leds : std_ulogic_vector(9 downto 0);
  signal txd  : std_ulogic;

begin

  clk  <= not clk after CLK_PERIOD / 2;
  rstn <= '0', '1' after 5 * CLK_PERIOD;

  dut: entity work.top
  generic map (
    CLOCK_FREQUENCY => CLOCK_FREQUENCY
  )
  port map (
    clk_i       => clk,
    rstn_i      => rstn,
    leds_o      => leds,
    uart0_txd_o => txd,
    uart0_rxd_i => '1'
  );

  -- decode la ligne serie (inactive en mode UART0_SIM_MODE)
  uart_rx: entity work.sim_uart_rx
  generic map (
    NAME => "uart0_rx",
    FCLK => real(CLOCK_FREQUENCY),
    BAUD => real(BAUD_RATE)
  )
  port map (
    clk => clk,
    rxd => txd
  );

end architecture;
