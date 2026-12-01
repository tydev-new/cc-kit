      *****************************************************************
      * Policy master record. Extracted to records/policies.csv.
      * POLICY-NO is zero-padded to 10 characters.
      * POL-STATUS: A=active, C=cancelled or expired.
      * POL-COVERAGES is a space-separated list in the extract:
      * COLL, COMP, LIAB, MED.
      *****************************************************************
       01  POLICY-REC.
           05  POL-NO              PIC X(10).
           05  POL-EFFECTIVE       PIC X(8).
           05  POL-END-DATE        PIC X(8).
           05  POL-STATUS          PIC X(1).
           05  POL-DEDUCTIBLE      PIC S9(5)V99.
           05  POL-COVERAGES       PIC X(20).
