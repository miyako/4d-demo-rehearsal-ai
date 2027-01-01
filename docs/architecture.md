# Architecture

Northbank Rehearsal is a native 4D 21.3 LTS desktop project. The interface is a project form. The rules live in classes. ORDA is the only data API.

## Layers

- Catalog: `Project/Sources/catalog.4DCatalog`. Thirty-five tables. Optional foreign keys that may be zero (`seriesID`, `originalTeacherID`, a closure that applies to every house) are not relations, so a zero does not fail integrity checks.
- Domain services: `ScheduleService`, `LeaveService`, `AttendanceService`, `MakeupService`, `EnrolmentService`, `LoanService`, `FinanceService`.
- Edges: `ExternalService` for HTTP, `DocumentService` for native print forms, `PreferencesManager` for a JSON file outside the data file, `SearchService`, `DemoDataSeeder`, `AcademyTests`.
- Presentation: `WorkbenchViewModel` and `TutorialController`. Form methods navigate and call the view model. They do not reimplement conflict rules.

## Time

Lesson times are integer minutes from midnight. 4D time fields are not used. Overlap tests are parenthesized because 4D arithmetic is left to right.

## Transactions

Confirming a lesson, assigning a substitute, rescheduling, issuing a credit, recording attendance, taking a payment, and issuing a loan each open a transaction and cancel it if any save fails. A rejected confirmation does not leave a session row. `insertSession` does not open its own transaction, so a reschedule can wrap the insert.

## Occupancy

A lesson occupies a teacher, a pupil, and a room when its status is Confirmed, InProgress, or Completed. Room occupancy includes the room's setup minutes. A weekly minute cap of zero means unlimited.

## Preferences

`Folder(fk user preferences folder)/NorthbankRehearsal/preferences.json`. The academy date defaults to 19 January 2027 so Today is not empty. Print forms use fixed ink and brass colours so a theme change does not alter an issued PDF.
