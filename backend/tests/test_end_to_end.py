import pytest
from httpx import AsyncClient
from app.main import app

@pytest.mark.asyncio
async def test_pradeep_deactivation_flow():
    async with AsyncClient(app=app, base_url="http://test") as ac:
        # Step 1: Intake
        response = await ac.post("/api/v1/intake/text", json={
            "worker_id": "test-pradeep-001",
            "incident_type": "deactivation",
            "platform": "zomato",
            "description_raw": "Naanu deactivate aagidini, Zomato nanna account block maadide",
            "incident_date": "2025-01-15T10:00:00"
        })
        assert response.status_code == 200
        
        # Step 3: Draft
        response = await ac.post("/api/v1/grievance/draft?incident_id=inc_0")
        assert response.status_code == 200
        
        # Step 5: Timeline
        response = await ac.get("/api/v1/timeline/inc_0")
        assert response.status_code == 200
