-- Testbench : horloge, reset, recepteur UART, bus I2C et modele d'ADXL345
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

  signal scl, sda     : std_logic;
  signal scl_o, sda_o : std_ulogic;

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
    uart0_rxd_i => '1',
    twi_sda_i   => to_x01(sda),
    twi_sda_o   => sda_o,
    twi_scl_i   => to_x01(scl),
    twi_scl_o   => scl_o
  );

  -- bus I2C : resistances de tirage et sorties a drain ouvert du SoC
  scl <= 'H';
  sda <= 'H';
  scl <= '0' when scl_o = '0' else 'Z';
  sda <= '0' when sda_o = '0' else 'Z';

  capteur: entity work.adxl345_model
  port map (
    scl => scl,
    sda => sda
  );

  -- affiche les LEDs a chaque changement
  affiche_leds: process(leds)
  begin
    report "LEDs = " & to_string(leds);
  end process;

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
