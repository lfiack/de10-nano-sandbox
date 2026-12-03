-- Top de synthese : DE10-Nano + carte TELECRAN
library ieee;
use ieee.std_logic_1164.all;

entity de10_top is
  port (
    clk50 : in  std_ulogic;
    rst_n : in  std_ulogic; -- bouton KEY0, actif a l'etat bas
    led   : out std_ulogic_vector(9 downto 0);
    -- ADXL345 en I2C
    adxl_ncs : out   std_ulogic;
    adxl_sdo : out   std_ulogic;
    adxl_scl : inout std_logic;
    adxl_sda : inout std_logic
  );
end entity;

architecture rtl of de10_top is

  signal scl_o, sda_o : std_ulogic;

begin

  adxl_ncs <= '1'; -- selectionne le mode I2C
  adxl_sdo <= '0'; -- adresse I2C 0x53

  -- sorties a drain ouvert
  adxl_scl <= '0' when scl_o = '0' else 'Z';
  adxl_sda <= '0' when sda_o = '0' else 'Z';

  soc: entity work.top
  generic map (
    CLOCK_FREQUENCY => 50000000
  )
  port map (
    clk_i       => clk50,
    rstn_i      => rst_n,
    leds_o      => led,
    uart0_txd_o => open, -- pas d'UART sur la carte pour l'instant
    uart0_rxd_i => '1',
    twi_sda_i   => adxl_sda,
    twi_sda_o   => sda_o,
    twi_scl_i   => adxl_scl,
    twi_scl_o   => scl_o
  );

end architecture;
