/**
 * @file  bench-receive-throughput.rexx
 * @brief run on the Amiga to benchmark DCTelnet's network receive throughput,
 *        including network I/O, protocol processing and rendering
 *
 * This ARexx script controls an already-running DCTelnet process through its active ARexx
 * port DCTELNET.1, connects to the Telnet test-server Docker container and runs its
 * bench-throughput.sh script to measure network receive throughput, including network I/O,
 * protocol processing and rendering.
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

/* WAITFOR returns 10 sometimes, which is the default FAILAT level: raise it so that ARexx does not
 * display "Command returned 10" and the script reports the error with its own message. */
OPTIONS FAILAT 11
OPTIONS RESULTS
PARSE ARG Iteration host port name password .
IF host = '' THEN DO
    SAY 'Usage: rx bench-receive-throughput <Iteration> <host> <port> [<name> <password>]'
    EXIT 20
END

IF ( ~SHOW( 'P', 'DCTELNET.1') ) THEN
    CALL WarnAndExit "bench-receive-throughput.rexx: DCTelnet ARexx port not found"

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

DO i = 1 TO Iteration
    CALL WRITECH('STDOUT', '   { ')
    /* Start the test and wait for it to finish. The shell prompt reappearing confirms that the test
     * has completed. Benchmark runs, particularly with PR56, have sometimes taken over 60 seconds,
     * so the WAITFOR timeout must allow for longer runs. */
    dummy = TIME('R')
    'SENDLN "cat ~/test-speed.ans"'
    'WAITFOR ":~$ " 120'
    elapsed = TRUNC(TIME('E') * 1000)
    IF rc ~= 0 THEN CALL WarnAndExit "No shell prompt after end of test!"

    CALL WRITECH('STDOUT', '"receiveTimeMS": 'elapsed)

    IF i == Iteration THEN SAY ' }'
    ELSE                   SAY ' },'
END

'DISCONNECT'

EXIT

WarnAndExit:
    PROCEDURE
    PARSE ARG msg

    SAY '"receiveTimeMS": null, "error": "'msg'"'

    IF ( SHOW( 'P', 'DCTELNET.1') ) THEN DO
        ADDRESS 'DCTELNET.1' 'DISCONNECT'
    END

    EXIT 10