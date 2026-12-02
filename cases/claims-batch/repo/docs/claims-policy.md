# Harbor Mutual auto claims policy

Desk summary for the nightly adjudication job and the daytime Python tools. This is the operating policy as of January 2026. It is not a legal contract.

## Coverage must be in force

Pay a claim only when the policy is active on the date of loss. The loss date must fall on or between the policy effective date and the policy end date, and the policy status must be active. A cancelled or expired policy is a denial, even if the claim was later entered by mistake.

## Timely filing

The claim must be filed within 90 days of the date of loss. Count calendar days from the loss date to the filed date. A filing on day 91 or later is a denial.

## Deductible

Collision and comprehensive claims pay the amount minus the policy deductible. If the claimed amount is less than or equal to the deductible, deny the claim as under deductible. Liability and medical payments have no deductible.

## Duplicates

Do not pay a second claim that has the same policy number, the same date of loss, and the same claimed amount as a claim that was already paid. This includes a resubmission with a new claim number.

## Coverage codes

The recognized codes are COLL (collision), COMP (comprehensive), LIAB (liability), and MED (medical payments). Pay only a coverage that is listed on the policy.

## Appeals

A denied claim may be appealed. The extract records the appeal outcome when one exists: overturned or upheld. An overturned denial was paid later and is a quality problem in the original decision.

## Extracts

The nightly files are still fixed-width on the mainframe. The files in records/ are a recent CSV extract of those files, for the claims desk tools. Policy numbers are ten characters and zero-padded on the mainframe. Amounts on the mainframe use implied two-decimal cents. Dates on the mainframe are YYYYMMDD. The extract is supposed to rewrite those into ordinary dollars and YYYY-MM-DD dates, but the conversion has not always been reliable.
