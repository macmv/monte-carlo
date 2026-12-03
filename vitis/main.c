#include "sleep.h"
#include "xil_io.h"
#include "xparameters.h"
#include "xtime_l.h"
#include <math.h>
#include <unistd.h>
include "xil_printf.h"
#define CNTRL (XPAR_AXIL_REGS_0_BASEADDR)
#define LED_REG_ADDR (XPAR_AXIL_REGS_0_BASEADDR + 0x04)
#define TRIALS (XPAR_AXIL_REGS_0_BASEADDR + 0x08)
#define OVER (XPAR_AXIL_REGS_0_BASEADDR + 0x0c)
#define STATUS (XPAR_AXIL_REGS_0_BASEADDR + 0x10)
#define CNTRL_RUN 1 << 0
#define CNTRL_REQ 1 << 1

    void snapshot(uint32_t *trials, uint32_t *over) {
  uint32_t req = Xil_In32(CNTRL) | CNTRL_REQ;
  // turns req on
  Xil_Out32(CNTL, req);
  int ack;
  do {
    // ack is a one bit reg
    ack = Xil_In32(STATUS);
  } while (ack == 0);
  trials = Xil_In32(TRIALS);
  over = Xil_In32(OVER);
  // turn req off
  req = Xil_In32(CNTRL) & (~CNTRL_REQ);
  Xil_Out32(CNRL, req);
}

int main(void) {
  // setup
  XTime now;
  XTime next;
  uint32_t trials0, trials1;
  uint32_t over0, over1;
  double delta_trials, delta_over, pi_hat, pi_hat_k, p_hat, stdev;
  double sum_pi_k = 0;
  double sum_pi_k_2 = 0;
  uint64_t n = 0;

  int run = 0;
  Xil_Out32(RUN, run);
  usleep(1000);
  run = 1;
  Xil_Out32(RUN, run);
  // take initial snapshot
  uint32_t trials0, trials1;
  uint32_t over0, over1;
  snapshot(&trials0, &over0);
  trials1 = trials0;
  over1 = over0;
  XTime now;
  XTime next;
  XTime_GetTime(&now);
  next = now + COUNTS_PER_SECOND;
  // do math once per second forever!
  for (;;) {
    while (now < next) {
      XTime_GetTime(&now); // waits one second
    }
    // t1, o1 are TRIALS and OVER from this snapshot, t0, o0 from the previous
    // one.
    trials0 = trials1;
    over0 = over1;
    snapshot(&trials1, &over1)
        // do math
        delta_trials = trials1 - trials0;
    delta_over = over1 - over0;
    pi_hat_k = 4 * ((delta_trials - delta_over) / delta_trials);
    p_hat = ((trials1 - over1) / trials1);
    pi_hat = 4 * p_hat;
    stdev = 4 * sqrt(p_hat(1 - p_hat) / trials1);
    n = n + 1;
    sum_pi_k += pi_hat_k;
    sum_pi_k_2 += pi_hat_k * pi_hat_k;

    // math so we can print
    uint64_t big_pi = pi_hat * 1_000_000;
    uint32_t pi = big_pi / 1_000_000;
    uint32_t pi_frac = big_pi % 1_000_000;
    // sigma
    uint64_t big_sigma = stdev * 1_000_000;
    uint32_t sigma = big_sigma / 1_000_000;
    uint32_t sigma_frac = big_sigma % 1_000_000;
    // pi_k
    uint64_t big_pi_k = pi_hat_k * 1_000_000;
    uint32_t pi_k_print = pi_hat_k / 1_000_000;
    uint32_t pi_k_frac % 1_000_000;
    // mean is sum_pi_k divided b n
    uint64 big_mean = (sum_pi_k / n) * 1_000_000;
    uint32 mean = big_mean / 1_000_000;
    uint32 mean_frac % 1_000_000;
    // stdev
    uint64_t big_stdev =
        sqrt((sum_pi_k_2 - ((sum_pi_k * sum_pi_k) / n)) / (n - 1)) * 1_000_000;
    uint32_t stdev_p = big_stdev / 1_000_000;
    uint32_t stdev_frac = big_stdev / 1_000_000;

    // <s> s trials <t1> over <o1> pi <pi> +- <sigma> 1s <pi_k> mean <m> sd <sd>
    xil_printf("%d s trials %d over %d pi %d.%d +- sigma%d.%d", n, trials1,
               over1, pi, pi_frac, sigma, sigma_frac);
    xil_printf(" 1s %d.%d mean %d.%d sd %d.%d\n" pi_k_print, pi_k_frac, mean,
               mean_frac, stdev_p, stdev_frac);
  }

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
