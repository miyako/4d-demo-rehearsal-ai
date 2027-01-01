#!/usr/bin/env python3
"""Executive brochure. Cover art is generated. Desk images are runtime captures."""

from pathlib import Path

from reportlab.lib.colors import Color, white
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.pdfgen import canvas

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "site/public/downloads/northbank-brochure.pdf"
INK = Color(28 / 255, 23 / 255, 18 / 255)
PAPER = Color(246 / 255, 241 / 255, 231 / 255)
BRASS = Color(166 / 255, 132 / 255, 69 / 255)
MUTED = Color(107 / 255, 94 / 255, 81 / 255)


def footer(c, page):
    c.setFillColor(MUTED)
    c.setFont("Times-Italic", 8)
    c.drawString(18 * mm, 12 * mm, "Northbank Music Academy  ·  Rehearsal  ·  native 4D 21.3 LTS")
    c.drawRightString(192 * mm, 12 * mm, str(page))


def cover(c):
    c.setFillColor(INK)
    c.rect(0, 0, A4[0], A4[1], fill=1, stroke=0)
    img = ROOT / "site/public/images/cover.png"
    c.drawImage(str(img), 18 * mm, 78 * mm, 174 * mm, 150 * mm, preserveAspectRatio=True, anchor="c", mask="auto")
    c.setFillColor(BRASS)
    c.setFont("Times-Bold", 11)
    c.drawString(18 * mm, 262 * mm, "NORTHBANK MUSIC ACADEMY")
    c.setFillColor(PAPER)
    c.setFont("Times-Bold", 28)
    c.drawString(18 * mm, 58 * mm, "Rehearsal")
    c.setFont("Times-Roman", 12)
    c.drawString(18 * mm, 48 * mm, "The published week, and what happens when a teacher is unwell.")
    c.setFillColor(BRASS)
    c.setFont("Times-Italic", 9)
    c.drawString(18 * mm, 28 * mm, "Cover: generated illustration, not a photograph and not a screenshot.")
    footer(c, 1)


def page_problem(c):
    c.setFillColor(PAPER)
    c.rect(0, 0, A4[0], A4[1], fill=1, stroke=0)
    c.setFillColor(INK)
    c.setFont("Times-Bold", 22)
    c.drawString(18 * mm, 270 * mm, "A desk, not a spreadsheet of wishes")
    c.setFont("Times-Roman", 11)
    text = c.beginText(18 * mm, 252 * mm)
    text.setLeading(16)
    for line in [
        "Riverside House and Hill House share one timetable.",
        "Lessons, ensembles, rooms, loans, and fees live in the same file.",
        "A confirmed lesson occupies the teacher, the pupil, and the room,",
        "including the minutes needed to reset the room.",
        "",
        "When Helena Voss is unwell from 19 to 21 January 2027, the desk",
        "lists Ami Okonkwo, Noah Berg, and Leila Shah. It proposes teachers",
        "who are qualified, not on leave, under their weekly cap, and free.",
        "Assigning a substitute, or issuing one make-up credit, is a separate",
        "confirmation. Printing the pack does not move the lesson.",
    ]:
        text.textLine(line)
    c.drawText(text)
    shot = ROOT / "site/public/evidence/runtime-leave.png"
    c.drawImage(str(shot), 18 * mm, 28 * mm, 174 * mm, 98 * mm, preserveAspectRatio=True, anchor="c", mask="auto")
    c.setFillColor(MUTED)
    c.setFont("Times-Italic", 8)
    c.drawString(18 * mm, 22 * mm, "Runtime capture after sick leave was reported. FORM SCREENSHOT, 4D 21.3 LTS.")
    footer(c, 2)


def page_rules(c):
    c.setFillColor(PAPER)
    c.rect(0, 0, A4[0], A4[1], fill=1, stroke=0)
    c.setFillColor(INK)
    c.setFont("Times-Bold", 22)
    c.drawString(18 * mm, 270 * mm, "What the file will not allow")
    rules = [
        ("No overlap", "Teacher, pupil, and room cannot hold two occupying lessons at once. A rejected confirmation writes nothing."),
        ("Closures stay closed", "Recurring series expand around half term, approved leave, and the house closure."),
        ("Credit is single-use", "A no-show does not create a credit. A teacher cancellation can. The same credit cannot be spent twice."),
        ("Seats and instruments", "An ensemble stops at its capacity. A violin in repair, or already on loan, cannot be issued again."),
        ("The ledger remembers", "Attendance corrections append a row. An overpayment does not invent a balance."),
    ]
    y = 250 * mm
    for title, body in rules:
        c.setFillColor(BRASS)
        c.rect(18 * mm, y - 1 * mm, 8 * mm, 1.2 * mm, fill=1, stroke=0)
        c.setFillColor(INK)
        c.setFont("Times-Bold", 13)
        c.drawString(30 * mm, y - 2 * mm, title)
        c.setFont("Times-Roman", 11)
        words = body.split()
        lines = []
        current = ""
        for word in words:
            trial = (current + " " + word).strip()
            if c.stringWidth(trial, "Times-Roman", 11) > 155 * mm and current:
                lines.append(current)
                current = word
            else:
                current = trial
        if current:
            lines.append(current)
        yy = y - 8 * mm
        for line in lines:
            c.drawString(30 * mm, yy, line)
            yy -= 5 * mm
        y = yy - 8 * mm
    c.setFont("Times-Italic", 10)
    c.setFillColor(MUTED)
    c.drawString(18 * mm, 40 * mm, "Network lookups for holidays, geocoding, and weather are advisory.")
    c.drawString(18 * mm, 34 * mm, "The timetable still holds if they fail.")
    footer(c, 3)


def page_proof(c):
    c.setFillColor(PAPER)
    c.rect(0, 0, A4[0], A4[1], fill=1, stroke=0)
    c.setFillColor(INK)
    c.setFont("Times-Bold", 22)
    c.drawString(18 * mm, 270 * mm, "Checked on the machine, then shown")
    c.setFont("Times-Roman", 11)
    lines = [
        "Compiled with tool4d from 4D 21.3 LTS (100719): 0 errors.",
        "Acceptance suite: 15 of 15 passed in 321 ms on 2027-01-01.",
        "A session written before quit was still present after restart.",
        "Three native PDFs were written by that same run.",
        "",
        "Open Project/Rehearsal.4DProject. Academy, Guided tutorial,",
        "walks the sick-leave path without a second copy of the credit.",
        "",
        "Featured site: https://miyako.github.io/4d-demo-rehearsal-ai/",
    ]
    text = c.beginText(18 * mm, 252 * mm)
    text.setLeading(15)
    for line in lines:
        text.textLine(line)
    c.drawText(text)
    shot = ROOT / "site/public/evidence/runtime-today.png"
    c.drawImage(str(shot), 18 * mm, 28 * mm, 174 * mm, 108 * mm, preserveAspectRatio=True, anchor="c", mask="auto")
    c.setFillColor(MUTED)
    c.setFont("Times-Italic", 8)
    c.drawString(18 * mm, 22 * mm, "Runtime capture of Today. The week strip is counted from the data file.")
    footer(c, 4)


def main():
    OUT.parent.mkdir(parents=True, exist_ok=True)
    c = canvas.Canvas(str(OUT), pagesize=A4)
    c.setTitle("Northbank Rehearsal — executive brochure")
    c.setAuthor("Northbank Music Academy demonstration")
    cover(c)
    c.showPage()
    page_problem(c)
    c.showPage()
    page_rules(c)
    c.showPage()
    page_proof(c)
    c.save()
    print(OUT, OUT.stat().st_size)


if __name__ == "__main__":
    main()
