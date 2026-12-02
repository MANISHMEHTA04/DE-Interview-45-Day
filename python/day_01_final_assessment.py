"""Day 1 Python final assessment — synthetic automotive records.
Submitted and corrected during interview preparation on 2026-12-02.
"""
vehicles = [
    {"vin": "VIN001", "amount": "500000", "status": "DELIVERED"},
    {"vin": "VIN002", "amount": None, "status": "ORDERED"},
    {"vin": "VIN003", "amount": "INVALID", "status": "DELIVERED"},
    {"vin": "VIN004", "amount": 0, "status": "DELIVERED"},
    {"vin": "VIN005", "amount": "700000.50", "status": "DELIVERED"},
    {"vin": "VIN006", "amount": -20000, "status": "ORDERED"},
    {"vin": "VIN007", "status": None},
    {"vin": "VIN008", "amount": "", "status": "MANUFACTURED"}
]

total_records = len(vehicles)
valid_records = 0
invalid_records = 0
invalid_vins = []
delivered_count = 0
total_revenue = 0

for vehicle in vehicles:
    try:
        amount = float(vehicle.get("amount"))
        if amount >= 0:
            valid_records += 1
            if vehicle.get("status") == "DELIVERED":
                delivered_count += 1
                total_revenue += amount
        else:
            invalid_records += 1
            invalid_vins.append(vehicle.get("vin"))
    except (ValueError, TypeError):
        invalid_records += 1
        invalid_vins.append(vehicle.get("vin"))

print(total_records)
print(valid_records)
print(invalid_records)
print(invalid_vins)
print(delivered_count)
print(total_revenue)

# Expected: 8, 3, 5,
# ['VIN002', 'VIN003', 'VIN006', 'VIN007', 'VIN008'], 3, 1200000.5
# Production note: validate NaN/infinity; use Decimal for money.
