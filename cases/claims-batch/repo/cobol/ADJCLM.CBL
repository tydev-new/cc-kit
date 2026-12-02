      *****************************************************************
      * ADJCLM: Harbor Mutual nightly claims adjudication.
      * Reads the daily claims file, looks up the policy master, and
      * writes a payment or an exception. Rules are also described in
      * docs/claims-policy.md. The Python package harbor is a partial
      * port used by the claims desk during the day.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJCLM.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT POL-FILE ASSIGN TO POLFILE
               ORGANIZATION IS SEQUENTIAL.
           SELECT CLM-FILE ASSIGN TO CLMFILE
               ORGANIZATION IS SEQUENTIAL.
           SELECT PAY-FILE ASSIGN TO PAYFILE
               ORGANIZATION IS SEQUENTIAL.
           SELECT EXC-FILE ASSIGN TO EXCFILE
               ORGANIZATION IS SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  POL-FILE.
       COPY POLREC.
       FD  CLM-FILE.
       COPY CLMREC.
       FD  PAY-FILE.
       01  PAY-REC                     PIC X(80).
       FD  EXC-FILE.
       01  EXC-REC                     PIC X(80).

       WORKING-STORAGE SECTION.
       01  WS-EOF-CLM                  PIC X VALUE 'N'.
       01  WS-DAYS-TO-FILE             PIC 9(4) VALUE 0.
       01  WS-PAY-NET                  PIC S9(7)V99 VALUE 0.
       01  WS-FOUND                    PIC X VALUE 'N'.
       01  WS-DUP                      PIC X VALUE 'N'.
      * Paid-this-run table. Only claims paid in this job are checked.
      * Already-posted payments from earlier jobs are not in this table.
       01  WS-PAID-TABLE.
           05  WS-PAID-COUNT           PIC 9(4) VALUE 0.
           05  WS-PAID-ENTRY OCCURS 500 TIMES.
               10  WS-PAID-POL         PIC X(10).
               10  WS-PAID-LOSS        PIC X(8).
               10  WS-PAID-AMT         PIC S9(7)V99.
       01  WS-POL-TABLE.
           05  WS-POL-COUNT            PIC 9(4) VALUE 0.
           05  WS-POL-ENTRY OCCURS 200 TIMES.
               10  WS-T-POL-NO         PIC X(10).
               10  WS-T-EFF            PIC X(8).
               10  WS-T-END            PIC X(8).
               10  WS-T-STATUS         PIC X(1).
               10  WS-T-DED            PIC S9(5)V99.
               10  WS-T-COVS           PIC X(20).
       01  WS-I                        PIC 9(4) VALUE 0.
       01  WS-CUR-POL.
           05  WS-C-POL-NO             PIC X(10).
           05  WS-C-EFF                PIC X(8).
           05  WS-C-END                PIC X(8).
           05  WS-C-STATUS             PIC X(1).
           05  WS-C-DED                PIC S9(5)V99.
           05  WS-C-COVS               PIC X(20).

       PROCEDURE DIVISION.
       MAIN.
           PERFORM 0100-LOAD-POLICIES
           OPEN INPUT CLM-FILE
           OPEN OUTPUT PAY-FILE
           OPEN OUTPUT EXC-FILE
           PERFORM UNTIL WS-EOF-CLM = 'Y'
               READ CLM-FILE
                   AT END
                       MOVE 'Y' TO WS-EOF-CLM
                   NOT AT END
                       PERFORM 1000-ADJUDICATE
               END-READ
           END-PERFORM
           CLOSE CLM-FILE PAY-FILE EXC-FILE
           STOP RUN.

       0100-LOAD-POLICIES.
           OPEN INPUT POL-FILE
           PERFORM UNTIL 1 = 0
               READ POL-FILE
                   AT END
                       EXIT PERFORM
                   NOT AT END
                       ADD 1 TO WS-POL-COUNT
                       MOVE POL-NO         TO WS-T-POL-NO (WS-POL-COUNT)
                       MOVE POL-EFFECTIVE  TO WS-T-EFF    (WS-POL-COUNT)
                       MOVE POL-END-DATE   TO WS-T-END    (WS-POL-COUNT)
                       MOVE POL-STATUS     TO WS-T-STATUS (WS-POL-COUNT)
                       MOVE POL-DEDUCTIBLE TO WS-T-DED    (WS-POL-COUNT)
                       MOVE POL-COVERAGES  TO WS-T-COVS   (WS-POL-COUNT)
               END-READ
           END-PERFORM
           CLOSE POL-FILE.

       1000-ADJUDICATE.
           PERFORM 1100-LOOKUP-POLICY
           IF WS-FOUND = 'N'
               MOVE 'HOLD UNKNOWN POLICY' TO EXC-REC
               WRITE EXC-REC
               EXIT PARAGRAPH
           END-IF
      * Coverage must be in force on the date of loss.
           IF WS-C-STATUS NOT = 'A'
              OR CLM-LOSS-DATE < WS-C-EFF
              OR CLM-LOSS-DATE > WS-C-END
               MOVE 'DENY NOT IN FORCE' TO EXC-REC
               WRITE EXC-REC
               EXIT PARAGRAPH
           END-IF
      * Timely filing: filed date minus loss date must be 90 days or less.
           COMPUTE WS-DAYS-TO-FILE =
               FUNCTION INTEGER-OF-DATE(CLM-FILED-DATE)
             - FUNCTION INTEGER-OF-DATE(CLM-LOSS-DATE)
           IF WS-DAYS-TO-FILE > 90
               MOVE 'DENY LATE FILING' TO EXC-REC
               WRITE EXC-REC
               EXIT PARAGRAPH
           END-IF
           PERFORM 2000-DUP-CHECK
           IF WS-DUP = 'Y'
               MOVE 'DENY DUPLICATE' TO EXC-REC
               WRITE EXC-REC
               EXIT PARAGRAPH
           END-IF
           MOVE CLM-AMOUNT TO WS-PAY-NET
           IF CLM-COVERAGE = 'COLL' OR CLM-COVERAGE = 'COMP'
               IF CLM-AMOUNT <= WS-C-DED
                   MOVE 'DENY UNDER DEDUCTIBLE' TO EXC-REC
                   WRITE EXC-REC
                   EXIT PARAGRAPH
               END-IF
               SUBTRACT WS-C-DED FROM WS-PAY-NET
           END-IF
           MOVE 'PAY' TO PAY-REC
           WRITE PAY-REC
           ADD 1 TO WS-PAID-COUNT
           MOVE CLM-POLICY-NO TO WS-PAID-POL (WS-PAID-COUNT)
           MOVE CLM-LOSS-DATE TO WS-PAID-LOSS (WS-PAID-COUNT)
           MOVE CLM-AMOUNT    TO WS-PAID-AMT  (WS-PAID-COUNT).

       1100-LOOKUP-POLICY.
           MOVE 'N' TO WS-FOUND
           PERFORM VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > WS-POL-COUNT OR WS-FOUND = 'Y'
               IF WS-T-POL-NO (WS-I) = CLM-POLICY-NO
                   MOVE WS-T-POL-NO  (WS-I) TO WS-C-POL-NO
                   MOVE WS-T-EFF     (WS-I) TO WS-C-EFF
                   MOVE WS-T-END     (WS-I) TO WS-C-END
                   MOVE WS-T-STATUS  (WS-I) TO WS-C-STATUS
                   MOVE WS-T-DED     (WS-I) TO WS-C-DED
                   MOVE WS-T-COVS    (WS-I) TO WS-C-COVS
                   MOVE 'Y' TO WS-FOUND
               END-IF
           END-PERFORM.

       2000-DUP-CHECK.
      * Only compares against payments written earlier in this same job.
      * It does not read PAYFILE history from prior nights.
           MOVE 'N' TO WS-DUP
           PERFORM VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > WS-PAID-COUNT OR WS-DUP = 'Y'
               IF WS-PAID-POL (WS-I) = CLM-POLICY-NO
                  AND WS-PAID-LOSS (WS-I) = CLM-LOSS-DATE
                  AND WS-PAID-AMT  (WS-I) = CLM-AMOUNT
                   MOVE 'Y' TO WS-DUP
               END-IF
           END-PERFORM.
