// Niveau a bulle : ADXL345 en I2C, affichage sur 10 LEDs
#include <neorv32.h>

// registres de l'ADXL345
#define REG_DEVID       0x00
#define REG_BW_RATE     0x2C
#define REG_POWER_CTL   0x2D
#define REG_DATA_FORMAT 0x31
#define REG_DATAX0      0x32
#define ADXL_ID         0xE5

// pleine resolution : 256 LSB/g ; butee a 0,5 g, soit une inclinaison de 30 degres
#define BUTEE 128

static uint8_t adresse = 0x53; // 0x53 si SDO = 0, 0x1D si SDO = 1

static void i2c_attente(void) {
  while (neorv32_twi_busy());
}

// envoie un octet, renvoie 0 si le capteur a acquitte
static int i2c_envoi(uint8_t octet) {
  neorv32_twi_tx(octet);
  i2c_attente();
  // en cas de NACK, le controleur genere lui-meme le STOP
  return neorv32_twi_check_nack() ? -1 : 0;
}

static uint8_t i2c_reception(int dernier) {
  if (dernier) {
    neorv32_twi_rx_nack();
  }
  else {
    neorv32_twi_rx_ack();
  }
  i2c_attente();
  return neorv32_twi_rx_get();
}

static int adxl_ecrit(uint8_t reg, uint8_t valeur) {
  neorv32_twi_start();
  if (i2c_envoi(adresse << 1) || i2c_envoi(reg) || i2c_envoi(valeur)) {
    return -1;
  }
  neorv32_twi_stop();
  i2c_attente();
  return 0;
}

static int adxl_lit(uint8_t reg, uint8_t *donnees, int n) {
  neorv32_twi_start();
  if (i2c_envoi(adresse << 1) || i2c_envoi(reg)) {
    return -1;
  }
  neorv32_twi_start(); // START repete
  if (i2c_envoi((adresse << 1) | 1)) {
    return -1;
  }
  for (int i = 0; i < n; i++) {
    donnees[i] = i2c_reception(i == n - 1);
  }
  neorv32_twi_stop();
  i2c_attente();
  return 0;
}

static int adxl_init(void) {
  static const uint8_t adresses[] = {0x53, 0x1D};
  for (int i = 0; i < 2; i++) {
    uint8_t id = 0;
    adresse = adresses[i];
    if ((adxl_lit(REG_DEVID, &id, 1) == 0) && (id == ADXL_ID)) {
      if (adxl_ecrit(REG_BW_RATE, 0x0A) ||     // 100 Hz
          adxl_ecrit(REG_DATA_FORMAT, 0x08) || // pleine resolution, +/- 2 g
          adxl_ecrit(REG_POWER_CTL, 0x08)) {   // mode mesure
        return -1;
      }
      return 0;
    }
  }
  return -1;
}

// position de la bulle : 0 a 18 (9 = horizontal)
static int position(int acc) {
  if (acc > BUTEE)  acc = BUTEE;
  if (acc < -BUTEE) acc = -BUTEE;
  return ((acc + BUTEE) * 18 + BUTEE) / (2 * BUTEE);
}

// positions paires : une LED ; positions impaires : deux LEDs voisines
static uint32_t bulle(int pos) {
  uint32_t leds = 1u << (pos / 2);
  if (pos & 1) {
    leds |= leds << 1;
  }
  return leds;
}

static void erreur(void) {
  neorv32_uart0_printf("ADXL345 absent\n");
  // toutes les LEDs clignotent, puis on reessaie
  neorv32_gpio_port_set(0x3FF);
  neorv32_aux_delay_ms(neorv32_sysinfo_clockspeed(), 200);
  neorv32_gpio_port_set(0);
  neorv32_aux_delay_ms(neorv32_sysinfo_clockspeed(), 200);
}

int main(void) {

  neorv32_rte_setup();
  neorv32_uart_setup(NEORV32_UART0, BAUD_RATE, UART_RX_IRQ_NONE, UART_TX_IRQ_NONE);
  neorv32_gpio_port_set(0);
  // SCL = horloge / (4 * 8 * (1 + I2C_CDIV))
  neorv32_twi_setup(CLK_PRSC_8, I2C_CDIV);

  neorv32_uart0_printf("Niveau a bulle\n");

  while (1) {
    while (adxl_init()) {
      erreur();
    }
    neorv32_uart0_printf("ADXL345 detecte\n");

    int32_t somme = 0;
    int ancienne = -1;
    uint8_t d[6];

    while (adxl_lit(REG_DATAX0, d, 6) == 0) {
      int16_t acc = (int16_t)(d[2 * AXE] | (d[2 * AXE + 1] << 8));
#if INVERSE
      acc = -acc;
#endif
      // filtre passe-bas : moyenne glissante exponentielle
      somme += acc - (somme >> FILTRE);

      int pos = position(somme >> FILTRE);
      neorv32_gpio_port_set(bulle(pos));

      if (pos != ancienne) { // on n'affiche que les changements
        neorv32_uart0_printf("acc = %i, position = %i\n", (int32_t)acc, (int32_t)pos);
        ancienne = pos;
      }
#if DELAY_MS > 0
      neorv32_aux_delay_ms(neorv32_sysinfo_clockspeed(), DELAY_MS);
#endif
    }
  }

  return 0;
}
