
#ifndef SYSTICK_H
#define SYSTICK_H

#include <stdint.h>

void SysTick_Init(uint32_t ticks);
void SysTick_Handler(void);
void DelayMs(uint32_t ms);

#endif
