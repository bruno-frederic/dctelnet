/**
 * @file  bench-responsiveness.rexx
 * @brief run on the Amiga to benchmark DCTelnet's responsiveness while navigating an ANSI menu
 *
 * This ARexx script controls an already-running DCTelnet process through its active ARexx
 * port DCTELNET.1, connects to the Telnet test-server Docker container, runs its
 * bench-responsiveness.sh script and navigates its ANSI menu to measure response times.
 * It outputs benchmark results as Json.
 *
 * This automated benchmark requires the ARexx port introduced by commit 7c53f244
 * ("An ARexx port, and the login macro waits for a text").
 * This change was merged into the v2.0 branch with PR #34 by commit b2d93912.
 *
 * Usage:
 * Start the Telnet test-server Docker container first (see tests/Dockerfile).
 * DCTelnet must be running, with its ARexx port active at DCTELNET.1
 * Then, run this script
 *
 * If both @a name and @a pass are specified, the script waits for the login and password prompts
 * from the Telnet server before sending them.
 * If omitted, the script sends the benchmark command directly.
 *
 * @param name     Optional login name.
 * @param password Optional password.
 *
 * @author Bruno FREDERIC
 * @date 2026
 */

/* Keep the counts in sync with bench-renderer.rexx */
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


/* WAITFOR returns 10 sometimes, which is the default FAILAT level: raise it so that ARexx does not
 * display "Command returned 10" and the script reports the error with its own message. */
OPTIONS FAILAT 11
OPTIONS RESULTS
PARSE ARG host port name password .
IF host = '' THEN DO
    SAY 'Usage: rx bench-responsiveness <host> <port> [<name> <password>]'
    EXIT 20
END

IF ( ~SHOW( 'P', 'DCTELNET.1') ) THEN
    CALL WarnAndExit "bench-responsiveness.rexx: DCTelnet ARexx port not found"

ADDRESS 'DCTELNET.1'

'CONNECT' host port

/* Receiving the awaited prompt confirms the network connection */
IF name ~= '' & password  ~= ''
THEN DO
    'WAITFOR "login:" 30'
    IF rc ~= 0 THEN CALL WarnAndExit "No name prompt!"
    'SENDLN "'name'"'

    'WAITFOR "Password:" 30'
    IF rc ~= 0 THEN CALL WarnAndExit "No password prompt!"
    'SENDLN "'password'"'
END

/* GETSTATUS before WAITFOR:
   without it, the first WAITFOR failed about 1 time out of 10 (cause not identified) */
'GETSTATUS'
statusBefore = result

/* Wait for the shell prompt */
'WAITFOR ":~$ " 30'
IF rc ~= 0 THEN DO
    returnCode = rc
    msg = 'WAITFOR failed, rc='returnCode', statusBefore='statusBefore
    CALL WarnAndExit msg
    /* Without the GETSTATUS above, the first WAITFOR sometimes failed and a second one was needed*/
    /*
    'WAITFOR ":~$ " 30'
    IF rc ~= 0 THEN CALL WarnAndExit "No shell prompt!"
    */
END

/* Phase 1: warmup */

/* After each SEND/SENDLN, DCTelnet --response-time will output: "time_ms": xxx, "bytes": yyy */

/*
 * Verify the terminal dimensions so all benchmarks use consistent dimensions.
 * Note: Xem returns 31 Lines other renderer 32 Lines
 */
'SENDLN "echo Columns: $COLUMNS, Lines: $LINES"'
'WAITFOR "Columns: 80, Lines: 3" 30'
IF rc ~= 0 THEN CALL WarnAndExit 'Erreur Terminal Dimensions, RC='rc

/* Launch the menu on the server */
'SENDLN "./bench-responsiveness.sh"'
'WAITFOR "Cancel" ' || phaseWait.1
IF rc ~= 0 THEN CALL WarnAndExit 'Erreur WAITFOR, RC='rc

ADDRESS COMMAND 'Wait 2 SECS'

/* Phase 2: selection_movement */

DO i = 1 TO phaseCount.2
    'SEND \e[B'
    IF rc ~= 0 THEN CALL WarnAndExit 'Erreur SEND, RC='rc

    /* Use a fixed delay to avoid affecting DCTelnet's main loop with the ARexx WAITFOR command. */
    ADDRESS COMMAND 'Wait ' || phaseWait.2 || ' SECS'
END

/* Phase 3: selection_movement_with_scrolling */

DO i = 1 TO phaseCount.3
    'SEND \e[B'
    IF rc ~= 0 THEN CALL WarnAndExit 'Erreur SEND, RC='rc

    ADDRESS COMMAND 'Wait ' || phaseWait.3 || ' SECS'
END

'DISCONNECT'

EXIT

WarnAndExit:
    PROCEDURE
    PARSE ARG msg

    SAY '"responseTimeMS": null, "payloadBytes": null, "error": "'msg'"'

    IF ( SHOW( 'P', 'DCTELNET.1') ) THEN DO
        ADDRESS 'DCTELNET.1' 'DISCONNECT'
    END

    EXIT 10