()# Day 2 — Python
# Topic: Functions and reusable ETL validation

statuses = [
    "ORDERED",
    "DELIVERED",
    None,
    "CANCELLED",
    "MANUFACTURED",
    "",
    "delivered"
]


amounts = [
    "500000",
    None,
    "INVALID",
    0,
    "700000.50",
    -20000,
    "",
    250000
]


vehicles = [
    {"vin": "VIN001", "status": "DELIVERED", "amount": "500000"},
    {"vin": "VIN002", "status": "ORDERED", "amount": None},
    {"vin": "VIN003", "status": "CANCELLED", "amount": 300000},
    {"vin": "VIN004", "status": "MANUFACTURED", "amount": 0},
    {"vin": "VIN005", "status": "DELIVERED", "amount": "INVALID"},
    {"vin": "VIN006", "status": "DELIVERED", "amount": 700000}
]

valid_vehicles = []
invalid_vehicles = []
valid_count = 0
invalid_count = 0


def validate_status(status):
            if status in ("ORDERED","MANUFACTURED","DELIVERED"):
                return True
            else:
                return False

def validate_amount(amount):
       
        try:
            amount = float(amount)
            if amount >= 0:
                    return True
            else:
                   return False
        except(ValueError,TypeError):
              return False

# for s in statuses:
#        validate_status(s)
#        print(s,validate_status(s))

# for amount in amounts:
#        result = validate_amount(amount)
#        print(f'amount: {amount} and the result is {result}')


for vehicle in vehicles:
       if validate_status(vehicle.get("status")) and validate_amount(vehicle.get("amount")):
              valid_vehicles.append(vehicle.get("vin"))
              valid_count += 1
       else:
              invalid_vehicles.append(vehicle.get("vin"))
              invalid_count += 1 
              
print(valid_vehicles)
print(valid_count)
print(invalid_vehicles)
print(invalid_count)
