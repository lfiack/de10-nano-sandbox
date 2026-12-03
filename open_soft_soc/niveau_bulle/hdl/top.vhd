-- SoC du niveau a bulle : NEORV32 + IMEM + DMEM + GPIO + UART0 + CLINT + TWI (I2C)
library ieee;
use ieee.std_logic_1164.all;

library neorv32;
use neorv32.neorv32_package.all;

entity top is
  generic (
    CLOCK_FREQUENCY : natural := 50000000; -- horloge de la DE10-Nano (Hz)
    IMEM_SIZE       : natural := 16*1024;  -- octets, voir aussi sw/Makefile
    DMEM_SIZE       : natural := 8*1024    -- octets, voir aussi sw/Makefile
  );
  port (
    clk_i       : in  std_ulogic;
    rstn_i      : in  std_ulogic; -- reset asynchrone, actif a l'etat bas
    leds_o      : out std_ulogic_vector(9 downto 0);
    uart0_txd_o : out std_ulogic;
    uart0_rxd_i : in  std_ulogic;
    -- I2C a drain ouvert : la sortie a '0' tire la ligne, '1' la relache
    twi_sda_i   : in  std_ulogic;
    twi_sda_o   : out std_ulogic;
    twi_scl_i   : in  std_ulogic;
    twi_scl_o   : out std_ulogic
  );
end entity;

architecture rtl of top is

  signal gpio_out : std_ulogic_vector(31 downto 0);

begin

  neorv32_inst: neorv32_top
  generic map (
    CLOCK_FREQUENCY  => CLOCK_FREQUENCY,
    BOOT_MODE_SELECT => 2,    -- demarrage sur l'IMEM pre-initialisee
    RISCV_ISA_Zicntr => true, -- compteurs de base
    IMEM_EN          => true,
    IMEM_SIZE        => IMEM_SIZE,
    DMEM_EN          => true,
    DMEM_SIZE        => DMEM_SIZE,
    IO_GPIO_NUM      => 10,
    IO_CLINT_EN      => true,
    IO_UART0_EN      => true,
    IO_TWI_EN        => true
  )
  port map (
    clk_i       => clk_i,
    rstn_i      => rstn_i,
    gpio_o      => gpio_out,
    uart0_txd_o => uart0_txd_o,
    uart0_rxd_i => uart0_rxd_i,
    twi_sda_i   => twi_sda_i,
    twi_sda_o   => twi_sda_o,
    twi_scl_i   => twi_scl_i,
    twi_scl_o   => twi_scl_o
  );

  leds_o <= gpio_out(9 downto 0);

end architecture;
