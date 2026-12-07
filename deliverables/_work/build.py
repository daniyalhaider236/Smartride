"""Assemble SmartRide_Final_Documentation.docx."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import ch1_2
import ch3
import ch4_6
from docbuild import (add_field, add_page_numbers, break_before, heading, new_document,
                      para, table)
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.shared import Pt

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "SmartRide_Final_Documentation.docx")


def front_matter(doc):
    for _ in range(3):
        para(doc, "")
    p = para(doc, "SmartRide", align="center", bold=True)
    p.runs[0].font.size = Pt(34)
    p = para(doc, "Intelligent Recurring Ride Scheduling and Carpooling Platform", align="center")
    p.runs[0].font.size = Pt(16)
    para(doc, "")
    p = para(doc, "Final Year Project Documentation", align="center", bold=True)
    p.runs[0].font.size = Pt(18)
    p = para(doc, "Session 2023-2027", align="center")
    p.runs[0].font.size = Pt(14)
    para(doc, "")
    para(doc, "A project submitted in partial fulfillment of the requirements for the degree of", align="center")
    para(doc, "BS (Hons.) in Software Engineering", align="center", bold=True)
    para(doc, "")
    para(doc, "Department of Computer Science", align="center", bold=True)
    para(doc, "COMSATS University Islamabad (CUI), Lahore Campus", align="center", bold=True)
    para(doc, "")
    para(doc, "Project Supervisor: Dr. Tahir Maqsood", align="center")

    break_before(heading(doc, 2, "Project Registration Details"))
    table(doc, None,
          ["Field", "Entry"],
          [["Project ID (for office use)", ""],
           ["Type of project", "Traditional"],
           ["Nature of project", "Development"],
           ["Sustainable Development Goals", "Industry, Innovation and Infrastructure"],
           ["Area of specialization", "Mobile App Development"],
           ["Supervisor", "Dr. Tahir Maqsood"],
           ["Registration number", "CUI / FA23-BSE-107 / LHR"]],
          widths=[2.2, 4.1], size=10)
    table(doc, None,
          ["Sr. #", "Role", "Reg. #", "Student name", "Email", "Phone #"],
          [["(i)", "Group Leader", "FA23-BSE-107", "Daniyal Haider", "fa23-bse-107@cuilahore.edu.pk", "0300-4740253"],
           ["(ii)", "Member", "FA23-BSE-188", "Umer Khalid", "fa23-bse-188@cuilahore.edu.pk", "0326-6618138"]],
          widths=[0.5, 1.0, 1.1, 1.2, 1.7, 0.9], size=9)
    para(doc, "Declaration: the FYP group members have cleared all prerequisite courses for FYP-I as per "
              "their degree requirements (CSC241 Object Oriented Programming, CSC291 Software Engineering "
              "Concepts, CSC270 Database Systems, HUM102 Report Writing Skills).", size=10, align="justify")

    break_before(heading(doc, 2, "Abstract"))
    para(doc, "Urban ride-hailing services such as Uber, Careem and inDrive serve on-demand single trips "
              "well but handle recurring daily commutes poorly: a student or office worker travelling the "
              "same route every day must re-book every journey, and no mainstream platform monitors the "
              "safety of a commuter on a predetermined route or predicts rider no-shows. SmartRide is a "
              "subscription-based intelligent commute platform that removes daily booking entirely. A "
              "commuter states pickup, destination, weekdays and times once; the platform then confirms, "
              "prices, assigns and monitors every instance of that commute automatically.", align="justify")
    para(doc, "Each evening a two-phase nightly process runs: a provisional genetic-algorithm carpool "
              "optimisation at 20:00 PKT that commuters may inspect, a skip deadline at 22:00, and a binding "
              "optimisation at 22:15 whose results are pushed before 22:30. The optimiser is a DEAP genetic "
              "algorithm over an integer chromosome that minimises cumulative detour while accounting for "
              "cost savings and driver safety ratings, under hard constraints of vehicle capacity, "
              "time-window overlap, maximum detour and gender safety, with a deterministic greedy fallback "
              "that guarantees no commuter is left unassigned. Driver suitability uses a hybrid mechanism "
              "blending an explainable rule-based score with a calibrated supervised classifier, decaying "
              "the heuristic weight from 100 percent at zero trips to 20 percent at thirty trips and "
              "verified by a Brier score below 0.15 with reliability diagrams. A calibrated binary "
              "classifier predicts rider no-show risk from lead time, cancellation history and weather, "
              "triggering reminders and standby backup pre-alerting. During trips, a deterministic "
              "300-metre spatial corridor evaluates every GPS ping, raising deviation alerts after 60 "
              "seconds outside and stop alerts after 300 seconds below 3 km/h, persisting incidents before "
              "any fanout; a dual-vector SOS path guarantees distress signalling even without data "
              "connectivity.", align="justify")
    para(doc, "The system is implemented as a contract-first modular monolith in Python 3.12 and FastAPI "
              "with a dedicated APScheduler worker container, PostgreSQL 16 with PostGIS as the spatial "
              "system of record, a strictly scoped Redis cache, a single Flutter codebase serving rider and "
              "driver modes, and a Vite and React dispatcher portal on open-source MapLibre tiles, keeping "
              "the deployment on zero-cost tiers for permanent university use. Success is measured against "
              "falsifiable targets: at least 95 percent anomaly-detection accuracy in simulation, at least "
              "95 percent of the proven optimal route overlap for the GA, above a greedy baseline, at least 20 percent late-arrival "
              "reduction from probabilistic ETAs, and a System Usability Score of at least 70 in beta "
              "trials.", align="justify")

    p = doc.add_paragraph(style="TOCHeading")
    break_before(p)
    p.add_run("Table of Contents")
    add_field(doc.add_paragraph(), ' TOC \\o "1-3" \\h \\z \\u ')
    p = doc.add_paragraph(style="TOCHeading")
    break_before(p)
    p.add_run("List of Figures")
    add_field(doc.add_paragraph(), ' TOC \\h \\z \\t "FigCaption,1" ')
    p = doc.add_paragraph(style="TOCHeading")
    break_before(p)
    p.add_run("List of Tables")
    add_field(doc.add_paragraph(), ' TOC \\h \\z \\t "TabCaption,1" ')


def main():
    doc = new_document()
    front_matter(doc)
    ch1_2.build(doc)
    for p in doc.paragraphs:
        if p.style.name == "Heading 1":
            break_before(p)
            break
    ch3.build(doc)
    ch4_6.build(doc)
    add_page_numbers(doc)
    doc.save(OUT)
    print("saved", os.path.abspath(OUT))


if __name__ == "__main__":
    main()
