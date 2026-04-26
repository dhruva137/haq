import json
import random
from datetime import datetime, timedelta

def generate():
    names = ["Pradeep Kumar", "Ravi Shankar", "Mohammed Irfan", "Suresh G", "Manjunath", "Lokesh"]
    platforms = ["zomato", "swiggy", "uber", "ola", "blinkit"]
    locations = ["Koramangala", "Indiranagar", "HSR Layout", "Whitefield", "Jayanagar"]
    
    incidents = []
    for i in range(50):
        platform = random.choice(platforms)
        worker_id = f"W{random.randint(1000, 9999)}"
        inc_type = random.choice(["deactivation", "payment_deduction", "working_hours_violation", "contract_change"])
        
        inc = {
            "id": f"inc_{i}",
            "worker_id": worker_id,
            "incident_type": inc_type,
            "platform": platform,
            "description_raw": f"Incident in {random.choice(locations)} involving {platform}.",
            "incident_date": (datetime.now() - timedelta(days=random.randint(1, 60))).isoformat(),
            "status": "intake"
        }
        incidents.append(inc)
    
    with open("data/synthetic/50_demo_incidents.jsonl", "w") as f:
        for inc in incidents:
            f.write(json.dumps(inc) + "\n")

if __name__ == "__main__":
    generate()
