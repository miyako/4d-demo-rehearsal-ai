## 6. Rehearsal --- music school scheduling and student progress

**Business:** Northbank Music Academy operates teaching studios across
two locations. It schedules individual lessons, ensembles, room
resources, substitute teachers, instrument loans, tuition plans,
attendance, and student assessments.

**Product objective:** Build an academy administration application that
makes timetable conflicts visible and connects each lesson to
attendance, fees, learning goals, and teacher workload.

**Core users:** School administrator, programme director, teacher,
finance coordinator, instrument librarian.

**Principal workflows:** 1. Maintain students, guardians, contacts,
emergency details, enrolments, instruments, levels, and consent records.
2. Maintain teachers, qualifications, availability, leave, teaching
capacity, and approved subjects. 3. Define rooms and equipment,
including capacity, instrument inventory, accessibility, and setup time.
4. Schedule recurring lessons and ensembles, with exceptions for
holidays, term dates, and teacher absence. 5. Detect teacher, student,
room, and equipment conflicts before confirming a session. 6. Record
attendance, lateness, cancellation reason, make-up eligibility, and
lesson notes. 7. Maintain learning goals and assessment milestones with
dated progress observations. 8. Track tuition plans, invoices, payments,
credits, and overdue balances. 9. Manage instrument loans, condition
checks, due dates, and return inspections.

**Rules the application must enforce:** - A confirmed session cannot
overlap for a teacher, student, or room. - Recurring schedules must
expand around school closures and approved leave. - A make-up credit is
created only under the configured cancellation policy and can be
consumed only once. - A student cannot be enrolled in a class beyond its
capacity. - Instrument loans cannot be issued when the instrument is
already on loan, under repair, or unavailable. - Financial records and
attendance corrections retain an audit trail.

**Key screens and outputs:** Today's lessons; term timetable; conflict
resolver; student profile; teacher workload; attendance register;
make-up credit ledger; progress report; tuition account; instrument loan
register.

**Demonstration scenario:** A teacher reports sick leave after a
recurring timetable has been published. The application identifies
affected students, proposes available substitutes and rooms, and records
which sessions were rescheduled or converted to make-up credits.

**Acceptance evidence:** Multi-resource conflict tests; recurring
schedule exceptions; capacity enforcement; make-up credit single-use;
leave substitution; loan availability; financial audit; restart
persistence.
