#include <neorv32.h>

int main(void) {

  uint32_t compteur = 0;

  neorv32_rte_setup(); // affiche un message en cas d'exception
  neorv32_uart_setup(NEORV32_UART0, BAUD_RATE, UART_RX_IRQ_NONE, UART_TX_IRQ_NONE);

  neorv32_uart0_printf("Bonjour depuis NEORV32 !\n");

  while (1) {
    neorv32_gpio_port_set(compteur);
    neorv32_uart0_printf("compteur = %u\n", compteur);
    compteur++;
#if DELAY_MS > 0
    neorv32_aux_delay_ms(neorv32_sysinfo_clockspeed(), DELAY_MS);
#endif
  }

  return 0;
}
