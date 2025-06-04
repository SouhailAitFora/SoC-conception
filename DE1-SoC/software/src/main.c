#include <stdint.h>
#include <stdio.h>
#include "nios2_irq.h"
#include "simple_printf.h"

// define macros to access to the data registers of
// the LEDs and SWs PIOs
#define GPIO ((volatile prog_gpio_t*) 0x00011000)

typedef struct {
  uint32_t data;
  uint32_t enable;
  uint32_t irq_mask;
  uint32_t irq_pol;
  uint32_t irq_ack;
} prog_gpio_t;

void handler(){
  printf("Interruption occured\n");
  GPIO->irq_ack = 1;
}

int main(){
  GPIO->enable = 0x000003ff;

  printf("%#010x\n", GPIO->data);
  simple_printf("test\n");

  RegisterISR(6, handler);

  irq_enable();

  GPIO->irq_mask = 0x00000200;

  printf("%#010x\n", GPIO->irq_mask);

  while(1){
    GPIO->data = GPIO->data;
  }
}