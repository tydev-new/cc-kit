      *****************************************************************
      * Claim transaction record. Extracted to records/claims.csv.
      * LOSS-DATE and FILED-DATE are YYYYMMDD on the mainframe.
      * AMOUNT is signed implied-decimal, two digits after the point
      * (PIC S9(7)V99), so 000185000 means 1850.00 dollars.
      * STATUS: P=paid, D=denied, H=held, O=open.
      *****************************************************************
       01  CLAIM-REC.
           05  CLM-ID              PIC X(10).
           05  CLM-POLICY-NO       PIC X(10).
           05  CLM-LOSS-DATE       PIC X(8).
           05  CLM-FILED-DATE      PIC X(8).
           05  CLM-COVERAGE        PIC X(4).
           05  CLM-AMOUNT          PIC S9(7)V99.
           05  CLM-STATUS          PIC X(1).
           05  CLM-DECISION-DATE   PIC X(8).
           05  CLM-PAID-AMOUNT     PIC S9(7)V99.
           05  CLM-APPEAL-OUTCOME  PIC X(12).
