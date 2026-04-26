from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from io import BytesIO
from app.models.grievance import GrievanceDraft

class GrievancePDFGenerator:
    def generate(self, grievance: GrievanceDraft) -> bytes:
        buffer = BytesIO()
        p = canvas.Canvas(buffer, pagesize=A4)
        width, height = A4

        # Header
        p.setFont("Helvetica-Bold", 16)
        p.drawString(100, height - 100, "FORMAL GRIEVANCE")
        
        p.setFont("Helvetica", 10)
        p.drawString(100, height - 120, "Under Karnataka Platform Based Gig Workers Act, 2025")
        
        p.drawString(100, height - 160, f"To: {grievance.platform} IDRC")
        p.drawString(100, height - 180, f"From: {grievance.worker_name}")
        p.drawString(100, height - 200, f"Date: {grievance.incident_date}")
        
        # Body
        text_object = p.beginText(100, height - 250)
        text_object.setFont("Helvetica", 12)
        text_object.textLines(grievance.draft_text_en)
        p.drawText(text_object)
        
        p.showPage()
        p.save()
        
        return buffer.getvalue()
