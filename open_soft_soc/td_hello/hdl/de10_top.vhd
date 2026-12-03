-- Top de synthese : DE10-Nano + carte TELECRAN
library ieee;
use ieee.std_logic_1164.all;

entity de10_top is
  port (
    clk50 : in  std_ulogic;
    rst_n : in  std_ulogic; -- bouton KEY0, actif a l'etat bas
    led   : out std_ulogic_vector(9 downto 0)
  );
end entity;

architecture rtl of de10_top is
begin

  soc: entity work.top
  generic map (
    CLOCK_FREQUENCY => 50000000
  )
  port map (
    clk_i       => clk50,
    rstn_i      => rst_n,
    leds_o      => led,
    uart0_txd_o => open, -- pas d'UART sur la carte pour l'instant
    uart0_rxd_i => '1'
  );

end architecture;
