-- Modele de simulation simplifie d'un ADXL345 en I2C (non synthetisable)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adxl345_model is
  generic (
    ADRESSE : std_ulogic_vector(6 downto 0) := "1010011"; -- 0x53
    PALIER  : time := 800 us                              -- duree de chaque inclinaison
  );
  port (
    scl : in    std_logic;
    sda : inout std_logic
  );
end entity;

architecture sim of adxl345_model is

  type mesures_t is array (natural range <>) of integer;
  constant ACC_X : mesures_t := (0, 64, 150, 0, -64, -150); -- en LSB (256 = 1 g)

  signal x : integer := 0;

begin

  -- le capteur s'incline par paliers
  inclinaison: process
  begin
    for i in ACC_X'range loop
      x <= ACC_X(i);
      wait for PALIER;
    end loop;
  end process;

  i2c: process
    type mode_t is (INACTIF, ADRESSAGE, POINTEUR, ECRITURE, LECTURE);
    type registres_t is array (0 to 63) of std_ulogic_vector(7 downto 0);
    variable mode, suivant : mode_t := INACTIF;
    variable regs  : registres_t := (0 => x"E5", others => x"00");
    variable ptr   : natural range 0 to 63 := 0;
    variable octet : std_ulogic_vector(7 downto 0);
    variable n     : natural := 0; -- fronts montants de SCL dans l'octet courant
    variable nack  : boolean := false;

    procedure tire(bas : boolean) is
    begin
      if bas then
        sda <= '0' after 200 ns;
      else
        sda <= 'Z' after 200 ns;
      end if;
    end procedure;

    -- prepare l'octet a transmettre et presente son bit de poids fort
    procedure charge is
      variable xv : std_ulogic_vector(15 downto 0);
    begin
      xv := std_ulogic_vector(to_signed(x, 16));
      if ptr = 16#32# then -- fige la mesure au debut de la lecture
        regs(16#32#) := xv(7 downto 0);
        regs(16#33#) := xv(15 downto 8);
        regs(16#37#) := x"01"; -- Z = 1 g
      end if;
      octet := regs(ptr);
      ptr   := (ptr + 1) mod 64;
      tire(octet(7) = '0');
    end procedure;

  begin
    sda <= 'Z';
    loop
      wait on scl, sda;

      if sda'event and to_x01(scl) = '1' and to_x01(sda) = '0' then -- START
        mode := ADRESSAGE;
        n    := 0;
      elsif sda'event and to_x01(scl) = '1' and to_x01(sda) = '1' then -- STOP
        mode := INACTIF;

      elsif scl'event and to_x01(scl) = '1' and mode /= INACTIF then -- front montant
        if n < 8 then
          if mode /= LECTURE then
            octet := octet(6 downto 0) & to_x01(sda);
          end if;
        elsif mode = LECTURE then
          nack := to_x01(sda) = '1'; -- acquittement du maitre
        end if;
        n := n + 1;

      elsif scl'event and to_x01(scl) = '0' and mode /= INACTIF then -- front descendant
        if n = 8 then
          case mode is
            when ADRESSAGE =>
              if octet(7 downto 1) = ADRESSE then
                tire(true); -- ACK
                if octet(0) = '1' then suivant := LECTURE; else suivant := POINTEUR; end if;
              else
                suivant := INACTIF;
              end if;
            when POINTEUR =>
              ptr     := to_integer(unsigned(octet(5 downto 0)));
              suivant := ECRITURE;
              tire(true);
            when ECRITURE =>
              regs(ptr) := octet;
              ptr       := (ptr + 1) mod 64;
              suivant   := ECRITURE;
              tire(true);
            when others => -- LECTURE : relache SDA pour l'acquittement
              suivant := LECTURE;
              tire(false);
          end case;
        elsif n = 9 then
          tire(false);
          if mode = LECTURE and nack then
            mode := INACTIF;
          else
            mode := suivant;
          end if;
          n := 0;
          if mode = LECTURE then
            charge;
          end if;
        elsif mode = LECTURE and n > 0 then
          tire(octet(7 - n) = '0');
        end if;
      end if;
    end loop;
  end process;

end architecture;
