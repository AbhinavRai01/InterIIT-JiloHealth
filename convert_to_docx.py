"""
Convert PROJECT_REPORT.md to a professional DOCX file
Requires: pip install python-docx markdown
"""

from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.style import WD_STYLE_TYPE
import re

def create_professional_report():
    # Create document
    doc = Document()
    
    # Set up styles
    style = doc.styles['Normal']
    font = style.font
    font.name = 'Calibri'
    font.size = Pt(11)
    
    # Read the markdown file
    with open('PROJECT_REPORT.md', 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Split into lines
    lines = content.split('\n')
    
    in_code_block = False
    in_table = False
    table_lines = []
    
    for line in lines:
        # Skip horizontal rules
        if line.strip() == '---':
            continue
            
        # Handle code blocks
        if line.strip().startswith('```'):
            in_code_block = not in_code_block
            continue
            
        if in_code_block:
            p = doc.add_paragraph(line, style='List Number')
            p.paragraph_format.left_indent = Inches(0.5)
            continue
        
        # Handle headers
        if line.startswith('# '):
            p = doc.add_heading(line[2:], level=1)
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        elif line.startswith('## '):
            doc.add_heading(line[3:], level=1)
        elif line.startswith('### '):
            doc.add_heading(line[4:], level=2)
        elif line.startswith('#### '):
            doc.add_heading(line[5:], level=3)
        
        # Handle tables
        elif '|' in line and not line.strip().startswith('<!--'):
            if not in_table:
                in_table = True
                table_lines = []
            table_lines.append(line)
            
            # Check if next line doesn't have | (end of table)
            continue
        else:
            # If we were in a table, process it
            if in_table:
                process_table(doc, table_lines)
                in_table = False
                table_lines = []
            
            # Handle bold text
            if '**' in line:
                add_formatted_paragraph(doc, line)
            # Handle regular paragraphs
            elif line.strip():
                doc.add_paragraph(line.strip())
    
    # Add page numbers
    section = doc.sections[0]
    footer = section.footer
    footer_para = footer.paragraphs[0]
    footer_para.text = "QuickCheck - Technical Report"
    footer_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    # Save document
    doc.save('QuickCheck_Project_Report.docx')
    print("✅ Report saved as 'QuickCheck_Project_Report.docx'")

def process_table(doc, table_lines):
    """Process markdown table and add to document"""
    # Remove empty lines and separator lines
    clean_lines = [l for l in table_lines if l.strip() and not l.strip().startswith('|--')]
    
    if len(clean_lines) < 2:
        return
    
    # Parse table
    rows = []
    for line in clean_lines:
        cells = [cell.strip() for cell in line.split('|')]
        cells = [c for c in cells if c]  # Remove empty cells
        if cells:
            rows.append(cells)
    
    if not rows:
        return
    
    # Create table
    table = doc.add_table(rows=len(rows), cols=len(rows[0]))
    table.style = 'Light Grid Accent 1'
    
    # Populate table
    for i, row in enumerate(rows):
        for j, cell_text in enumerate(row):
            if j < len(table.rows[i].cells):
                cell = table.rows[i].cells[j]
                cell.text = cell_text
                
                # Bold header row
                if i == 0:
                    for paragraph in cell.paragraphs:
                        for run in paragraph.runs:
                            run.font.bold = True

def add_formatted_paragraph(doc, text):
    """Add paragraph with bold formatting"""
    p = doc.add_paragraph()
    
    # Split by ** for bold
    parts = text.split('**')
    for i, part in enumerate(parts):
        run = p.add_run(part)
        if i % 2 == 1:  # Odd indices are between ** markers
            run.bold = True

if __name__ == '__main__':
    try:
        create_professional_report()
    except Exception as e:
        print(f"❌ Error: {e}")
        print("\nMake sure you have python-docx installed:")
        print("pip install python-docx")




