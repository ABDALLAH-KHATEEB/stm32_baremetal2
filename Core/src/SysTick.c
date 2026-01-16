
#include "SysTick.h"

#define SYSTICK_BASE 0xE000E010UL
#define SYST_CSR (*(volatile uint32_t *)(SYSTICK_BASE + 0x00))
#define SYST_RVR (*(volatile uint32_t *)(SYSTICK_BASE + 0x04))
#define SYST_CVR (*(volatile uint32_t *)(SYSTICK_BASE + 0x08))

volatile uint32_t sysTickCounter =0;

void SysTick_Init(uint32_ ticks)
{
	SYST_RVR = ticks -1;
	SYST_CVR =0;
	SYST_CSR = 0x07; //enable, interrupt, source = processor clock
}

void SysTick_Handler(void)
{
	if (sysTickCounter !=0)
		sysTickCounter--;
}
void DelayMs(uint32_t ms)
{
	sysTickCounter = ms;
	while (sysTickCounter !=0);
}

