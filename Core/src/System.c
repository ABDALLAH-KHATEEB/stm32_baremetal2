// SystemInit() + Clock Configuration

#include "System.h"

#define RCC_BASE            0x40021000UL
#define FLASH_BASE          0x40022000UL

#define RCC_CR             (*(volatile uint32_t *)(RCC_BASE + 0x00)) // Dereference way to acces\
s value of address

#define RCC_CFGR           (*(volatile uint32_t *)(RCC_BASE + 0x04))
#define FLASH_ACR          (*(volatile uint32_t *)(FLASH_BASE + 0x00)) 

void SystemInit(void)
{
	//Enable HSE
	RCC_CR |= (1<< 16);             //HSE ON
	while (!(RCC_CR & (1 <<17)));   // wait HSE Ready 

	// Flash latency 2ws
	FLASH_ACR |= (0x2);             // w wait states

	// PLL config: HSE *9 =72 MHz
	RCC_CFGR |= (7 << 18) | (1 << 16); //HSE as PLL source
	RCC_CR |= (1 << 24); // PLL ON
	while (!(RCC_CR & (1 << 25)));

	//APB1 Prescaler = /2
	RCC_CFGR |= (4 << 8);

	//Switch to PLL
	RCC_CFGR =(RCC_CFGR & ~0x3) | 0x2; // switch to PLL
	while (((RCC_CFGR >> 2) & 0x3) != 0x2); // wait

}

