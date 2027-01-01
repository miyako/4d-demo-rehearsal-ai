# Domain

Northbank Music Academy teaches at two houses: Riverside House and Hill House. A pupil belongs to a house. A teacher has a home house, a weekly minute cap, and approved subjects. A room has a capacity, a setup gap, a piano flag, an accessibility flag, and an outdoor flag.

## Schedule

A term has a start and an end. A published series is a weekly lesson: subject, teacher, room, weekday, and start and end minutes. Expansion writes one confirmed session per matching date, and skips a date when the house is closed or the teacher has approved leave. Closures with location zero apply to both houses.

A session has seats. An individual series seats one pupil. An ensemble series seats every active member. Capacity is the room capacity unless the session sets its own.

## Leave

Sick leave is an approved range. The resolver lists confirmed lessons in that range, the pupils, qualified teachers who are free and inside their weekly cap, and rooms that fit the group and any access need. Applying a substitute, a reschedule, or a make-up credit is a separate confirmation. The same idempotency key does not create a second leave.

## Credits

The active policy issues one credit when the teacher cancels, or when the pupil cancels with at least the notice hours. A no-show does not. A credit is single-use and expires after `creditValidDays`.

## Money and instruments

An invoice has lines. A correction adds a line and a ledger row. It does not delete the original line. A payment that exceeds the balance is refused and writes nothing. An instrument can be loaned only when its status is Available. Repair, Unavailable, and OnLoan are refused.

## Audit

Attendance corrections append a row and leave the original. Ledger entries and the audit trail record the actor and the before and after state.
