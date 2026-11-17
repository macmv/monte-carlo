#include "xil_printf.h"
#include "xil_io.h"
#include "xparameters.h"
#include "sleep.h"

#define LED_REG_ADDR  (XPAR_AXIL_REGS_0_BASEADDR + 0x04)

int main(void)
{
    xil_printf("Blinking LED\r\n");
    unsigned char counter = 0;

    while (1) {
	if (counter >= 8) {
	    counter = 0;
	}
	Xil_Out32(LED_REG_ADDR, counter);
	usleep(1000000);
	counter++;
    }

    return 0;
}
