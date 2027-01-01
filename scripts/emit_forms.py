#!/usr/bin/env python3
"""Emit native 4D forms for the Rehearsal desk."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FORMS = ROOT / "Project" / "Sources" / "Forms"

INK = "#1C1712"
BRASS = "#C6A36A"
PARCHMENT = "#F6F1E7"
CARD = "#FFFCF7"
RULE = "#E4D7C3"
DEEP = "#2A2118"


def text(name, top, left, width, height, value, size=12, weight="normal", color=INK, cls=""):
    obj = {
        "type": "text",
        "top": top,
        "left": left,
        "width": width,
        "height": height,
        "text": value,
        "fontFamily": "Helvetica Neue",
        "fontSize": size,
        "fontWeight": weight,
        "stroke": color,
    }
    if cls:
        obj["class"] = cls
    return name, obj


def label_input(name, top, left, width, height, source, size=16, color=INK):
    return name, {
        "type": "input",
        "top": top,
        "left": left,
        "width": width,
        "height": height,
        "dataSource": source,
        "enterable": False,
        "borderStyle": "none",
        "fill": "transparent",
        "fontFamily": "Helvetica Neue",
        "fontSize": size,
        "fontWeight": "bold",
        "stroke": color,
    }


def button(name, top, left, width, height, title, cls="nb-primary-btn"):
    return name, {
        "type": "button",
        "top": top,
        "left": left,
        "width": width,
        "height": height,
        "text": title,
        "class": cls,
        "events": ["onClick"],
    }


def rect(name, top, left, width, height, fill, stroke="transparent"):
    return name, {
        "type": "rectangle",
        "top": top,
        "left": left,
        "width": width,
        "height": height,
        "fill": fill,
        "stroke": stroke,
    }


def entry(name, top, left, width, height, source):
    return name, {
        "type": "input",
        "top": top,
        "left": left,
        "width": width,
        "height": height,
        "dataSource": source,
        "enterable": True,
        "fontFamily": "Helvetica Neue",
        "fontSize": 13,
        "fill": CARD,
        "stroke": RULE,
        "events": ["onDataChange"],
    }


def listbox(name, top, left, width, height, source, current, columns):
    cols = []
    for key, header, col_width in columns:
        cols.append({
            "name": f"{name}_{key}",
            "dataSource": f"This.{key}",
            "width": col_width,
            "enterable": False,
            "truncateMode": "none",
            "header": {"name": f"h_{name}_{key}", "text": header},
            "footer": {"name": f"f_{name}_{key}", "truncateMode": "none"},
        })
    return name, {
        "type": "listbox",
        "top": top,
        "left": left,
        "width": width,
        "height": height,
        "sizingX": "grow",
        "sizingY": "grow",
        "listboxType": "collection",
        "dataSource": source,
        "currentItemSource": current,
        "resizingMode": "legacy",
        "rowHeight": "24px",
        "selectionMode": "single",
        "class": "nb-listbox",
        "events": ["onSelectionChange", "onClick"],
        "columns": cols,
    }


def page(objects):
    return {"objects": objects}


def workbench():
    shared = {}
    for n, o in [
        rect("Sidebar", 0, 0, 228, 820, INK),
        text("Brand", 22, 18, 190, 24, "Rehearsal", 20, "bold", BRASS),
        text("Org", 48, 18, 190, 32, "Northbank Music Academy", 11, "normal", "#E7D7B8"),
        button("NavToday", 96, 14, 200, 32, "Today", "nb-nav-btn"),
        button("NavTerm", 132, 14, 200, 32, "Term", "nb-nav-btn"),
        button("NavLeave", 168, 14, 200, 32, "Leave", "nb-nav-btn"),
        button("NavStudents", 204, 14, 200, 32, "Pupils", "nb-nav-btn"),
        button("NavTeachers", 240, 14, 200, 32, "Teachers", "nb-nav-btn"),
        button("NavAttendance", 276, 14, 200, 32, "Attendance", "nb-nav-btn"),
        button("NavAccounts", 312, 14, 200, 32, "Accounts", "nb-nav-btn"),
        button("NavSearch", 348, 14, 200, 32, "Search", "nb-nav-btn"),
        button("NavTutorial", 720, 14, 200, 32, "Guided tutorial", "nb-nav-btn"),
        button("NavPrefs", 756, 14, 200, 32, "Preferences", "nb-nav-btn"),
    ]:
        shared[n] = o
    pages = [page(shared)]
    session_cols = [
        ("sessionDate", "Date", 90),
        ("startText", "Start", 60),
        ("endText", "End", 60),
        ("teacherName", "Teacher", 140),
        ("subjectName", "Subject", 120),
        ("roomCode", "Room", 80),
        ("pupils", "Pupils", 220),
        ("status", "Status", 100),
    ]
    today = {}
    for n, o in [
        rect("TodayCard", 18, 246, 1000, 92, CARD, RULE),
        text("TodayTitle", 26, 262, 420, 24, "Today at the academy", 18, "bold", INK, "nb-title"),
        label_input("TodayDate", 52, 262, 180, 22, "Form.academyDateText", 14, DEEP),
        text("K1", 28, 500, 120, 16, "Lessons", 11, "bold", "#8A6A32"),
        label_input("K1v", 46, 500, 80, 28, "Form.dash.todayCount", 20, INK),
        text("K2", 28, 620, 140, 16, "Open credits", 11, "bold", "#8A6A32"),
        label_input("K2v", 46, 620, 80, 28, "Form.dash.openCredits", 20, INK),
        text("K3", 28, 760, 140, 16, "Balance GBP", 11, "bold", "#8A6A32"),
        label_input("K3v", 46, 760, 140, 28, "Form.dash.balanceText", 20, INK),
        text("TodayHint", 118, 246, 700, 18, "Confirmed lessons for the academy date. Helena's cover is not applied until you report it.", 12, "normal", "#6B5E51"),
        button("BtnMarkPresent", 146, 246, 150, 30, "Mark present"),
        button("BtnNoShow", 146, 406, 140, 30, "No-show", "nb-secondary-btn"),
        button("BtnRefreshExternal", 146, 556, 180, 30, "Refresh external", "nb-secondary-btn"),
        button("BtnExportPdfs", 146, 746, 160, 30, "Export PDFs", "nb-secondary-btn"),
        listbox("lbToday", 190, 246, 1000, 560, "Form.todayRows", "Form.selectedToday", session_cols),
    ]:
        today[n] = o
    term = {}
    for n, o in [
        text("TermTitle", 22, 246, 500, 24, "Published fortnight", 18, "bold", INK),
        text("TermHint", 50, 246, 760, 18, "Spring 2027 expands around half term. 16 February is closed.", 12, "normal", "#6B5E51"),
        listbox("lbTerm", 80, 246, 1000, 680, "Form.termRows", "Form.selectedTerm", session_cols),
    ]:
        term[n] = o
    leave = {}
    for n, o in [
        text("LeaveTitle", 22, 246, 640, 24, "Helena Voss is unwell", 18, "bold", INK),
        text("LeaveHint", 50, 246, 760, 32, "19–21 January. Proposals are suggestions. Confirmation still checks teacher, pupil, and room.", 12, "normal", "#6B5E51"),
        button("BtnReportLeave", 90, 246, 170, 32, "Report sick leave"),
        button("BtnSubstitute", 90, 426, 170, 32, "Assign substitute"),
        button("BtnReschedule", 90, 606, 150, 32, "Reschedule", "nb-secondary-btn"),
        button("BtnMakeup", 90, 766, 180, 32, "Issue make-up credit", "nb-secondary-btn"),
        button("BtnPrintPack", 132, 246, 200, 30, "Print substitution pack", "nb-secondary-btn"),
        listbox("lbLeave", 176, 246, 1000, 580, "Form.leaveRows", "Form.selectedLeave", [
            ("sessionDate", "Date", 90),
            ("timeText", "Time", 90),
            ("sessionCode", "Lesson", 180),
            ("pupils", "Pupils", 220),
            ("substitutes", "Free substitutes", 280),
        ]),
    ]:
        leave[n] = o
    pupils = {}
    for n, o in [
        text("PupilTitle", 22, 246, 400, 24, "Pupils", 18, "bold", INK),
        listbox("lbPupils", 60, 246, 1000, 700, "Form.studentRows", "Form.selectedStudent", [
            ("studentCode", "Code", 90),
            ("pupil", "Pupil", 180),
            ("levelName", "Level", 90),
            ("instrument", "Instrument", 110),
            ("house", "House", 180),
            ("access", "Access", 100),
        ]),
    ]:
        pupils[n] = o
    teachers = {}
    for n, o in [
        text("TeacherTitle", 22, 246, 400, 24, "Teachers", 18, "bold", INK),
        listbox("lbTeachers", 60, 246, 1000, 700, "Form.teacherRows", "Form.selectedTeacher", [
            ("teacherCode", "Code", 110),
            ("teacher", "Teacher", 180),
            ("subjects", "Qualified", 240),
            ("cap", "Weekly min", 90),
            ("kind", "Kind", 110),
        ]),
    ]:
        teachers[n] = o
    attendance = {}
    for n, o in [
        text("AttTitle", 22, 246, 400, 24, "Attendance", 18, "bold", INK),
        text("AttHint", 50, 246, 700, 18, "A correction is a new row. The original mark stays.", 12, "normal", "#6B5E51"),
        button("BtnCorrect", 78, 246, 180, 30, "Correct as late"),
        listbox("lbAttendance", 120, 246, 1000, 640, "Form.attendanceRows", "Form.selectedAttendance", [
            ("pupil", "Pupil", 160),
            ("sessionCode", "Lesson", 180),
            ("mark", "Mark", 120),
            ("correction", "Row", 100),
            ("note", "Note", 240),
        ]),
    ]:
        attendance[n] = o
    accounts = {}
    for n, o in [
        text("AccTitle", 22, 246, 400, 24, "Accounts and loans", 18, "bold", INK),
        button("BtnPay", 56, 246, 140, 30, "Take £20"),
        button("BtnAdjust", 56, 396, 160, 30, "Adjust −£5", "nb-secondary-btn"),
        listbox("lbAccounts", 100, 246, 1000, 280, "Form.accountRows", "Form.selectedAccount", [
            ("invoiceNumber", "Invoice", 120),
            ("pupil", "Pupil", 160),
            ("status", "Status", 90),
            ("total", "Total", 80),
            ("balance", "Balance", 80),
            ("due", "Due", 100),
        ]),
        listbox("lbLoans", 400, 246, 1000, 360, "Form.loanRows", "Form.selectedLoan", [
            ("instrumentCode", "Code", 100),
            ("name", "Instrument", 200),
            ("status", "Status", 100),
            ("condition", "Condition", 100),
            ("value", "Value", 80),
        ]),
    ]:
        accounts[n] = o
    search = {}
    for n, o in [
        text("SearchTitle", 22, 246, 400, 24, "Search", 18, "bold", INK),
        entry("InpSearch", 58, 246, 360, 28, "Form.searchQuery"),
        button("BtnSearch", 56, 620, 120, 32, "Search"),
        listbox("lbSearch", 104, 246, 1000, 650, "Form.searchRows", "Form.selectedSearch", [
            ("kind", "Kind", 110),
            ("code", "Code", 120),
            ("label", "Name", 200),
            ("detail", "Detail", 240),
        ]),
    ]:
        search[n] = o
    for content in (today, term, leave, pupils, teachers, attendance, accounts, search):
        pages.append(page(content))
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowTitle": "Rehearsal — Northbank Music Academy",
        "windowSizingX": "variable",
        "windowSizingY": "variable",
        "windowMinWidth": 1100,
        "windowMinHeight": 680,
        "width": 1280,
        "height": 820,
        "menuBar": "Menu Bar #1",
        "method": "method.4dm",
        "events": ["onLoad", "onClicked", "onDataChange", "onSelectionChange"],
        "pages": pages,
    }


def preferences():
    objects = {}
    for n, o in [
        rect("PrefBg", 0, 0, 560, 460, PARCHMENT),
        text("PrefTitle", 22, 24, 400, 28, "Preferences", 20, "bold", INK),
        text("PrefHint", 56, 24, 500, 32, "Saved beside the application, not inside the data file. Print colours do not follow this theme.", 12, "normal", "#6B5E51"),
        text("L1", 110, 24, 160, 18, "Operator", 12, "bold", INK),
        entry("InpOperator", 132, 24, 280, 28, "Form.operatorName"),
        text("L2", 176, 24, 160, 18, "Role", 12, "bold", INK),
        entry("InpRole", 198, 24, 280, 28, "Form.operatorRole"),
        text("L3", 242, 24, 200, 18, "Academy date", 12, "bold", INK),
        entry("InpDate", 264, 24, 180, 28, "Form.academyDateISO"),
        button("BtnSavePrefs", 360, 24, 140, 34, "Save"),
        button("BtnClosePrefs", 360, 180, 120, 34, "Close", "nb-secondary-btn"),
    ]:
        objects[n] = o
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowTitle": "Preferences",
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "width": 560,
        "height": 460,
        "method": "method.4dm",
        "events": ["onLoad", "onClicked"],
        "pages": [page({}), page(objects)],
    }


def tutorial():
    objects = {}
    for n, o in [
        rect("TutBg", 0, 0, 640, 460, PARCHMENT),
        rect("TutRule", 0, 0, 8, 460, BRASS),
        label_input("TutTitle", 28, 28, 580, 28, "Form.stepTitle", 18, INK),
        label_input("TutCount", 64, 28, 200, 18, "Form.stepCount", 12, "#8A6A32"),
        label_input("TutBody", 100, 28, 580, 140, "Form.stepSummary", 13, DEEP),
        label_input("TutHint", 250, 28, 580, 60, "Form.stepHint", 12, "#6B5E51"),
        label_input("TutStatus", 320, 28, 580, 22, "Form.stepStatus", 12, INK),
        button("BtnTutBack", 380, 28, 100, 34, "Back", "nb-secondary-btn"),
        button("BtnTutApply", 380, 140, 180, 34, "Do this step"),
        button("BtnTutNext", 380, 332, 120, 34, "Next"),
        button("BtnTutClose", 380, 464, 120, 34, "Close", "nb-secondary-btn"),
    ]:
        objects[n] = o
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowTitle": "Guided tutorial",
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "width": 640,
        "height": 460,
        "method": "method.4dm",
        "events": ["onLoad", "onClicked"],
        "pages": [page({}), page(objects)],
    }


def print_form(title):
    objects = {}
    for n, o in [
        rect("Bar", 16, 18, 520, 48, INK),
        text("Brand", 24, 30, 280, 16, "NORTHBANK MUSIC ACADEMY", 9, "bold", BRASS),
        label_input("DocTitle", 40, 30, 280, 18, "Form.docTitle", 13, "#FFFFFF"),
        label_input("DocNumber", 22, 320, 200, 16, "Form.docNumber", 10, BRASS),
        label_input("IssuedAt", 40, 320, 200, 16, "Form.issuedAt", 9, "#E7D7B8"),
        text("PartyLbl", 80, 24, 80, 14, "", 9, "bold", "#8A6A32"),
        label_input("PartyLabel", 80, 24, 80, 14, "Form.partyLabel", 9, "#8A6A32"),
        label_input("PartyValue", 96, 24, 320, 18, "Form.partyValue", 12, INK),
        label_input("MetaLabel", 80, 360, 80, 14, "Form.metaLabel", 9, "#8A6A32"),
        label_input("MetaValue", 96, 360, 160, 18, "Form.metaValue", 11, INK),
        label_input("Summary", 128, 24, 510, 28, "Form.summaryLine", 10, DEEP),
        label_input("Section", 164, 24, 400, 16, "Form.sectionTitle", 11, INK),
        label_input("Body", 186, 24, 510, 480, "Form.bodyText", 9, INK),
        label_input("Footer", 690, 24, 510, 16, "Form.footerText", 8, "#6B5E51"),
        label_input("By", 708, 24, 510, 14, "Form.issuedBy", 8, "#6B5E51"),
    ]:
        objects[n] = o
    return {
        "$4d": {"version": "1", "kind": "form"},
        "destination": "detailPrinter",
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "width": 555,
        "height": 740,
        "markerHeader": 0,
        "markerBody": 740,
        "markerBreak": 740,
        "markerFooter": 740,
        "events": ["onPrintingDetail"],
        "method": "method.4dm",
        "pages": [page({}), page(objects)],
    }


def write(name, payload):
    folder = FORMS / name
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "form.4DForm").write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


def main():
    write("MainWorkbench", workbench())
    write("PreferencesDialog", preferences())
    write("GuidedTutorial", tutorial())
    write("PrintProgressReport", print_form("PROGRESS REPORT"))
    write("PrintTuitionStatement", print_form("TUITION STATEMENT"))
    write("PrintSubstitutionPack", print_form("SUBSTITUTION PACK"))
    method = "// Native print form\nIf (Form event code=On Printing Detail)\nEnd if\n"
    for name in ("PrintProgressReport", "PrintTuitionStatement", "PrintSubstitutionPack"):
        (FORMS / name / "method.4dm").write_text(method, encoding="utf-8")
    print("forms written")


if __name__ == "__main__":
    main()
