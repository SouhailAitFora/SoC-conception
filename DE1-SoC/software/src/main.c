#include <stdint.h>
#include <stdio.h>
#include "nios2_irq.h"

// define macros to access to the data registers of
// the LEDs and SWs PIOs
#define SW (*(volatile unsigned int*) 0x00011020)

typedef struct {
  uint32_t data;
  uint32_t enable;
  uint32_t irq_mask;
  uint32_t irq_pol;
  uint32_t irq_ack;
} prog_gpio_t;

#define LEDS ((volatile prog_gpio_t*) 0x00011000)

void handler(){
  printf("Interruption occured\n");
  LEDS->irq_ack = 1;
}

int main(){
  LEDS->enable = 0x000003ff;

  printf("%#010x\n", LEDS->data);

  RegisterISR(0, handler);

  irq_enable();

  //LEDS->irq_mask = 0x00000200;

  printf("%#010x\n", LEDS->irq_mask);

  while(1){
    LEDS->data = SW;
  }
}