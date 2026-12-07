from pathlib import Path
import re
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.worksheet.table import Table, TableStyleInfo
from openpyxl.utils import get_column_letter

SOURCE = Path("02-functional-requirements/functional-model/58-functional-subfunction-matrix.md")
OUTPUT = Path("B2BPlatform_V3_functional_matrix.xlsx")

text = SOURCE.read_text(encoding="utf-8")
table_lines = [line for line in text.splitlines() if line.startswith("|")]
rows = []
for line in table_lines:
    cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
    if not cells or all(re.fullmatch(r":?-{3,}:?", cell or "") for cell in cells):
        continue
    if len(cells) != 9:
        continue
    rows.append(cells)

if len(rows) < 2:
    raise SystemExit("Functional matrix table was not found or is incomplete.")

headers, data = rows[0], rows[1:]
if len(headers) != 9 or any(len(row) != 9 for row in data):
    raise SystemExit("Expected a nine-column functional matrix.")

wb = Workbook()
ws = wb.active
ws.title = "Функциональная матрица"
ws.append(headers)
for row in data:
    ws.append(row)

header_fill = PatternFill("solid", fgColor="1F4E78")
header_font = Font(name="Arial", size=10, bold=True, color="FFFFFF")
body_font = Font(name="Arial", size=9, color="202020")
thin_gray = Side(style="hair", color="D9E1F2")
stage_fills = {
    5: PatternFill("solid", fgColor="E2F0D9"),
    6: PatternFill("solid", fgColor="FFF2CC"),
    7: PatternFill("solid", fgColor="DDEBF7"),
    8: PatternFill("solid", fgColor="FCE4D6"),
    9: PatternFill("solid", fgColor="E4DFEC"),
}
for cell in ws[1]:
    cell.fill = header_fill
    cell.font = header_font
    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
for row in ws.iter_rows(min_row=2):
    for cell in row:
        cell.font = body_font
        cell.alignment = Alignment(vertical="top", wrap_text=True)
        cell.border = Border(bottom=thin_gray)
        if cell.column >= 5 and cell.value != "-":
            cell.fill = stage_fills[cell.column]
    row[0].font = Font(name="Arial", size=9, bold=True, color="202020")
    row[1].font = Font(name="Arial", size=9, bold=True, color="202020")

widths = [25, 31, 31, 38, 52, 52, 52, 52, 52]
for i, width in enumerate(widths, start=1):
    ws.column_dimensions[get_column_letter(i)].width = width
ws.freeze_panes = "E2"
ws.auto_filter.ref = ws.dimensions
ws.sheet_view.showGridLines = False
ws.row_dimensions[1].height = 54
for idx in range(2, ws.max_row + 1):
    max_lines = 1
    for cell in ws[idx]:
        value = str(cell.value or "")
        width = widths[cell.column - 1]
        max_lines = max(max_lines, value.count("\n") + max(1, len(value) // max(1, int(width * 1.4))))
    ws.row_dimensions[idx].height = min(180, max(42, max_lines * 15))

# Summary sheet
summary = wb.create_sheet("Сводка")
summary.append(["Показатель", "Значение"])
summary.append(["Подфункций в таблице", len(data)])
summary.append(["Столбцов", len(headers)])
summary.append(["Групп", len(set(row[0] for row in data))])
summary.append(["Функционалов", len(set(row[1] for row in data))])
for stage_col, stage_name in zip(range(5, 10), headers[4:]):
    summary.append([f"Подфункции с работами: {stage_name}", sum(1 for row in data if row[stage_col-1] != "-")])
summary.append(["Источник", "58-functional-subfunction-matrix.md, ветка main"])
summary.append(["Дата формирования", "2026-12-07"])
for cell in summary[1]:
    cell.fill = header_fill
    cell.font = header_font
    cell.alignment = Alignment(horizontal="center", vertical="center")
for row in summary.iter_rows(min_row=2):
    for cell in row:
        cell.font = body_font
        cell.alignment = Alignment(vertical="top", wrap_text=True)
summary.column_dimensions["A"].width = 58
summary.column_dimensions["B"].width = 72
summary.freeze_panes = "A2"
summary.sheet_view.showGridLines = False

wb.save(OUTPUT)
print(f"Created {OUTPUT} with {len(data)} subfunctions and {len(headers)} columns.")
