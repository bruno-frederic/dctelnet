/**
 * @file bench-mhz.c
 * @brief Estimates the Motorola 68k CPU clock frequency (in MHz) on AmigaOS 2.0+.
 *
 * This utility measures the clock speed of the host 680x0 processor by executing a calibrated
 * inline assembly loop while measuring elapsed time via ReadEClock().
 *
 * Multitasking is briefly suspended using Forbid() during the measurement window to prevent
 * task-switching jitter while allowing hardware timer interrupts to run.
 *
 * @note
 * - Requires Kickstart / AmigaOS 2.0 (V36) or higher for ReadEClock().
 * - Contention may cause the measured frequency to appear slightly lower (~6.5-6.8 MHz on PAL).
 *
 * Build from tests/ folder:
    docker run --rm --volume ".:/opt/code" --workdir /opt/code \
               "walkero/docker4amigavbcc:m68k-amigaos-2.0.0"   \
        vc +aos68k -O1 -size -I'$VBCC/targets/m68k-amigaos/include' -I'$NDK32_INC' -lmieee \
                   -o installed/DCTelnet/bench-mhz  bench-mhz.c
 *
 * Run on Volamos :
    docker run --rm  --volume "./installed/DCTelnet/:/test" --entrypoint "" \
               "ghcr.io/sidick/volamos:v0.22.0" \
        volamos --clock-mhz 7  /test/bench-mhz

 * @date 2026
 */
/**
 */

/*
#include <exec/types.h>
#include <exec/execbase.h>
#include <devices/timer.h>
#include <proto/exec.h>
#include <proto/timer.h>
#include <stdio.h>
*/

#include <proto/exec.h>         // OpenDevice(), CloseDevice()
#include <proto/dos.h>          // Printf(), PutStr()
#include <proto/timer.h>        // ReadEClock(), struct EClockVal, TIMERNAME
#include <stdio.h>              // printf("%f..)

extern struct ExecBase *SysBase;

// For timer.device:
struct Device *TimerBase = NULL;


/**
 * @brief Executes a calibrated busy-wait loop for a given number of iterations.
 * @param iterations Number of decrement-and-branch cycles to execute.
 */
#if defined(__VBCC__)

void BusyLoop(__reg("d0") ULONG iterations) =
    "\t.loop:\n"
    "\tsubq.l\t#1,d0\n"
    "\tbne.b\t.loop\n";
#elif defined(__GNUC__)

static void BusyLoop(ULONG iterations)
{
    __asm__ volatile (
        "1: subq.l #1, %0\n\t"
        "bne.s 1b\n\t"
        : "+d" (iterations)
        :
        : "cc"
    );
}

#else

/* Pure C fallback for other compilers (e.g. SAS/C without inline asm) */
static void BusyLoop(ULONG iterations)
{
    volatile ULONG i = iterations;
    while (i-- > 0);
}

#endif

/**
 * @brief Determines the estimated CPU clock cycles consumed per loop iteration.
 * @return Estimated cycle count based on SysBase->AttnFlags.
 */
ULONG GetCyclesPerIteration(void)
{
    UWORD attn = SysBase->AttnFlags;

    if (attn & AFF_68060) return 1;  /* Superscalar / instruction folding in cache */
    if (attn & AFF_68040) return 2;  /* Pipeline + instruction cache */
    if (attn & AFF_68030) return 4;  /* Instruction cache active */
    if (attn & AFF_68020) return 4;  /* Instruction cache active */
    if (attn & AFF_68010) return 12; /* 68010 Loop Mode */
    return 18;                       /* Standard 68000 (subq.l = 8, bne = 10) */
}

/**
 * @brief Main entry point. Opens timer.device, runs calibration, and prints MHz.
 * @return 0 on success,
 *         10 (RETURN_ERROR) if timer.device cannot be opened.
 */
int main(void)
{
    struct timerequest timerIO = {0};
    struct EClockVal startE, endE;
    ULONG eFreq;
    ULONG iterations = 500000;
    ULONG eTicks, cyclesPerIter;
    double elapsedSec, mhz;

    /* Open timer.device (ReadEClock requires Kickstart 2.0 / V36+) */
    if (OpenDevice(TIMERNAME, UNIT_ECLOCK, (struct IORequest *)&timerIO, 0) == RETURN_OK)
    {
        // Set up base pointer required for timer functions:
        TimerBase = timerIO.tr_node.io_Device;
    }
    else
    {
        PutStr("Can not open device!\n");
        return RETURN_FAIL;
    }

    /* Reduce iterations on slower 68000/68010 CPUs to avoid long freezes */
    if (!(SysBase->AttnFlags & AFF_68020)) {
        iterations = 100000;
    }

    /* Critical timing measurement */
    Forbid(); /* Prevent task switching while keeping CIA interrupts alive */

    eFreq = ReadEClock(&startE);
    BusyLoop(iterations);
    ReadEClock(&endE);

    Permit();

    /* Calculate elapsed E-Clock ticks (handles 32-bit low-word rollover) */
    if (endE.ev_lo >= startE.ev_lo)
    {
        eTicks = endE.ev_lo - startE.ev_lo;
    }
    else
    {
        eTicks = (0xFFFFFFFF - startE.ev_lo) + endE.ev_lo + 1;
    }

    /* Convert eTicks to MHz */
    if (eTicks > 0)
    {
        cyclesPerIter = GetCyclesPerIteration();
        elapsedSec = (double)eTicks / (double)eFreq;
        mhz = ((double)iterations * (double)cyclesPerIter) / (elapsedSec * 1000000.0);


        printf("\"cpuEstimatedMHz\": %.1f,\n", mhz);
    }
    else
    {
        printf("Error: Measurement duration too short.\n");
    }

    /* Cleanup */
    if (TimerBase != NULL)  CloseDevice((struct IORequest *) &timerIO);

    return RETURN_OK;
}
