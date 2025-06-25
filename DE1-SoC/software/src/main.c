#include <stdint.h>
#include <stdio.h>
#include "nios2_irq.h"
#include "simple_printf.h"

// define macros to access to the data registers of
// the LEDs and SWs PIOs
#define GPIO ((volatile prog_gpio_t*) 0x00011000)
#define DMA  ((volatile DMA_t*) 0x00010000)

typedef struct {
  uint32_t data;
  uint32_t enable;
  uint32_t irq_mask;
  uint32_t irq_pol;
  uint32_t irq_ack;
} prog_gpio_t;

typedef struct {
    uint32_t k[4];
    uint32_t src;
    uint32_t dest;
    uint32_t num;
    uint32_t ctrl;
} DMA_t;

uint64_t encr_in[3], encr_out[3];

void sw_interrupt_handler(){
  printf("Switch interruption occured\n");
  GPIO->irq_ack = 1;
}

void encryption_end_interrupt_handler(){
  //printf("Encryption result is %llu, %llu and %llu\n", encr_out[0], encr_out[1], encr_out[2]);
  simple_printf("encrypted\n");
  DMA->ctrl = 0;
} 

int main(){
  GPIO->enable = 0x000003ff;
  simple_printf("started\n");

  RegisterISR(6, sw_interrupt_handler);
  RegisterISR(7, encryption_end_interrupt_handler);

  irq_enable();

  GPIO->irq_mask = 0x00000200;

  printf("gpio configured\n");

  encr_in[0] = 0xbade0001bade0000;
  encr_in[1] = 112358132;
  encr_in[2] = 248163264;

  DMA->k[0] = 0xdeadbeef;
  DMA->k[1] = 0xc01dcafe;
  DMA->k[2] = 0xbadec0de;
  DMA->k[3] = 0x8badf00d;

  DMA->src = (uint32_t) &encr_in;
  DMA->dest = (uint32_t) &encr_out;
  DMA->num = 3;

  //printf("encrypting %llu, %llu and %llu\n", encr_in[0], encr_in[1], encr_in[2]);
  simple_printf("encrypting\n");

  DMA->ctrl = 1;

  while(1){
    GPIO->data = GPIO->data;
  }
}