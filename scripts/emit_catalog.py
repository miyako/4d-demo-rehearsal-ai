#!/usr/bin/env python3
"""Emit Project/Sources/catalog.4DCatalog for Northbank Rehearsal Desk."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Project" / "Sources" / "catalog.4DCatalog"

TABLES = []

def T(name, comment, fields):
    TABLES.append((name, comment, fields))

def A(name, length, **flags):
    return (name, 10, length, flags)
def L(name, **flags):
    return (name, 4, 0, flags)
def R(name, **flags):
    return (name, 6, 0, flags)
def B(name, **flags):
    return (name, 1, 0, flags)
def D(name, **flags):
    return (name, 8, 0, flags)
def X(name, **flags):
    return (name, 14, 0, flags)
def O(name, **flags):
    return (name, 21, 0, flags)

T("Locations", "Teaching sites. Two Northbank houses: Riverside and Hill.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("locationCode", 16, unique=True, not_null=True),
    A("locationName", 80, not_null=True),
    A("addressLine", 160),
    A("city", 60),
    A("postcode", 16),
    R("latitude"),
    R("longitude"),
    A("geocodeSource", 40),
    A("geocodedAtISO", 32),
    B("isActive"),
    X("notes"),
])
T("Students", "Enrolled pupils, consent, emergency contact, and access needs.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("studentCode", 16, unique=True, not_null=True),
    A("givenName", 60, not_null=True),
    A("familyName", 60, not_null=True),
    D("dateOfBirth"),
    A("levelName", 40),
    A("primaryInstrument", 40),
    L("locationID", not_null=True),
    A("emergencyName", 80),
    A("emergencyPhone", 40),
    B("consentPhoto"),
    B("consentMedical"),
    B("needsAccessible"),
    X("medicalNotes"),
    B("isActive"),
    D("enrolledOn"),
])
T("Guardians", "Parents and carers who may be contacted or collect a pupil.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("guardianCode", 16, unique=True, not_null=True),
    A("givenName", 60, not_null=True),
    A("familyName", 60, not_null=True),
    A("email", 120),
    A("phone", 40),
    A("relationshipLabel", 40),
])
T("StudentGuardians", "Junction of pupils and guardians. One primary contact.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("studentID", not_null=True),
    L("guardianID", not_null=True),
    B("isPrimary"),
    B("canCollect"),
])
T("Teachers", "Teaching staff, home studio, and weekly minute capacity.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("teacherCode", 16, unique=True, not_null=True),
    A("givenName", 60, not_null=True),
    A("familyName", 60, not_null=True),
    A("email", 120),
    A("phone", 40),
    L("homeLocationID", not_null=True),
    L("weeklyMinuteCap"),
    B("isActive"),
    A("employmentKind", 24),
])
T("Subjects", "Approved teaching subjects and default lesson length.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("subjectCode", 16, unique=True, not_null=True),
    A("subjectName", 60, not_null=True),
    A("familyName", 40),
    L("defaultMinutes"),
    B("isEnsembleSubject"),
])
T("TeacherSubjects", "Qualifications that authorise a teacher to confirm a subject.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("teacherID", not_null=True),
    L("subjectID", not_null=True),
    A("qualificationNote", 120),
    D("approvedOn"),
])
T("AvailabilityWindows", "Recurring weekly availability. A guide for proposals, not a booking.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("teacherID", not_null=True),
    L("weekdayNum"),
    L("startMin"),
    L("endMin"),
    L("locationID"),
])
T("TeacherLeaves", "Approved absence. Recurring expansion skips these dates.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("teacherID", not_null=True),
    A("leaveKind", 24, not_null=True),
    A("status", 24, not_null=True),
    D("startDate"),
    D("endDate"),
    X("reasonText"),
    A("reportedAtISO", 32),
    A("approvedBy", 80),
    A("idempotencyKey", 64),
])
T("Rooms", "Studios and ensemble rooms, including setup buffer and access.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("roomCode", 16, unique=True, not_null=True),
    A("roomName", 80, not_null=True),
    L("locationID", not_null=True),
    L("capacity"),
    L("setupMinutes"),
    B("hasPiano"),
    B("isAccessible"),
    B("isOutdoor"),
    B("isActive"),
])
T("Terms", "Academic terms that bound recurring expansion.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("termCode", 16, unique=True, not_null=True),
    A("termName", 80, not_null=True),
    D("startDate"),
    D("endDate"),
    B("isPublished"),
])
T("Closures", "Holidays and shutdowns. locationID 0 means both houses.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("closureCode", 24, unique=True, not_null=True),
    L("locationID"),
    D("startDate"),
    D("endDate"),
    A("reasonText", 160),
    A("sourceName", 40),
])
T("TuitionPlans", "Fee plans. Amounts are snapshots onto invoices, not live joins.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("planCode", 16, unique=True, not_null=True),
    A("planName", 80, not_null=True),
    A("cadence", 24),
    R("amountGBP"),
    L("minutesPerWeek"),
    B("isActive"),
])
T("Enrolments", "A pupil's subject placement with a principal teacher.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("enrolmentCode", 20, unique=True, not_null=True),
    L("studentID", not_null=True),
    L("subjectID", not_null=True),
    L("teacherID", not_null=True),
    L("locationID", not_null=True),
    L("tuitionPlanID"),
    A("levelName", 40),
    A("status", 24),
    D("startDate"),
    D("endDate"),
    L("weeklyMinutes"),
])
T("Ensembles", "Group classes with a hard capacity.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("ensembleCode", 16, unique=True, not_null=True),
    A("ensembleName", 80, not_null=True),
    L("subjectID", not_null=True),
    L("directorID", not_null=True),
    L("locationID", not_null=True),
    L("roomID"),
    L("capacity"),
    A("levelName", 40),
    A("status", 24),
])
T("EnsembleMembers", "Pupils holding a seat in an ensemble.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("ensembleID", not_null=True),
    L("studentID", not_null=True),
    D("joinedOn"),
    A("status", 24),
])
T("Series", "Published recurring timetable rules. studentID 0 means ensemble.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("seriesCode", 24, unique=True, not_null=True),
    A("seriesKind", 16),
    L("subjectID", not_null=True),
    L("teacherID", not_null=True),
    L("roomID", not_null=True),
    L("locationID", not_null=True),
    L("termID", not_null=True),
    L("ensembleID"),
    L("studentID"),
    L("weekdayNum"),
    L("startMin"),
    L("endMin"),
    A("status", 24),
    A("publishedAtISO", 32),
])
T("Sessions", "One occurrence. Confirmed sessions occupy teacher, pupil, and room.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("sessionCode", 24, unique=True, not_null=True),
    L("seriesID"),
    D("sessionDate"),
    L("startMin"),
    L("endMin"),
    L("subjectID", not_null=True),
    L("teacherID", not_null=True),
    L("originalTeacherID"),
    L("roomID", not_null=True),
    L("locationID", not_null=True),
    L("ensembleID"),
    A("status", 24, not_null=True),
    L("capacity"),
    A("cancellationReason", 80),
    A("resolutionKind", 24),
    L("resolvedFromID"),
    A("idempotencyKey", 64),
    A("publishedAtISO", 32),
    X("notes"),
])
T("SessionStudents", "Pupils expected in a session. The overlap unit for pupils.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("sessionID", not_null=True),
    L("studentID", not_null=True),
    L("enrolmentID"),
    A("seatStatus", 24),
])
T("AttendanceRecords", "Append-only register. Corrections point at the prior row.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("sessionID", not_null=True),
    L("studentID", not_null=True),
    A("markCode", 24, not_null=True),
    L("minutesLate"),
    A("cancellationReason", 80),
    B("makeupEligible"),
    X("noteText"),
    A("recordedBy", 80),
    A("recordedAtISO", 32),
    L("correctsID"),
    B("isCorrection"),
])
T("MakeupCredits", "Single-use credits issued only under policy.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("creditCode", 24, unique=True, not_null=True),
    L("studentID", not_null=True),
    L("sourceSessionID"),
    A("policyCode", 24),
    A("status", 16, not_null=True),
    A("issuedAtISO", 32),
    D("expiresOn"),
    L("consumedSessionID"),
    A("consumedAtISO", 32),
    A("idempotencyKey", 64),
])
T("LearningGoals", "Dated learning goals on a pupil profile.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("studentID", not_null=True),
    L("subjectID", not_null=True),
    X("goalText"),
    D("targetDate"),
    A("status", 24),
    A("createdAtISO", 32),
])
T("ProgressNotes", "Assessment observations. Historical; never overwritten.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("studentID", not_null=True),
    L("teacherID", not_null=True),
    L("sessionID"),
    L("goalID"),
    D("observedOn"),
    A("milestoneCode", 24),
    X("observationText"),
    L("scoreValue"),
])
T("Invoices", "Tuition invoices. Totals are snapshots at issue.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("invoiceNumber", 24, unique=True, not_null=True),
    L("studentID", not_null=True),
    L("planID"),
    D("issueDate"),
    D("dueDate"),
    A("status", 24),
    R("subtotalGBP"),
    R("totalGBP"),
    R("balanceGBP"),
    A("idempotencyKey", 64),
])
T("InvoiceLines", "Invoice lines. Corrections do not delete issued lines.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("invoiceID", not_null=True),
    A("descriptionText", 160),
    R("quantity"),
    R("unitGBP"),
    R("lineGBP"),
])
T("Payments", "Receipts applied to an invoice.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("paymentCode", 24, unique=True, not_null=True),
    L("invoiceID", not_null=True),
    D("paidOn"),
    R("amountGBP"),
    A("methodName", 24),
    A("referenceText", 80),
    A("idempotencyKey", 64),
])
T("LedgerEntries", "Append-only financial audit.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("entryCode", 24, unique=True, not_null=True),
    L("invoiceID"),
    L("paymentID"),
    L("studentID"),
    A("entryKind", 24),
    R("amountGBP"),
    X("narrative"),
    A("actorName", 80),
    A("createdAtISO", 32),
    A("priorStatus", 24),
    A("newStatus", 24),
])
T("Instruments", "Academy inventory. Status gates loans.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("instrumentCode", 16, unique=True, not_null=True),
    A("instrumentName", 80, not_null=True),
    A("familyName", 40),
    A("serialNumber", 40),
    A("conditionCode", 24),
    A("status", 24, not_null=True),
    L("locationID", not_null=True),
    R("replacementValueGBP"),
])
T("Loans", "Instrument loans with issue and return inspections.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("loanCode", 24, unique=True, not_null=True),
    L("instrumentID", not_null=True),
    L("studentID", not_null=True),
    D("issuedOn"),
    D("dueOn"),
    D("returnedOn"),
    A("issueCondition", 24),
    A("returnCondition", 24),
    A("status", 24),
    A("idempotencyKey", 64),
])
T("IssuedDocuments", "Numbered document issues and reprint snapshots.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("docNumber", 32, unique=True, not_null=True),
    A("docKind", 32),
    L("docVersion"),
    A("issuedAtISO", 32),
    A("issuedBy", 80),
    A("subjectCode", 40),
    A("pdfFileName", 160),
    O("snapshotData"),
])
T("ApiSnapshots", "External API cache with provenance. Never required for integrity.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("providerName", 40),
    A("cacheKey", 80),
    A("sourceUrl", 240),
    A("retrievedAtISO", 32),
    L("httpStatus"),
    X("payloadText"),
    B("validFlag"),
])
T("Policies", "Cancellation policy. Credits are created only from this row.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("policyCode", 24, unique=True, not_null=True),
    L("noticeHours"),
    B("teacherCancelMakesCredit"),
    B("studentLateCancelMakesCredit"),
    B("noShowMakesCredit"),
    L("creditValidDays"),
    B("isActive"),
])
T("EquipmentItems", "Room equipment that a session may reserve.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("equipmentCode", 16, unique=True, not_null=True),
    A("equipmentName", 80),
    L("roomID", not_null=True),
    A("status", 24),
    L("quantity"),
])
T("SessionEquipment", "Equipment reserved by a confirmed session.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    L("sessionID", not_null=True),
    L("equipmentID", not_null=True),
    L("quantity"),
])
T("AuditTrail", "Attendance and operational corrections. Append-only.", [
    L("ID", unique=True, autosequence=True, not_null=True),
    A("areaName", 24),
    A("recordCode", 40),
    A("actionName", 40),
    A("actorName", 80),
    X("beforeText"),
    X("afterText"),
    A("createdAtISO", 32),
])

RELS = [
    ("studentLocation", "studentsAtLocation", "Students", "locationID", "Locations", "ID"),
    ("linkStudent", "guardianLinks", "StudentGuardians", "studentID", "Students", "ID"),
    ("linkGuardian", "studentLinks", "StudentGuardians", "guardianID", "Guardians", "ID"),
    ("teacherHome", "teachersAtHome", "Teachers", "homeLocationID", "Locations", "ID"),
    ("qualificationTeacher", "teacherQualifications", "TeacherSubjects", "teacherID", "Teachers", "ID"),
    ("qualificationSubject", "subjectTeachers", "TeacherSubjects", "subjectID", "Subjects", "ID"),
    ("availabilityTeacher", "teacherAvailability", "AvailabilityWindows", "teacherID", "Teachers", "ID"),
    ("leaveTeacher", "teacherLeaves", "TeacherLeaves", "teacherID", "Teachers", "ID"),
    ("roomLocation", "locationRooms", "Rooms", "locationID", "Locations", "ID"),
    ("enrolmentStudent", "studentEnrolments", "Enrolments", "studentID", "Students", "ID"),
    ("enrolmentSubject", "subjectEnrolments", "Enrolments", "subjectID", "Subjects", "ID"),
    ("enrolmentTeacher", "teacherEnrolments", "Enrolments", "teacherID", "Teachers", "ID"),
    ("enrolmentLocation", "locationEnrolments", "Enrolments", "locationID", "Locations", "ID"),
    ("ensembleSubject", "subjectEnsembles", "Ensembles", "subjectID", "Subjects", "ID"),
    ("ensembleDirector", "directedEnsembles", "Ensembles", "directorID", "Teachers", "ID"),
    ("ensembleLocation", "locationEnsembles", "Ensembles", "locationID", "Locations", "ID"),
    ("memberEnsemble", "ensembleMembers", "EnsembleMembers", "ensembleID", "Ensembles", "ID"),
    ("memberStudent", "studentEnsembleSeats", "EnsembleMembers", "studentID", "Students", "ID"),
    ("seriesSubject", "subjectSeries", "Series", "subjectID", "Subjects", "ID"),
    ("seriesTeacher", "teacherSeries", "Series", "teacherID", "Teachers", "ID"),
    ("seriesRoom", "roomSeries", "Series", "roomID", "Rooms", "ID"),
    ("seriesLocation", "locationSeries", "Series", "locationID", "Locations", "ID"),
    ("seriesTerm", "termSeries", "Series", "termID", "Terms", "ID"),
    ("sessionSubject", "subjectSessions", "Sessions", "subjectID", "Subjects", "ID"),
    ("sessionTeacher", "teacherSessions", "Sessions", "teacherID", "Teachers", "ID"),
    ("sessionRoom", "roomSessions", "Sessions", "roomID", "Rooms", "ID"),
    ("sessionLocation", "locationSessions", "Sessions", "locationID", "Locations", "ID"),
    ("seatSession", "sessionSeats", "SessionStudents", "sessionID", "Sessions", "ID"),
    ("seatStudent", "studentSessionSeats", "SessionStudents", "studentID", "Students", "ID"),
    ("attendanceSession", "sessionAttendance", "AttendanceRecords", "sessionID", "Sessions", "ID"),
    ("attendanceStudent", "studentAttendance", "AttendanceRecords", "studentID", "Students", "ID"),
    ("creditStudent", "studentCredits", "MakeupCredits", "studentID", "Students", "ID"),
    ("goalStudent", "studentGoals", "LearningGoals", "studentID", "Students", "ID"),
    ("goalSubject", "subjectGoals", "LearningGoals", "subjectID", "Subjects", "ID"),
    ("noteStudent", "studentNotes", "ProgressNotes", "studentID", "Students", "ID"),
    ("noteTeacher", "teacherNotes", "ProgressNotes", "teacherID", "Teachers", "ID"),
    ("invoiceStudent", "studentInvoices", "Invoices", "studentID", "Students", "ID"),
    ("lineInvoice", "invoiceLines", "InvoiceLines", "invoiceID", "Invoices", "ID"),
    ("paymentInvoice", "invoicePayments", "Payments", "invoiceID", "Invoices", "ID"),
    ("ledgerStudent", "studentLedger", "LedgerEntries", "studentID", "Students", "ID"),
    ("instrumentLocation", "locationInstruments", "Instruments", "locationID", "Locations", "ID"),
    ("loanInstrument", "instrumentLoans", "Loans", "instrumentID", "Instruments", "ID"),
    ("loanStudent", "studentLoans", "Loans", "studentID", "Students", "ID"),
    ("equipmentRoom", "roomEquipment", "EquipmentItems", "roomID", "Rooms", "ID"),
    ("useSession", "sessionEquipmentUses", "SessionEquipment", "sessionID", "Sessions", "ID"),
    ("useEquipment", "equipmentSessionUses", "SessionEquipment", "equipmentID", "EquipmentItems", "ID"),
]

def uuid(prefix, n):
    body = f"{prefix}{n:04d}"
    return (body + "0" * 32)[:32]

def main():
    table_uuid = {}
    field_uuid = {}
    lines = []
    lines.append('<?xml version="1.0" encoding="UTF-8"?>')
    lines.append('<!DOCTYPE base SYSTEM "http://www.4d.com/dtd/2007/base.dtd" >')
    lines.append('<base name="Rehearsal" uuid="B0000000000000000000000000000001" collation_locale="en-gb">')
    lines.append('  <schema name="DEFAULT_SCHEMA"/>')
    for ti, (name, comment, fields) in enumerate(TABLES, start=1):
        tu = uuid("A", ti)
        table_uuid[name] = tu
        lines.append(f'  <table name="{name}" uuid="{tu}" id="{ti}">')
        for fi, (fname, ftype, length, flags) in enumerate(fields, start=1):
            fu = uuid("F", ti * 100 + fi)
            field_uuid[(name, fname)] = fu
            attrs = f'name="{fname}" uuid="{fu}" type="{ftype}" id="{fi}"'
            if ftype == 10:
                attrs += f' limiting_length="{length}"'
            if flags.get("unique"):
                attrs += ' unique="true"'
            if flags.get("autosequence"):
                attrs += ' autosequence="true"'
            if flags.get("not_null"):
                attrs += ' not_null="true"'
            lines.append(f'    <field {attrs}/>')
        pk = field_uuid[(name, "ID")]
        lines.append(f'    <primary_key field_name="ID" field_uuid="{pk}"/>')
        lines.append('    <table_extra>')
        lines.append(f'      <comment format="text">{comment}</comment>')
        lines.append('    </table_extra>')
        lines.append('  </table>')
    for ri, (n1, nN, src, sf, dst, df) in enumerate(RELS, start=1):
        ru = uuid("D", ri)
        lines.append(f'  <relation name_Nto1="{n1}" name_1toN="{nN}" uuid="{ru}" auto_load_Nto1="false" auto_load_1toN="false" integrity="reject" state="1">')
        lines.append(f'    <related_field kind="source"><field_ref uuid="{field_uuid[(src, sf)]}" name="{sf}"><table_ref uuid="{table_uuid[src]}" name="{src}"/></field_ref></related_field>')
        lines.append(f'    <related_field kind="destination"><field_ref uuid="{field_uuid[(dst, df)]}" name="{df}"><table_ref uuid="{table_uuid[dst]}" name="{dst}"/></field_ref></related_field>')
        lines.append('  </relation>')
    ii = 1
    for ti, (name, comment, fields) in enumerate(TABLES, start=1):
        for fi, (fname, ftype, length, flags) in enumerate(fields, start=1):
            if fname == "ID" or flags.get("unique") or fname.endswith("ID"):
                iu = uuid("C", ii)
                ii += 1
                unique = "true" if (fname == "ID" or flags.get("unique")) else "false"
                itype = "7" if unique == "true" else "3"
                lines.append(f'  <index kind="regular" unique_keys="{unique}" uuid="{iu}" type="{itype}"><field_ref uuid="{field_uuid[(name, fname)]}" name="{fname}"><table_ref uuid="{table_uuid[name]}" name="{name}"/></field_ref></index>')
    lines.append('  <base_extra>')
    lines.append('    <journal_file journal_file_enabled="true"/>')
    lines.append('  </base_extra>')
    lines.append('</base>')
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"wrote {OUT} tables={len(TABLES)} rels={len(RELS)}")

if __name__ == "__main__":
    main()
