# ============================================================
# generate_data.py
# Generates synthetic semiconductor supply chain data
# for the Skyworks Supply Chain Analytics Project
# ============================================================

# --- IMPORTS ---
# These are libraries we need. Think of libraries as 
# toolboxes Python downloads so you don't build from scratch.

import pandas as pd          # pandas: creates and manages tables (DataFrames)
                             # a DataFrame is basically an Excel sheet in Python

import numpy as np           # numpy: mathematical operations, random number generation
                             # we use it to generate realistic quantities and prices

from faker import Faker      # Faker: generates realistic fake names, dates, addresses
                             # we use it for supplier names and company details

import random                # random: Python's built-in random number generator
                             # simpler than numpy for picking from lists

from datetime import date, timedelta  
                             # date: represents a calendar date (year, month, day)
                             # timedelta: represents a duration, e.g. "30 days"
                             # we use these to generate realistic order and delivery dates

import os                    # os: interacts with your operating system
                             # we use it to create the /data folder if it doesn't exist

# --- SETUP ---
fake = Faker()               # creates a Faker object — now fake.company() gives 
                             # us realistic company names like "Singh Electronics Ltd"

random.seed(42)              # setting a seed means random results are REPRODUCIBLE
np.random.seed(42)           # every time you run this script, you get the same data
                             # critical for a project — your queries give same results
                             # each run. 42 is a common convention (arbitrary number)

os.makedirs('data', exist_ok=True)  
                             # creates the /data folder if it doesn't already exist
                             # exist_ok=True means: don't throw an error if it exists

# ============================================================
# TABLE 1: PRODUCTS
# 20 semiconductor component products that Skyworks might make
# ============================================================

def generate_products():
    """
    A function is a reusable block of code with a name.
    def = define. generate_products = name. () = no inputs needed.
    Everything indented below belongs to this function.
    We call it later with: generate_products()
    """
    
    # These are the realistic product categories for a semiconductor company
    categories = ['RF Chips', 'Filters', 'Amplifiers', 'Power Modules', 'Switch ICs']
    
    # A list of 20 realistic semiconductor product names
    # Each tuple is: (product_name, category)
    # A tuple is like a list but cannot be changed — good for fixed reference data
    products_data = [
        ('RF Amplifier X1',        'Amplifiers'),
        ('RF Amplifier X2',        'Amplifiers'),
        ('Band Pass Filter A',     'Filters'),
        ('Band Pass Filter B',     'Filters'),
        ('Low Pass Filter C',      'Filters'),
        ('PA Module Z9',           'Power Modules'),
        ('PA Module Z12',          'Power Modules'),
        ('RF Switch IC S1',        'Switch ICs'),
        ('RF Switch IC S2',        'Switch ICs'),
        ('RF Switch IC S3',        'Switch ICs'),
        ('Front End Module F1',    'RF Chips'),
        ('Front End Module F2',    'RF Chips'),
        ('LNA Chip L1',            'RF Chips'),
        ('LNA Chip L2',            'RF Chips'),
        ('Duplexer D1',            'Filters'),
        ('Duplexer D2',            'Filters'),
        ('Power Divider PD1',      'Power Modules'),
        ('Attenuator AT1',         'RF Chips'),
        ('Voltage Regulator VR1',  'Power Modules'),
        ('Mixer Module MX1',       'RF Chips'),
    ]
    
    rows = []   # empty list — we will append (add) one dictionary per product
                # a dictionary is like a row: {'column_name': value, ...}
    
    for i, (name, category) in enumerate(products_data):
        # enumerate gives us both the index (i) and the item as we loop
        # i goes: 0, 1, 2, ... 19
        # name and category are unpacked from each tuple automatically
        
        rows.append({
            'product_id':    f'PROD{str(i+1).zfill(3)}',
            # f'...' is an f-string — lets you embed variables inside strings
            # str(i+1) converts number to string: 1 → "1"
            # .zfill(3) pads with zeros to width 3: "1" → "001"
            # result: PROD001, PROD002, ... PROD020
            
            'product_name':  name,
            
            'category':      category,
            
            'unit_cost_usd': round(np.random.uniform(2.50, 25.00), 2),
            # np.random.uniform(low, high) picks a random decimal between 2.50 and 25.00
            # round(..., 2) rounds to 2 decimal places — currency format
            
            'reorder_point': int(np.random.choice([100, 150, 200, 250, 300])),
            # np.random.choice picks randomly from the given list
            # int() converts to integer (whole number) — no decimal quantities
            
            'safety_stock':  int(np.random.choice([50, 75, 100, 125, 150])),
            # safety stock is always less than reorder point — this list ensures that
        })
    
    df = pd.DataFrame(rows)
    # pd.DataFrame() converts our list of dictionaries into a proper table
    # Each dictionary becomes one row. Dictionary keys become column names.
    
    df.to_csv('data/products.csv', index=False)
    # .to_csv() saves the DataFrame as a CSV file
    # index=False means don't write the row numbers (0,1,2...) as a column
    
    print(f"✅ Generated {len(df)} products")
    # len(df) = number of rows in the DataFrame
    
    return df
    # return sends the DataFrame back to whoever called this function
    # we need it later to reference product IDs when generating other tables


# ============================================================
# TABLE 2: SUPPLIERS
# 8 realistic semiconductor component suppliers
# ============================================================

def generate_suppliers():
    
    # Realistic supplier data for semiconductor industry
    # Tuple structure: (name, country, lead_time_days)
    suppliers_data = [
        ('Taiwan Semiconductor Supply Co',  'Taiwan',       45),
        ('Murata Components Ltd',           'Japan',        30),
        ('TDK Electronics',                 'Japan',        35),
        ('Vishay India Components',         'India',        14),
        ('Samsung Electro-Mechanics',       'South Korea',  25),
        ('Yageo Corporation',               'Taiwan',       40),
        ('Bourns Electronics',              'USA',          21),
        ('AVX Components India',            'India',        18),
    ]
    
    rows = []
    
    for i, (name, country, lead_time) in enumerate(suppliers_data):
        rows.append({
            'supplier_id':              f'SUP{str(i+1).zfill(3)}',
            # Same pattern as products: SUP001, SUP002, ... SUP008
            
            'supplier_name':            name,
            'country':                  country,
            'standard_lead_time_days':  lead_time,
        })
    
    df = pd.DataFrame(rows)
    df.to_csv('data/suppliers.csv', index=False)
    print(f"✅ Generated {len(df)} suppliers")
    return df


# ============================================================
# TABLE 3: PURCHASE ORDERS
# ~500 purchase orders over 2 years
# This is the most complex table — lots of realistic logic
# ============================================================

def generate_purchase_orders(products_df, suppliers_df):
    """
    This function takes products_df and suppliers_df as INPUTS
    because it needs the actual IDs from those tables
    to create realistic foreign key relationships
    """
    
    product_ids  = products_df['product_id'].tolist()
    # .tolist() converts a DataFrame column to a plain Python list
    # ['PROD001', 'PROD002', ... 'PROD020']
    
    supplier_ids = suppliers_df['supplier_id'].tolist()
    # ['SUP001', 'SUP002', ... 'SUP008']
    
    # Build a lookup dictionary: supplier_id → standard_lead_time_days
    # This lets us find a supplier's lead time instantly by their ID
    lead_time_lookup = dict(zip(
        suppliers_df['supplier_id'],
        suppliers_df['standard_lead_time_days']
    ))
    # zip() pairs two lists together: [('SUP001', 45), ('SUP002', 30), ...]
    # dict() converts those pairs into a dictionary: {'SUP001': 45, 'SUP002': 30, ...}
    
    rows = []
    start_date = date(2023, 1, 1)   # orders start from 1st Jan 2023
    
    for i in range(500):
        # range(500) generates numbers 0 to 499 — loop runs 500 times
        
        supplier_id = random.choice(supplier_ids)
        # random.choice picks one item randomly from the list
        
        product_id  = random.choice(product_ids)
        
        # Random order date within a 2-year window
        order_date  = start_date + timedelta(days=random.randint(0, 730))
        # timedelta(days=X) adds X days to a date
        # random.randint(0, 730) picks a whole number between 0 and 730
        # so order_date is some random date between Jan 2023 and Jan 2025
        
        # Expected delivery = order date + supplier's standard lead time
        std_lead    = lead_time_lookup[supplier_id]
        # look up this supplier's lead time in our dictionary
        
        expected_date = order_date + timedelta(days=std_lead)
        
        # Simulate delivery performance:
        # 75% of orders are on time or early
        # 25% are delayed by 1-21 days (realistic supply chain variance)
        if random.random() < 0.75:
            # random.random() returns a decimal between 0 and 1
            # < 0.75 means this condition is true 75% of the time
            delay_days = random.randint(-3, 3)
            # slight variance: -3 to +3 days (can arrive slightly early)
        else:
            delay_days = random.randint(4, 21)
            # genuinely delayed: 4 to 21 days late
        
        actual_delivery_date = expected_date + timedelta(days=delay_days)
        
        # 90% of orders are delivered, 10% are still pending
        # (simulates a real database with open orders)
        if random.random() < 0.90:
            po_status = 'Delivered'
        else:
            po_status            = 'Pending'
            actual_delivery_date = None
            # None in Python = NULL in SQL
            # pending orders have no actual delivery date yet
        
        rows.append({
            'po_id':                 f'PO{str(i+1).zfill(4)}',
            # PO0001, PO0002, ... PO0500
            
            'supplier_id':           supplier_id,
            'product_id':            product_id,
            'order_date':            order_date,
            'expected_date':         expected_date,
            'actual_delivery_date':  actual_delivery_date,
            
            'quantity_ordered': int(np.random.choice(
                [100, 200, 300, 500, 750, 1000],
                p=[0.15, 0.25, 0.25, 0.20, 0.10, 0.05]
            )),
            # p=[...] sets the PROBABILITY of each choice being selected
            # 0.15 = 15% chance of picking 100 units
            # probabilities must add up to 1.0
            # result: most orders are 200-300 units, large orders are rare
            
            'unit_price_usd': round(
                float(products_df[products_df['product_id'] == product_id]['unit_cost_usd'].values[0])
                * np.random.uniform(0.95, 1.10),
                2
            ),
            # This finds the base cost of the ordered product, then multiplies
            # by a random factor between 0.95 and 1.10 (±10% price variance)
            # products_df[products_df['product_id'] == product_id] filters
            # the products table to the matching row
            # ['unit_cost_usd'].values[0] gets that cell's value
            
            'po_status': po_status,
        })
    
    df = pd.DataFrame(rows)
    df.to_csv('data/purchase_orders.csv', index=False)
    print(f"✅ Generated {len(df)} purchase orders")
    return df


# ============================================================
# TABLE 4: INVENTORY SNAPSHOTS
# Weekly inventory levels per product for 52 weeks
# ============================================================

def generate_inventory(products_df):
    
    rows       = []
    start_date = date(2024, 1, 1)
    
    for product_id in products_df['product_id']:
        # Loop through every product ID
        
        # Start each product with a random initial stock level
        current_stock = random.randint(200, 800)
        
        for week in range(52):
            # Generate 52 weekly snapshots per product
            
            snapshot_date = start_date + timedelta(weeks=week)
            # timedelta(weeks=X) adds X weeks to a date
            
            # Simulate realistic stock movement each week:
            # stock goes down as demand consumes it
            # stock jumps up when a replenishment order arrives
            
            weekly_consumption = random.randint(20, 80)
            # demand removes 20-80 units per week
            
            # 30% chance of receiving a replenishment order this week
            if random.random() < 0.30:
                replenishment = random.randint(200, 600)
            else:
                replenishment = 0
            
            # Update stock level
            current_stock = current_stock - weekly_consumption + replenishment
            
            # Stock cannot go below 0 (can't have negative inventory)
            current_stock = max(0, current_stock)
            # max(0, x) returns whichever is larger: 0 or x
            # if x is negative, returns 0
            
            rows.append({
                'snapshot_date':   snapshot_date,
                'product_id':      product_id,
                'quantity_on_hand': current_stock,
            })
    
    df = pd.DataFrame(rows)
    df.to_csv('data/inventory.csv', index=False)
    print(f"✅ Generated {len(df)} inventory snapshots ({52} weeks × {len(products_df)} products)")
    return df


# ============================================================
# TABLE 5: DEMAND FORECAST vs ACTUALS
# 18 months of forecast vs actual demand per product
# ============================================================

def generate_demand_forecast(products_df):
    
    rows       = []
    start_date = date(2023, 1, 1)
    
    for product_id in products_df['product_id']:
        
        # Base monthly demand varies by product
        base_demand = random.randint(300, 1200)
        
        for month in range(18):
            # 18 months of data
            
            forecast_month = date(
                start_date.year + (start_date.month + month - 1) // 12,
                (start_date.month + month - 1) % 12 + 1,
                1
            )
            # This advances the date by 'month' months
            # // is integer division, % is remainder (modulo)
            # This correctly handles year rollovers (month 13 = Jan next year)
            
            # Forecast has ±20% error from base (planners aren't perfect)
            forecast_error_pct = np.random.uniform(-0.20, 0.20)
            forecasted_qty     = int(base_demand * (1 + forecast_error_pct))
            
            # Actual demand also varies ±15% from base (real demand fluctuates)
            actual_error_pct = np.random.uniform(-0.15, 0.15)
            actual_qty       = int(base_demand * (1 + actual_error_pct))
            
            # Last 3 months have no actuals yet (future months)
            if month >= 15:
                actual_qty = None
            
            rows.append({
                'product_id':     product_id,
                'forecast_month': forecast_month,
                'forecasted_qty': forecasted_qty,
                'actual_qty':     actual_qty,
            })
    
    df = pd.DataFrame(rows)
    df.to_csv('data/demand_forecast.csv', index=False)
    print(f"✅ Generated {len(df)} forecast records")
    return df


# ============================================================
# MAIN EXECUTION BLOCK
# This runs when you execute: python generate_data.py
# ============================================================

if __name__ == '__main__':
    # if __name__ == '__main__' means: only run this block
    # if this file is being run directly (not imported by another file)
    # It's a Python best practice — always wrap your main logic in this
    
    print("🚀 Generating Skyworks Supply Chain Dataset...\n")
    
    # Order matters — later tables depend on IDs from earlier tables
    products_df  = generate_products()            # no dependencies
    suppliers_df = generate_suppliers()           # no dependencies
    po_df        = generate_purchase_orders(      # needs products + suppliers
                       products_df, suppliers_df
                   )
    inv_df       = generate_inventory(products_df)       # needs products
    demand_df    = generate_demand_forecast(products_df) # needs products
    
    print("\n✅ All data generated successfully!")
    print("📁 CSV files saved to /data folder")
    print("\n📊 Dataset Summary:")
    print(f"   Products:         {len(products_df)} rows")
    print(f"   Suppliers:        {len(suppliers_df)} rows")
    print(f"   Purchase Orders:  {len(po_df)} rows")
    print(f"   Inventory:        {len(inv_df)} rows")
    print(f"   Demand Forecast:  {len(demand_df)} rows")
    print(f"\n   TOTAL RECORDS:    {len(products_df)+len(suppliers_df)+len(po_df)+len(inv_df)+len(demand_df)}")