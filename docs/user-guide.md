# User guide

## Open

Open `Project/Rehearsal.4DProject` in 4D 21.3 LTS. On startup the desk seeds itself once, when there are no pupils. It does not wipe data you have added. Use Academy > Reset demonstration and type `RESET` to rebuild the sample.

The academy date in Preferences is `2027-01-19` unless you change it. That is a Tuesday in the published term.

## Today

The week strip counts lessons from the data file. Mark present or no-show on the selected lesson. A no-show does not create a credit. Refresh external calls the three public APIs and writes the result on the status line. Export PDFs writes three native documents under `docs/documents`.

## Term

The first fortnight of Spring 2027. Half term, 15–19 February, has no lessons.

## Leave

Report sick leave records Helena Voss from 19 to 21 January. Select Ami Okonkwo and assign the substitute. Select Noah Berg and issue a make-up credit, or reschedule. Printing the substitution pack does not itself change the timetable.

## Attendance, accounts, search

Attendance corrections append a row. Accounts can take £20 or adjust by −£5 if the balance allows. Search matches pupils, teachers, lessons, and instruments.

## Tutorial

Academy > Guided tutorial walks the same sick-leave path. Doing a step twice is safe: the leave, the substitute, and the credit use idempotency keys.
