# Northbank Rehearsal

Native 4D 21.3 LTS desktop application for Northbank Music Academy: two houses, published lessons, ensembles, rooms, substitutes, instrument loans, tuition, attendance, and assessments.

Featured site: [https://miyako.github.io/4d-demo-rehearsal-ai/](https://miyako.github.io/4d-demo-rehearsal-ai/)

Executive brochure: [site/public/downloads/northbank-brochure.pdf](site/public/downloads/northbank-brochure.pdf) (also linked from the site).

## What the desk does

- Publishes recurring lessons around half term, approved leave, and house closures.
- Refuses overlapping confirmed lessons for a teacher, a pupil, or a room, including room setup time. A rejected write leaves no row.
- Holds ensemble capacity, single-use make-up credits, and loan availability.
- Keeps attendance corrections and financial adjustments as an audit trail.
- Searches pupils, teachers, lessons, and instruments without a network.
- Writes native progress, tuition, and substitution PDFs.

Holiday, geocoding, and weather lookups are advisory. The timetable does not depend on them.

## Walkthrough

The academy date is 19 January 2027. The published week is already in the file. Helena Voss is not yet on leave.

1. Open `Project/Rehearsal.4DProject` in 4D 21.3 LTS. The desk seeds itself once.
2. Today shows Ami Okonkwo at 16:00 with Helena in RIV-P1, Theo Marin with James Okonkwo, and Noah Berg at 17:00 with Helena.
3. Leave, then Report sick leave. Helena, 19–21 January. The same report again does not duplicate the leave.
4. The leave page lists Ami, Noah, and Leila Shah, with teachers who are qualified, not away, under their weekly cap, and free.
5. Assign Marcus Adeyemi to Ami, or issue Noah one make-up credit. A no-show does not create a credit. The credit cannot be used twice.
6. Print substitution pack writes a PDF. Printing does not move the lesson.

Academy, Guided tutorial walks the same path. Academy, Reset demonstration, then type `RESET`, rebuilds the sample.

## Runtime captures

These files were written by `FORM SCREENSHOT` in 4D 21.3 LTS after the demonstration data was loaded. They are not static form previews and not generated art.

![Today at the academy, runtime capture](docs/evidence/screenshots/runtime-today.png)

![Published fortnight, runtime capture](docs/evidence/screenshots/runtime-term.png)

![Helena's sick leave, runtime capture](docs/evidence/screenshots/runtime-leave.png)

Generated illustrations used on the site and the brochure cover are in `site/public/images/`. They are labeled there as generated art.

## Acceptance

From the repository root, with 4D 21.3 LTS installed at `/Applications/4D 21.3 LTS (100719)/`:

```sh
./scripts/verify.sh
```

Last run on this machine, 2027-01-01:

- Catalog validated against the local DTD (the remote SYSTEM id warns, then the local DTD is used).
- Compile: success, 0 errors, 347 warnings. The warnings are undeclared class properties (`This.util` and the same pattern), `isError: false`.
- Acceptance: 15/15 passed in 321 ms. Evidence: `docs/evidence/acceptance-results.json`.
- Native PDFs: `docs/documents/northbank-progress-S-AMI.pdf`, `northbank-tuition-INV-AMI-SPR.pdf`, `northbank-substitution-T-HELENA.pdf`.
- Persistence: a session written before quit was present after a new tool4d process, then removed.

Do not treat an earlier run as this tree. That command is the one that matches the week-strip fix and the forms in this commit.

## Limits

See [docs/limitations.md](docs/limitations.md). Short version: one desktop file, no multi-user server, no travel time between houses, and the week is a counted text strip because a picture chart did not render under tool4d.

## Documents

- [Architecture](docs/architecture.md)
- [Domain](docs/domain.md)
- [Design rationale](docs/design-rationale.md)
- [API notes](docs/api-notes.md)
- [User guide](docs/user-guide.md)

<!-- TELEMETRY_START -->
## Telemetry

This block is the implementation session only. A coordinator may append its own figures below the same markers. Do not treat a blank as zero.

| Item | Value |
| --- | --- |
| Wall-clock start | 2027-01-01 14:16 JST |
| Wall-clock through publish | 2027-01-01 14:53 JST (commit and push; Pages deploy follows the workflow) |
| Model | Grok 4.7 (`grok-4.7`) |
| API calls | Unknown. `session_usage` returned no rows for session `f80987ab-9539-457d-a3e2-58b79ceb9ec8`. |
| Input tokens | Unknown |
| Output tokens | Unknown |
| Cache read tokens | Unknown |
| Cache write tokens | Unknown |
| Model time | Unknown |
| Acceptance suite time | 321 ms (tool4d, not model time) |

<!-- TELEMETRY_END -->
