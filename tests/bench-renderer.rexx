/**
 * @file  bench-renderer.rexx
 * @brief Benchmarks DCTelnet rendering, network throughput, and responsiveness on AmigaOS.
 *
 * This ARexx script launches the benchmarks for the renderer specified as an argument, outputs
 * benchmark results as Json and manages the DCTelnet process lifecycle required by them:
 *
 * 1. Benchmarks rendering speed, excluding protocol parsing and network I/O.
 *    Also reports the end-to-end execution duration, including application startup and shutdown:
 *      TimeIt DCTelnet --test-speed
 * 2. Benchmarks network receive throughput, including network I/O, protocol processing
 *    and rendering:
 *      bench-receive-throughput.rexx
 * 3. Benchmarks DCTelnet responsiveness while navigating an ANSI menu:
 *      bench-responsiveness.rexx
 *
 * The receive and responsiveness benchmarks require the ARexx port introduced by commit
 * 7c53f244 ("An ARexx port, and the login macro waits for a text").
 * This change was merged into the v2.0 branch with PR #34 by commit b2d93912.
 *
 * Usage:
 * Build the TimeIt tool once (see tests/timeit.c).
 * Start the Telnet test-server Docker container first (see tests/Dockerfile).
 * Then, from the tests/ folder, run this script
 *
 * @param Renderer  Name of the renderer to benchmark.
 * @param Iteration Number of times to repeat each benchmark.
 * @param NoARexx   Skips the ARexx-driven benchmarks.
 *                  Useful for DCTelnet builds without the ARexx port.
 *
 * @author Bruno FREDERIC
 * @date 2026
 */

/* Keep the counts in sync with bench-responsiveness */
phaseName.1  = 'warmup'
phaseName.2  = 'selectionMovement'
phaseName.3  = 'selectionMovementWithScrolling'
phaseCount.1 =  2
phaseCount.2 = 13
phaseCount.3 =  8
phaseWait.1  = 60
/* 2 seconds, as the maximum response time observed in benchmarks so far was 878 ms (PR56) */
phaseWait.2  =  2
/* The maximum response time observed in benchmarks so far was around 4 992 ms (PR56) */
phaseWait.3  =  6

/* Keep this path in sync with INSTALLDIR in src/Makefile; make install places the binaries used by
 * this script here.
 */
INSTALLDIR  = "installed/DCTelnet"

/* Terminate the PARSE ARG statement with a period so that the last variable receives its value
 * correctly; otherwise, the value is prefixed with a space. */
PARSE ARG Renderer Iteration host port Option .
UPPER Option
IF port = '' | (Option ~= '' & Option ~= 'NOAREXX') THEN DO
    SAY 'Usage: rx bench-renderer <Renderer> <Iteration> <host> <port> [NoARexx]'
    SAY '  NoARexx: skip the ARexx-driven receive-throughput benchmark'
    EXIT 20
END
NoArexx = (Option = 'NOAREXX')

ADDRESS COMMAND


initialDir = PRAGMA(DIRECTORY, INSTALLDIR)

SAY '{ "renderer": "'Renderer'",'

/*
 * 1. Benchmarks rendering speed, excluding protocol parsing and network I/O.
 *    Also reports the end-to-end execution duration, including application startup and shutdown.
 *
 * The rendering benchmark times successive calls by DCTelnet to ConWrite(), processing 4096-byte
 * buffers from tests/test-speed.ans.
 */
SAY ' "renderRuns": ['
DO i = 1 TO Iteration
    CALL WRITECH('STDOUT', '  { ')
    /* Outputs: "renderer": "x", "renderTimeMS": y, "executionDurationMS":z */
    'TimeIt DCTelnet --test-speed' Renderer

    IF i == Iteration THEN SAY ' }'
    ELSE                   SAY ' },'
END
CALL WRITECH('STDOUT', ' ]')

IF ~NoARexx THEN DO
    SAY ' ,'

    LOGMEM = "T:memoryAfterRuns_" || PRAGMA('ID') || ".json"

    /*
     * 2. Benchmarks network receive throughput, including network I/O, protocol processing
     *    and rendering:
     *
     *    This measure the end-to-end time to receive and display tests/test-speed.ans over Telnet,
     *    including network I/O, protocol processing, and rendering.
     */
    SAY ' "receiveRuns": {'
    SAY '  "runs": ['
    /* Launch DCTelnet in the background, detached from the Shell window */
    'RUN >NIL: DCTelnet'

    /* Under KS 2.04, WaitForPort command needs the port name without double quotes */
    'SYS:Rexxc/WaitForPort DCTELNET.1'
    IF rc == 0 THEN DO
        /* Outputs: "receiveTimeMS": x */
        ADDRESS 'REXX' initialDir'/bench-receive-throughput.rexx 'Iteration' 'host' 'port

        /* Log free RAM after the test, before quitting DCTelnet, to track memory usage. */
        'ECHO  >'LOGMEM' "   *"availFastRamBytes*": `Avail FAST`,"'
        'ECHO >>'LOGMEM' "   *"availChipRamBytes*": `Avail CHIP`"'

        ADDRESS 'DCTELNET.1' 'QUIT'

        SAY '  ],'
        SAY '  "memoryAfterRuns": {'
        'TYPE' LOGMEM
        SAY '  }'
    END
    ELSE DO
        SAY '  "receiveTimeMS": null, "error": "bench-renderer.rexx: DCTelnet ARexx port not found"'
        EXIT 20
    END
    SAY ' },'

    /*
     * 3. Benchmarks DCTelnet responsiveness while navigating an ANSI menu.
     */
    SAY ' "responsivenessRuns": {'
    LOGTMP = "T:responsiveness_" || DATE('S') || '_' || COMPRESS(TIME(),':')  || ".json"

    /* Cannot redirect to the same file used by the caller to redirect this script's std output.
       How can 2 separate processes open and write to the same file on Amiga at different times? */
    'RUN >NIL: DCTelnet >'LOGTMP' --bench-responsiveness'

    'SYS:Rexxc/WaitForPort DCTELNET.1'
    IF rc ~= 0 THEN DO
        SAY '  "responseTimeMS": null, "payloadBytes": null, "error": "bench-renderer.rexx: DCTelnet ARexx port not found"'
        EXIT 20
    END

    /* Outputs: "responseTimeMS": x, "payloadBytes": y */
    ADDRESS 'REXX' initialDir'/bench-responsiveness.rexx 'host' 'port

    'ECHO  >'LOGMEM' "   *"availFastRamBytes*": `Avail FAST`,"'
    'ECHO >>'LOGMEM' "   *"availChipRamBytes*": `Avail CHIP`"'

    ADDRESS 'DCTELNET.1' 'QUIT'

    /* Read DCTelnet's redirected standard output from a file because it cannot be captured
        directly from the background process launched by RUN */
    CALL FormatDCTelnetJson LOGTMP

    SAY '  "memoryAfterRuns": {'
    'TYPE' LOGMEM
    SAY '  }'

    'Delete "' || LOGMEM || '" "' || LOGTMP || '" QUIET'
    IF rc ~= 0 THEN SAY 'Could not delete:' LOGMEM LOGTMP

    SAY ' }'
END

SAY '}'  /* Close the item opened by { "renderer": (...) */

dummy=PRAGMA(DIRECTORY, initialDir)
EXIT

/**
 * @brief Split DCTelnet's measurement sequence into JSON arrays by phase and write them to stdout
 *
 * @param logFile Path to the output file produced by DCTelnet --bench-responsiveness
 *
 * Retries opening the file every 200 ms for approximately 5 seconds,
 * as DCTelnet may need time to exit and release its output file.
 *
 * Exits the script with code 20 if the file cannot be read
 *                            10 if the measurements are invalid.
 */
FormatDCTelnetJson:
    PROCEDURE EXPOSE phaseName. phaseCount. phaseWait.
    PARSE ARG logFile

    CALL EnsureRexxSupport

    isOpen = OPEN('filehandle', logFile, 'R')
    IF ~isOpen THEN DO

        DO attempt = 1 TO 25
            CALL DELAY 10
            isOpen = OPEN('filehandle', logFile, 'R')
            IF isOpen THEN LEAVE
        END
    END

    IF ~isOpen THEN DO
        SAY 'Cannot open temporary log after 5 seconds:' logFile
        EXIT 20
    END

    DO phase = 1 TO 3
        SAY '  "' || phaseName.phase || '": ['
        DO i = 1 TO phaseCount.phase
            IF EOF('filehandle') THEN DO
                CALL CLOSE('filehandle')
                SAY 'Not enough measurements in temporary log' logFile
                EXIT 10
            END

            line = READLN('filehandle')
            wrongPrefix   = LEFT(line, LENGTH('"responseTimeMS": ')) ~= '"responseTimeMS": '
            missingBytes  = POS(', "payloadBytes": ', line) = 0
            trailingComma = RIGHT(line, 1) = ','
            IF wrongPrefix | missingBytes | trailingComma THEN DO
                CALL CLOSE('filehandle')
                SAY 'Unexpected measurement in temporary log' logFile
                EXIT 10
            END

            /* Catch responseTimeMS values that exceed the configured phase wait time. */
            PARSE VAR line '"responseTimeMS": ' responseTime ', "payloadBytes": ' .
            responseTime = STRIP(responseTime)
            IF ~DATATYPE(responseTime, 'W') | responseTime >= phaseWait.phase * 1000 THEN DO
                CALL CLOSE('filehandle')
                SAY 'Response time exceeded the configured wait for phase' phaseName.phase
                SAY 'Measured:' responseTime 'ms; wait limit:' phaseWait.phase * 1000 'ms'
                SAY 'Consider increasing the phase wait time in the script.'
                EXIT 10
            END

            IF i = phaseCount.phase THEN SAY '   { ' || line || ' }'
            ELSE                         SAY '   { ' || line || ' },'
        END

        SAY '  ],'
    END

    /* EOF is only set after a read attempts to pass the end of the file. */
    IF LENGTH(READCH('filehandle', 1)) > 0 THEN DO
        CALL CLOSE('filehandle')
        SAY 'Too many measurements in temporary log' logFile
        EXIT 10
    END

    CALL CLOSE('filehandle')
    RETURN


EnsureRexxSupport:
    PROCEDURE
    IF ~SHOW('L', 'rexxsupport.library') THEN DO
        IF ~ADDLIB('rexxsupport.library', 0, -30, 0) THEN DO
            SAY 'Cannot register rexxsupport.library'
            EXIT 20
        END
    END
    RETURN