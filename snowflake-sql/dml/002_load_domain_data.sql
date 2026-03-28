-- ============================================================
-- File: 002_load_domain_data.sql
-- Purpose: Load ~1M+ rows of realistic field service demo data
-- Author: JDEMLOW
-- Date: 2026-03-28
-- Uses: Snowflake GENERATOR + UNIFORM + arrays for realistic data
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;
USE WAREHOUSE REACT_APP_WH;

-- ============================================================
-- CUSTOMERS (~500 rows)
-- ============================================================
INSERT INTO CUSTOMER (name, address, city, state, zip, phone, email, segment)
SELECT
    ARRAY_CONSTRUCT(
        'Oakridge','Summit','Riverside','Crestview','Maplewood','Harbor','Pinnacle','Sterling',
        'Grandview','Pacific','Valley','Horizon','Cornerstone','Lakewood','Meridian','Diamond',
        'Golden','Silver','Heritage','Premier','Alliance','Metro','National','Global'
    )[UNIFORM(0,23,RANDOM())]::VARCHAR || ' ' ||
    ARRAY_CONSTRUCT(
        'Properties','Services','Industries','Group','Holdings','Construction','Management',
        'Development','Solutions','Enterprises','Corp','LLC','Partners','Associates','Builders',
        'Systems','Medical','Dental','Office','Mall','Tower','Complex','Plaza','Center'
    )[UNIFORM(0,23,RANDOM())]::VARCHAR AS name,
    (UNIFORM(100,9999,RANDOM())::VARCHAR || ' ' ||
    ARRAY_CONSTRUCT('Oak','Elm','Pine','Maple','Cedar','Main','Park','Lake','Hill','River','Spring','Valley')[UNIFORM(0,11,RANDOM())]::VARCHAR || ' ' ||
    ARRAY_CONSTRUCT('St','Ave','Blvd','Dr','Ln','Rd','Way','Ct','Pl','Cir')[UNIFORM(0,9,RANDOM())]::VARCHAR) AS address,
    ARRAY_CONSTRUCT('Phoenix','Scottsdale','Tempe','Mesa','Chandler','Gilbert','Glendale','Peoria','Tucson','Flagstaff','Sedona','Prescott')[UNIFORM(0,11,RANDOM())]::VARCHAR AS city,
    'AZ' AS state,
    (85000 + UNIFORM(0,299,RANDOM()))::VARCHAR AS zip,
    ('480-' || LPAD(UNIFORM(200,999,RANDOM())::VARCHAR,3,'0') || '-' || LPAD(UNIFORM(1000,9999,RANDOM())::VARCHAR,4,'0')) AS phone,
    LOWER(REPLACE(ARRAY_CONSTRUCT('info','contact','office','admin','service','billing','ops','dispatch')[UNIFORM(0,7,RANDOM())]::VARCHAR,' ','')) || UNIFORM(1,500,RANDOM())::VARCHAR || '@example.com' AS email,
    ARRAY_CONSTRUCT('RESIDENTIAL','RESIDENTIAL','RESIDENTIAL','COMMERCIAL','COMMERCIAL','INDUSTRIAL')[UNIFORM(0,5,RANDOM())]::VARCHAR AS segment
FROM TABLE(GENERATOR(ROWCOUNT => 500));

-- ============================================================
-- TECHNICIANS (25 techs)
-- ============================================================
INSERT INTO TECHNICIAN (name, specialty, hourly_rate, status, hire_date, phone)
SELECT
    ARRAY_CONSTRUCT(
        'Mike Johnson','Carlos Rodriguez','James Williams','Robert Davis','David Martinez',
        'John Anderson','Chris Thompson','Brian Garcia','Kevin Wilson','Jason Moore',
        'Ryan Taylor','Daniel Thomas','Matthew Jackson','Anthony White','Mark Harris',
        'Steven Martin','Paul Robinson','Andrew Clark','Joshua Lewis','Brandon Walker',
        'Tyler Hall','Nathan Allen','Eric Young','Adam King','Scott Wright'
    )[ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1]::VARCHAR AS name,
    ARRAY_CONSTRUCT(
        'HVAC','HVAC','HVAC','HVAC','HVAC',
        'PLUMBING','PLUMBING','PLUMBING','PLUMBING','PLUMBING',
        'ELECTRICAL','ELECTRICAL','ELECTRICAL','ELECTRICAL','ELECTRICAL',
        'GENERAL','GENERAL','GENERAL','GENERAL','GENERAL',
        'HVAC','PLUMBING','ELECTRICAL','GENERAL','HVAC'
    )[ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1]::VARCHAR AS specialty,
    ROUND(UNIFORM(35,85,RANDOM()) + RANDOM()/10000000000000000000, 2) AS hourly_rate,
    CASE WHEN UNIFORM(1,100,RANDOM()) <= 92 THEN 'ACTIVE' ELSE 'ON_LEAVE' END AS status,
    DATEADD(day, -UNIFORM(180,2500,RANDOM()), CURRENT_DATE()) AS hire_date,
    ('480-' || LPAD(UNIFORM(200,999,RANDOM())::VARCHAR,3,'0') || '-' || LPAD(UNIFORM(1000,9999,RANDOM())::VARCHAR,4,'0')) AS phone
FROM TABLE(GENERATOR(ROWCOUNT => 25));

-- ============================================================
-- PRICEBOOK_ITEM (100 items)
-- ============================================================
INSERT INTO PRICEBOOK_ITEM (name, category, description, unit_price, cost, markup_pct, tier, active)
SELECT
    ARRAY_CONSTRUCT(
        'Diagnostic Fee','Service Call Fee','Emergency Call Fee','After Hours Fee',
        'AC Unit 2 Ton','AC Unit 3 Ton','AC Unit 5 Ton','Furnace Standard','Furnace High-Eff',
        'Heat Pump 2 Ton','Heat Pump 3 Ton','Thermostat Basic','Thermostat Smart','Thermostat Pro',
        'Ductwork Linear Ft','Duct Cleaning','Refrigerant R-410A lb','Compressor Replace',
        'Blower Motor Replace','Capacitor Replace','Contactor Replace','Fan Blade Replace',
        'Water Heater 40gal','Water Heater 50gal','Water Heater Tankless','Garbage Disposal',
        'Faucet Install','Toilet Install','Sump Pump','Pipe Repair Per Ft',
        'Panel Upgrade 200A','Outlet Install','Switch Install','Ceiling Fan Install',
        'Light Fixture Install','Circuit Breaker','GFCI Outlet','Whole Home Surge',
        'Generator Install','EV Charger Install','Copper Wire Per Ft','Conduit Per Ft',
        'Insulation Per SqFt','Air Filter Standard','Air Filter HEPA','UV Light System',
        'Humidifier Whole Home','Dehumidifier','Zoning System','Mini Split Install',
        'Boiler Install','Radiant Floor Per SqFt','Gas Line Per Ft','Backflow Preventer',
        'Sewer Line Repair','Drain Cleaning','Hydro Jetting','Camera Inspection',
        'Septic Pump','Well Pump','Expansion Tank','PRV Install',
        'Water Softener','Water Filter System','Recirculating Pump','Leak Detection',
        'Smoke Detector','CO Detector','Security Panel','Doorbell Camera',
        'Landscape Lighting','Pool Equipment','Solar Panel Per Watt','Battery Backup',
        'Attic Fan','Exhaust Fan','Range Hood','Dryer Vent Clean',
        'Annual HVAC Tune-Up','Annual Plumbing Inspect','Annual Electrical Inspect','Warranty Extension 1yr',
        'Maintenance Plan Basic','Maintenance Plan Premium','Permit Fee Residential','Permit Fee Commercial',
        'Crane Rental Half Day','Crane Rental Full Day','Dumpster Rental','Scaffold Rental',
        'Apprentice Labor Hr','Journeyman Labor Hr','Master Labor Hr','Project Manager Hr',
        'Travel Charge Per Mile','Material Markup','Disposal Fee','Equipment Rental Day',
        'Subcontractor Markup','Tax Exempt Processing','Rush Order Fee','Design Consultation'
    )[ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1]::VARCHAR AS name,
    ARRAY_CONSTRUCT(
        'SERVICE_FEE','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'MATERIAL','SERVICE_FEE','MATERIAL','LABOR',
        'LABOR','MATERIAL','MATERIAL','MATERIAL',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'LABOR','LABOR','EQUIPMENT','MATERIAL',
        'EQUIPMENT','LABOR','LABOR','LABOR',
        'LABOR','MATERIAL','MATERIAL','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','MATERIAL','MATERIAL',
        'MATERIAL','MATERIAL','MATERIAL','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'EQUIPMENT','MATERIAL','MATERIAL','EQUIPMENT',
        'LABOR','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','LABOR',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','SERVICE_FEE',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','SERVICE_FEE',
        'SERVICE_FEE','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE',
        'SERVICE_FEE','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE',
        'SERVICE_FEE','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE',
        'LABOR','LABOR','LABOR','LABOR',
        'SERVICE_FEE','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE',
        'SERVICE_FEE','SERVICE_FEE','SERVICE_FEE','SERVICE_FEE'
    )[ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1]::VARCHAR AS category,
    'Standard pricebook item' AS description,
    ROUND(UNIFORM(25,15000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS unit_price,
    ROUND(UNIFORM(15,10000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS cost,
    ROUND(UNIFORM(15,65,RANDOM()) + RANDOM()/10000000000000000000, 1) AS markup_pct,
    ARRAY_CONSTRUCT('ECONOMY','STANDARD','STANDARD','STANDARD','PREMIUM')[UNIFORM(0,4,RANDOM())]::VARCHAR AS tier,
    TRUE AS active
FROM TABLE(GENERATOR(ROWCOUNT => 100));

-- ============================================================
-- PROJECTS (~200 projects)
-- ============================================================
INSERT INTO PROJECT (customer_id, name, description, status, budget, actual_cost, start_date, end_date)
SELECT
    UNIFORM(1,500,RANDOM()) AS customer_id,
    ARRAY_CONSTRUCT(
        'HVAC Replacement','Plumbing Renovation','Electrical Upgrade','New Construction HVAC',
        'Retrofit Cooling','Boiler Replacement','Ductwork Install','Service Agreement',
        'Emergency Repair','Preventive Maintenance','Building Automation','Energy Audit',
        'Rooftop Unit Install','Chiller Replacement','Piping Renovation','Fire Suppression',
        'Generator Install','Solar Integration','EV Infrastructure','Lighting Retrofit'
    )[UNIFORM(0,19,RANDOM())]::VARCHAR || ' - Phase ' || UNIFORM(1,5,RANDOM())::VARCHAR AS name,
    'Field service project' AS description,
    ARRAY_CONSTRUCT('PLANNING','ACTIVE','ACTIVE','ACTIVE','ACTIVE','COMPLETED','COMPLETED','ON_HOLD')[UNIFORM(0,7,RANDOM())]::VARCHAR AS status,
    ROUND(UNIFORM(5000,500000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS budget,
    ROUND(UNIFORM(3000,480000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS actual_cost,
    DATEADD(day, -UNIFORM(30,365,RANDOM()), CURRENT_DATE()) AS start_date,
    CASE WHEN UNIFORM(1,10,RANDOM()) <= 4
         THEN DATEADD(day, UNIFORM(30,180,RANDOM()), CURRENT_DATE())
         ELSE DATEADD(day, -UNIFORM(1,29,RANDOM()), CURRENT_DATE())
    END AS end_date
FROM TABLE(GENERATOR(ROWCOUNT => 200));

-- ============================================================
-- PROJECT_PHASE (~600 phases, ~3 per project)
-- ============================================================
INSERT INTO PROJECT_PHASE (project_id, name, budget, actual_cost, status, start_date, end_date, sort_order)
SELECT
    p.id AS project_id,
    ARRAY_CONSTRUCT('Design & Planning','Demolition & Prep','Rough-In','Equipment Install','Testing & Commissioning','Closeout')[ph.phase_num - 1]::VARCHAR AS name,
    ROUND(p.budget * ARRAY_CONSTRUCT(0.10, 0.15, 0.25, 0.30, 0.12, 0.08)[ph.phase_num - 1]::FLOAT, 2) AS budget,
    ROUND(p.actual_cost * ARRAY_CONSTRUCT(0.12, 0.14, 0.28, 0.28, 0.10, 0.08)[ph.phase_num - 1]::FLOAT, 2) AS actual_cost,
    CASE
        WHEN ph.phase_num <= 2 THEN 'COMPLETED'
        WHEN ph.phase_num = 3 THEN ARRAY_CONSTRUCT('IN_PROGRESS','COMPLETED','IN_PROGRESS')[UNIFORM(0,2,RANDOM())]::VARCHAR
        ELSE 'PENDING'
    END AS status,
    DATEADD(day, (ph.phase_num - 1) * 30, p.start_date) AS start_date,
    DATEADD(day, ph.phase_num * 30, p.start_date) AS end_date,
    ph.phase_num AS sort_order
FROM PROJECT p
CROSS JOIN (SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS phase_num FROM TABLE(GENERATOR(ROWCOUNT => 6))) ph
WHERE ph.phase_num <= UNIFORM(2,6,RANDOM(p.id));

-- ============================================================
-- INVENTORY_ITEM (150 items)
-- ============================================================
INSERT INTO INVENTORY_ITEM (sku, name, category, unit_cost, qty_on_hand, reorder_point, location)
SELECT
    'SKU-' || LPAD(ROW_NUMBER() OVER (ORDER BY SEQ4())::VARCHAR, 5, '0') AS sku,
    ARRAY_CONSTRUCT(
        'Copper Pipe 1/2"','Copper Pipe 3/4"','Copper Pipe 1"','PVC Pipe 2"','PVC Pipe 4"',
        'Wire 12AWG 250ft','Wire 14AWG 250ft','Wire 10AWG 100ft','Romex 12/2 250ft','Conduit EMT 1/2"',
        'R-410A Refrigerant 25lb','R-22 Refrigerant 30lb','Refrigerant Oil Qt','Brazing Rod Pack',
        'Solder Roll','Flux Paste','Teflon Tape','Pipe Dope','PVC Cement','Copper Fittings Assort',
        'Capacitor 45/5','Capacitor 35/5','Capacitor 60/5','Contactor 2-Pole','Contactor 3-Pole',
        'Thermostat Wire 250ft','Low Voltage Wire 100ft','Disconnect Box 60A','Fuse 30A Pack',
        'Filter 16x25x1','Filter 20x25x1','Filter 16x20x1','Filter HEPA 16x25','Filter Media Roll',
        'Compressor Scroll 2T','Compressor Scroll 3T','Compressor Scroll 5T','Blower Motor 1/2HP',
        'Blower Motor 3/4HP','Condenser Fan Motor','Evaporator Coil 2T','Evaporator Coil 3T',
        'Condensing Coil 2T','Condensing Coil 3T','TXV Valve','Service Valve Set',
        'Copper Tubing 3/8 50ft','Copper Tubing 5/8 50ft','Copper Tubing 7/8 50ft','Line Set 25ft',
        'Drain Pan','Float Switch','Condensate Pump','UV Light Bulb',
        'Belt A42','Belt A48','Belt A51','Bearing Set','Motor Mount Kit',
        'Toilet Wax Ring','Supply Line SS','Shut-off Valve 1/2"','P-Trap 1-1/2"',
        'Angle Stop','Ball Valve 3/4"','Gate Valve 1"','Check Valve 1"',
        'Outlet 15A','Outlet 20A','GFCI Outlet','Switch Single','Switch 3-Way',
        'Switch Dimmer','Junction Box','Wire Nuts Assort','Breaker 15A','Breaker 20A',
        'Breaker 30A','Breaker 40A 2P','Panel Cover','Grounding Rod','Grounding Wire',
        'Smoke Detector','CO Detector','Doorbell Transformer','Low Voltage Plate',
        'Duct Tape','Mastic Sealant','Insulation Wrap','Sheet Metal 26ga','Sheet Metal Screws',
        'Flex Duct 6"','Flex Duct 8"','Register 4x10','Register 6x12','Grille 14x14',
        'Damper 6"','Damper 8"','Plenum Box','Boot 4x10','Start Collar 6"',
        'Hanger Strap Roll','Threaded Rod 3/8','Concrete Anchor Pack','Unistrut 10ft',
        'Vibration Pad','Spring Isolator','Flashing Kit','Roof Curb','Pitch Pocket',
        'Gas Flex Connector','Gas Valve','Ignitor','Flame Sensor','Pressure Switch',
        'Limit Switch','Transformer 24V','Relay DPDT','Sequencer','Fan Relay',
        'Expansion Tank 2gal','PRV 3/4"','Mixing Valve','Anode Rod','Element 4500W',
        'Water Heater Connector','Gas Line Fitting Pack','Pipe Hanger Assort','Reducer Assort',
        'Coupling Pack','Elbow Pack','Tee Pack','Cap Pack','Union Pack',
        'Cleanout Plug','Test Plug','Fernco Coupling','PEX Crimps Assort','PEX Tubing 100ft',
        'Safety Glasses','Work Gloves','Hard Hat','Ear Plugs Box','First Aid Kit',
        'Fire Extinguisher','Caution Tape','Drop Cloth','Boot Covers Box','Disposable Masks Box'
    )[ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1]::VARCHAR AS name,
    ARRAY_CONSTRUCT('PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'CONSUMABLES','CONSUMABLES','CONSUMABLES','CONSUMABLES',
        'CONSUMABLES','CONSUMABLES','CONSUMABLES','CONSUMABLES','CONSUMABLES','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'CONSUMABLES','CONSUMABLES','CONSUMABLES','CONSUMABLES','CONSUMABLES',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','EQUIPMENT','EQUIPMENT',
        'EQUIPMENT','EQUIPMENT','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'CONSUMABLES','CONSUMABLES','CONSUMABLES','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS',
        'PARTS','PARTS','PARTS','PARTS','PARTS',
        'TOOLS','TOOLS','TOOLS','TOOLS','TOOLS',
        'TOOLS','TOOLS','CONSUMABLES','CONSUMABLES','CONSUMABLES'
    )[ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1]::VARCHAR AS category,
    ROUND(UNIFORM(1,800,RANDOM()) + RANDOM()/10000000000000000000, 2) AS unit_cost,
    UNIFORM(0,500,RANDOM()) AS qty_on_hand,
    UNIFORM(5,50,RANDOM()) AS reorder_point,
    ARRAY_CONSTRUCT('WAREHOUSE','WAREHOUSE','WAREHOUSE','TRUCK_01','TRUCK_02','TRUCK_03','TRUCK_04','TRUCK_05')[UNIFORM(0,7,RANDOM())]::VARCHAR AS location
FROM TABLE(GENERATOR(ROWCOUNT => 150));

-- ============================================================
-- JOBS (~50,000 jobs over 2 years)
-- ============================================================
INSERT INTO JOB (project_id, tech_id, customer_id, job_type, status, priority, scheduled_date, completed_date, estimated_hours, actual_hours, revenue, labor_cost, material_cost, notes)
SELECT
    CASE WHEN UNIFORM(1,100,RANDOM()) <= 60 THEN UNIFORM(1,200,RANDOM()) ELSE NULL END AS project_id,
    UNIFORM(1,25,RANDOM()) AS tech_id,
    UNIFORM(1,500,RANDOM()) AS customer_id,
    ARRAY_CONSTRUCT('INSTALL','INSTALL','REPAIR','REPAIR','REPAIR','MAINTENANCE','MAINTENANCE','INSPECTION','WARRANTY')[UNIFORM(0,8,RANDOM())]::VARCHAR AS job_type,
    ARRAY_CONSTRUCT('COMPLETED','COMPLETED','COMPLETED','COMPLETED','COMPLETED','COMPLETED','COMPLETED','IN_PROGRESS','SCHEDULED','CANCELLED','CALLBACK')[UNIFORM(0,10,RANDOM())]::VARCHAR AS status,
    ARRAY_CONSTRUCT('LOW','NORMAL','NORMAL','NORMAL','HIGH','HIGH','EMERGENCY')[UNIFORM(0,6,RANDOM())]::VARCHAR AS priority,
    DATEADD(day, -UNIFORM(0,730,RANDOM()), CURRENT_DATE()) AS scheduled_date,
    CASE WHEN UNIFORM(1,10,RANDOM()) <= 8
         THEN DATEADD(day, -UNIFORM(0,729,RANDOM()), CURRENT_DATE())
         ELSE NULL
    END AS completed_date,
    ROUND(UNIFORM(1,16,RANDOM()) + RANDOM()/10000000000000000000, 1) AS estimated_hours,
    ROUND(UNIFORM(1,20,RANDOM()) + RANDOM()/10000000000000000000, 1) AS actual_hours,
    ROUND(UNIFORM(150,25000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS revenue,
    ROUND(UNIFORM(50,8000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS labor_cost,
    ROUND(UNIFORM(0,12000,RANDOM()) + RANDOM()/10000000000000000000, 2) AS material_cost,
    ARRAY_CONSTRUCT(
        'Routine service call','Customer reported issue','Scheduled maintenance','Follow-up visit',
        'Emergency dispatch','Warranty repair','New installation','System upgrade',
        'Annual inspection','Callback from previous visit','Code compliance update','Energy audit follow-up',
        NULL, NULL, NULL
    )[UNIFORM(0,14,RANDOM())]::VARCHAR AS notes
FROM TABLE(GENERATOR(ROWCOUNT => 50000));

-- ============================================================
-- JOB_EVENT (~200,000 events, ~4 per job)
-- ============================================================
INSERT INTO JOB_EVENT (job_id, event_type, event_timestamp, notes, created_by)
SELECT
    j.id AS job_id,
    ev.event_type,
    DATEADD(minute, ev.offset_minutes, j.scheduled_date::TIMESTAMP_NTZ) AS event_timestamp,
    CASE ev.event_type
        WHEN 'DISPATCHED' THEN 'Job dispatched to tech'
        WHEN 'EN_ROUTE' THEN 'Tech en route to site'
        WHEN 'ARRIVED' THEN 'Tech arrived on site'
        WHEN 'STARTED' THEN 'Work started'
        WHEN 'COMPLETED' THEN 'Job completed'
        ELSE NULL
    END AS notes,
    'SYSTEM' AS created_by
FROM JOB j
CROSS JOIN (
    SELECT 'DISPATCHED' AS event_type, 0 AS offset_minutes
    UNION ALL SELECT 'EN_ROUTE', UNIFORM(5,30,RANDOM())
    UNION ALL SELECT 'ARRIVED', UNIFORM(30,90,RANDOM())
    UNION ALL SELECT 'STARTED', UNIFORM(35,100,RANDOM())
) ev
WHERE j.status IN ('COMPLETED','IN_PROGRESS','CALLBACK');

-- ============================================================
-- TIMESHEET_ENTRY (~500,000 entries)
-- ============================================================
INSERT INTO TIMESHEET_ENTRY (tech_id, job_id, entry_date, hours, code, is_overtime, cost, signed_off)
SELECT
    j.tech_id,
    j.id AS job_id,
    j.scheduled_date AS entry_date,
    ts.hours,
    ts.code,
    CASE WHEN ts.hours > 8 OR DAYOFWEEK(j.scheduled_date) IN (0,6) THEN TRUE ELSE FALSE END AS is_overtime,
    ROUND(ts.hours * t.hourly_rate * CASE WHEN ts.hours > 8 OR DAYOFWEEK(j.scheduled_date) IN (0,6) THEN 1.5 ELSE 1.0 END, 2) AS cost,
    CASE WHEN j.status = 'COMPLETED' THEN TRUE ELSE FALSE END AS signed_off
FROM JOB j
JOIN TECHNICIAN t ON j.tech_id = t.id
CROSS JOIN (
    SELECT ROUND(UNIFORM(1,6,RANDOM()) + RANDOM()/10000000000000000000, 1) AS hours, 'WRENCH' AS code
    UNION ALL
    SELECT ROUND(UNIFORM(0.25,1.5,RANDOM()) + RANDOM()/10000000000000000000, 1), 'DRIVE'
) ts
WHERE j.status IN ('COMPLETED','IN_PROGRESS','CALLBACK');

-- Also add admin/training time for techs
INSERT INTO TIMESHEET_ENTRY (tech_id, job_id, entry_date, hours, code, is_overtime, cost, signed_off)
SELECT
    t.id AS tech_id,
    NULL AS job_id,
    DATEADD(day, -seq.n, CURRENT_DATE()) AS entry_date,
    ROUND(UNIFORM(0.5,2.0,RANDOM()) + RANDOM()/10000000000000000000, 1) AS hours,
    ARRAY_CONSTRUCT('ADMIN','ADMIN','TRAINING','PTO')[UNIFORM(0,3,RANDOM())]::VARCHAR AS code,
    FALSE AS is_overtime,
    ROUND((UNIFORM(0.5,2.0,RANDOM()) + RANDOM()/10000000000000000000) * t.hourly_rate, 2) AS cost,
    TRUE AS signed_off
FROM TECHNICIAN t
CROSS JOIN (SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 AS n FROM TABLE(GENERATOR(ROWCOUNT => 365))) seq
WHERE UNIFORM(1,100,RANDOM()) <= 30;

-- ============================================================
-- INVENTORY_TXN (~200,000 transactions)
-- ============================================================
INSERT INTO INVENTORY_TXN (item_id, job_id, txn_type, quantity, unit_cost, txn_timestamp, notes)
SELECT
    UNIFORM(1,150,RANDOM()) AS item_id,
    j.id AS job_id,
    'CONSUME' AS txn_type,
    UNIFORM(1,5,RANDOM()) AS quantity,
    i.unit_cost,
    j.scheduled_date::TIMESTAMP_NTZ AS txn_timestamp,
    'Used on job' AS notes
FROM JOB j
JOIN INVENTORY_ITEM i ON i.id = UNIFORM(1,150,RANDOM())
WHERE j.status IN ('COMPLETED','IN_PROGRESS')
  AND UNIFORM(1,100,RANDOM()) <= 60;

-- Add receive transactions
INSERT INTO INVENTORY_TXN (item_id, job_id, txn_type, quantity, unit_cost, txn_timestamp, notes)
SELECT
    UNIFORM(1,150,RANDOM()) AS item_id,
    NULL AS job_id,
    'RECEIVE' AS txn_type,
    UNIFORM(10,100,RANDOM()) AS quantity,
    ROUND(UNIFORM(5,500,RANDOM()) + RANDOM()/10000000000000000000, 2) AS unit_cost,
    DATEADD(day, -UNIFORM(0,365,RANDOM()), CURRENT_DATE())::TIMESTAMP_NTZ AS txn_timestamp,
    'PO received' AS notes
FROM TABLE(GENERATOR(ROWCOUNT => 5000));

-- ============================================================
-- INVOICES (~30,000 invoices)
-- ============================================================
INSERT INTO INVOICE (project_id, job_id, customer_id, invoice_number, amount, tax_amount, total_amount, status, issued_date, due_date, paid_date)
SELECT
    j.project_id,
    j.id AS job_id,
    j.customer_id,
    'INV-' || LPAD(ROW_NUMBER() OVER (ORDER BY j.id)::VARCHAR, 6, '0') AS invoice_number,
    j.revenue AS amount,
    ROUND(j.revenue * 0.08, 2) AS tax_amount,
    ROUND(j.revenue * 1.08, 2) AS total_amount,
    ARRAY_CONSTRUCT('PAID','PAID','PAID','PAID','PAID','SENT','SENT','OVERDUE','DRAFT')[UNIFORM(0,8,RANDOM())]::VARCHAR AS status,
    j.completed_date AS issued_date,
    DATEADD(day, 30, j.completed_date) AS due_date,
    CASE WHEN UNIFORM(1,10,RANDOM()) <= 6
         THEN DATEADD(day, UNIFORM(5,45,RANDOM()), j.completed_date)
         ELSE NULL
    END AS paid_date
FROM JOB j
WHERE j.status = 'COMPLETED' AND j.completed_date IS NOT NULL;

-- ============================================================
-- INVOICE_LINE (~90,000 lines, ~3 per invoice)
-- ============================================================
INSERT INTO INVOICE_LINE (invoice_id, description, quantity, unit_price, amount, line_type)
SELECT
    inv.id AS invoice_id,
    CASE ln.line_num
        WHEN 1 THEN 'Labor - ' || ARRAY_CONSTRUCT('Installation','Repair','Maintenance','Inspection','Service')[UNIFORM(0,4,RANDOM())]::VARCHAR
        WHEN 2 THEN 'Materials - ' || ARRAY_CONSTRUCT('Parts','Equipment','Supplies','Fittings','Components')[UNIFORM(0,4,RANDOM())]::VARCHAR
        WHEN 3 THEN ARRAY_CONSTRUCT('Service Fee','Disposal Fee','Permit Fee','Travel Charge','Equipment Rental')[UNIFORM(0,4,RANDOM())]::VARCHAR
    END AS description,
    CASE ln.line_num
        WHEN 1 THEN ROUND(UNIFORM(1,16,RANDOM()) + RANDOM()/10000000000000000000, 1)
        WHEN 2 THEN UNIFORM(1,10,RANDOM())::FLOAT
        WHEN 3 THEN 1.0
    END AS quantity,
    CASE ln.line_num
        WHEN 1 THEN ROUND(UNIFORM(50,150,RANDOM()) + RANDOM()/10000000000000000000, 2)
        WHEN 2 THEN ROUND(UNIFORM(10,500,RANDOM()) + RANDOM()/10000000000000000000, 2)
        WHEN 3 THEN ROUND(UNIFORM(25,250,RANDOM()) + RANDOM()/10000000000000000000, 2)
    END AS unit_price,
    ROUND(quantity * unit_price, 2) AS amount,
    ARRAY_CONSTRUCT('LABOR','MATERIAL','SERVICE_FEE')[ln.line_num - 1]::VARCHAR AS line_type
FROM INVOICE inv
CROSS JOIN (SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS line_num FROM TABLE(GENERATOR(ROWCOUNT => 3))) ln;
