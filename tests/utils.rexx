/**
 * @file utils.rexx
 * @brief Hybrid utility library for AmigaShell and ARexx scripts.
 * @details Provides reusable routines (binary file comparison, compact
 *          timestamps) callable either as one-liner commands via RX from
 *          AmigaShell or directly as external functions from other ARexx scripts.
 *
 * @usage
 *   From AmigaShell:
 *     RX utils <FUNCTION> [ARGUMENTS]
 *   From ARexx (prefix the call with the path to utils.rexx if it is not in the current directory):
 *     result = utils('<FUNCTION>' [, '<ARGUMENTS>'])
 *
 * @return
 *   When called as an ARexx function: returns the string or numeric result directly.
 *   When called as a Shell command: outputs string results to STDOUT and sets RC:
 *     0  - Success / Identical
 *     5  - Warning / Different
 *     10 - Error (e.g., file not found)
 *     20 - Fatal error (unknown function)
 *
 * @author Bruno FREDERIC
 * @date 2026
 */

PARSE SOURCE calltype .
PARSE ARG func args
func = UPPER(STRIP(func))
args = STRIP(args)

/* Allow passing arguments either as a single comma-separated string
   or as a second ARexx function parameter: utils('CMP', 'f1,f2') */
IF ARG() >= 2 & args = '' THEN args = STRIP(ARG(2))

SELECT
    WHEN func = 'CMP'       THEN res = Func_Cmp(args)
    WHEN func = 'TIMESTAMP' THEN res = Func_TimeStamp()
    WHEN func = 'VERSION'   THEN res = Func_Version(args)
    OTHERWISE DO
        SAY 'Error: unknown function ('func')'
        EXIT 20
    END
END

/* If called as an ARexx function, return the value directly.
   If called as a Shell command, output if it is a string and return the RC code. */
IF calltype = 'FUNCTION' THEN RETURN res
ELSE DO
    IF ~DATATYPE(res, 'W') THEN DO
        SAY res
        EXIT 0
    END
    ELSE EXIT res
END

/**
 * @brief Performs a strict byte-by-byte binary comparison of two files (like Unix cmp).
 *
 * @details Reads both files in 32 KB chunks for fast comparison on AmigaOS.
 *
 * @param f1 Path to the first file (comma-separated in caller string).
 * @param f2 Path to the second file.
 *
 * @return  0 if files are strictly identical
 *          5  (WARN) if different
 *         10 (ERROR) if a file cannot be opened.
 */
Func_Cmp: PROCEDURE
    PARSE ARG f1 ',' f2
    f1 = STRIP(STRIP(f1), 'B', '"')
    f2 = STRIP(STRIP(f2), 'B', '"')

    IF ~OPEN('a', f1, 'R') THEN RETURN 10
    IF ~OPEN('b', f2, 'R') THEN DO
        CALL CLOSE('a')
        RETURN 10
    END

    same = 1
    DO WHILE ~EOF('a') | ~EOF('b')
        IF READCH('a', 32768) ~== READCH('b', 32768) THEN DO
            same = 0
            LEAVE
        END
    END

    CALL CLOSE('a')
    CALL CLOSE('b')

    IF same THEN RETURN 0
    ELSE RETURN 5

/**
 * @brief Generates the current system date and time as a compact timestamp.
 *
 * @details Formats the timestamp as YYYYMMDD_HHMMSS.
 *
 * @return Formatted timestamp string (e.g., "20261201_103100").
 */
Func_TimeStamp: PROCEDURE
    RETURN DATE('S')'_'COMPRESS(TIME(), ':')

/**
 * @brief Searches for the "$VER:" string inside a binary file and returns the version string.
 *
 * @details Reads the file in 32 KB chunks while preserving chunk boundary overlap
 *          so split tags are not missed.
 *
 * @param filename Path to the target binary file.
 *
 * @return Extracted version string (first occurrence found),
 *          5 (WARN) if "$VER:" was not found,
 *         10 (ERROR) if the file is missing or cannot be opened.
 */
Func_Version: PROCEDURE
    PARSE ARG filename
    filename = STRIP(STRIP(filename), 'B', '"')

    IF filename = '' | ~EXISTS(filename) THEN RETURN 10
    IF ~OPEN('binfile', filename, 'R') THEN RETURN 10

    tag = '$VER:'
    taglen = LENGTH(tag)
    chunksize = 32768
    overlap = taglen - 1
    carry = ''
    verstr = ''
    found = 0

    DO WHILE ~EOF('binfile')
        chunk = READCH('binfile', chunksize)
        IF chunk = '' THEN LEAVE

        buf = carry || chunk
        idx = INDEX(buf, tag)

        IF idx > 0 THEN DO
            rest = SUBSTR(buf, idx + taglen)

            /* Ensure the full version line is available if near the end of buffer */
            IF ~EOF('binfile') & LENGTH(rest) < 256 THEN
                rest = rest || READCH('binfile', 256)

            /* Stop at end of line (LF / CR), null byte ('00'x), or non-printable byte */
            DO i = 1 TO LENGTH(rest)
                ch = SUBSTR(rest, i, 1)
                code = C2D(ch)
                IF code = 0 | code = 10 | code = 13 THEN LEAVE
                IF (code >= 32 & code <= 126) | (code >= 160 & code <= 255) THEN
                    verstr = verstr || ch
                ELSE
                    LEAVE
            END

            verstr = STRIP(verstr, 'L')
            found = 1
            LEAVE
        END

        /* Keep tail of buffer in case $VER: is split across two chunks */
        IF LENGTH(buf) > overlap THEN
            carry = RIGHT(buf, overlap)
        ELSE
            carry = buf
    END

    CALL CLOSE('binfile')

    IF found THEN RETURN verstr
    ELSE RETURN 5
