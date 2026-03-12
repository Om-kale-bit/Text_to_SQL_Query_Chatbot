-- ============================================================
-- COMPANY / INDUSTRY DATABASE
-- SQL Server Script
-- 20 Tables | Medium Sample Data (50-100 rows per table)
-- ============================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'CompanyIndustryDB')
    DROP DATABASE CompanyIndustryDB;
GO

CREATE DATABASE CompanyIndustryDB;
GO

USE CompanyIndustryDB;
GO

-- ============================================================
-- TABLE 1: COUNTRIES
-- ============================================================
CREATE TABLE Countries (
    CountryID     INT PRIMARY KEY IDENTITY(1,1),
    CountryName   VARCHAR(100) NOT NULL,
    CountryCode   CHAR(3) NOT NULL UNIQUE,
    Region        VARCHAR(100),
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO Countries (CountryName, CountryCode, Region) VALUES
('United States',   'USA', 'North America'),
('United Kingdom',  'GBR', 'Europe'),
('Germany',         'DEU', 'Europe'),
('India',           'IND', 'Asia'),
('China',           'CHN', 'Asia'),
('Japan',           'JPN', 'Asia'),
('Canada',          'CAN', 'North America'),
('Australia',       'AUS', 'Oceania'),
('Brazil',          'BRA', 'South America'),
('France',          'FRA', 'Europe'),
('Italy',           'ITA', 'Europe'),
('Mexico',          'MEX', 'North America'),
('South Korea',     'KOR', 'Asia'),
('Netherlands',     'NLD', 'Europe'),
('Singapore',       'SGP', 'Asia'),
('Sweden',          'SWE', 'Europe'),
('Norway',          'NOR', 'Europe'),
('South Africa',    'ZAF', 'Africa'),
('UAE',             'ARE', 'Asia'),
('Argentina',       'ARG', 'South America');
GO

-- ============================================================
-- TABLE 2: DEPARTMENTS
-- ============================================================
CREATE TABLE Departments (
    DepartmentID   INT PRIMARY KEY IDENTITY(1,1),
    DepartmentName VARCHAR(100) NOT NULL UNIQUE,
    DepartmentCode VARCHAR(10) NOT NULL UNIQUE,
    Location       VARCHAR(100),
    Budget         DECIMAL(15,2),
    CreatedAt      DATETIME DEFAULT GETDATE()
);

INSERT INTO Departments (DepartmentName, DepartmentCode, Location, Budget) VALUES
('Human Resources',       'HR',   'HQ - Floor 1',  1500000.00),
('Finance',               'FIN',  'HQ - Floor 2',  2000000.00),
('Information Technology','IT',   'HQ - Floor 3',  3500000.00),
('Sales',                 'SAL',  'HQ - Floor 4',  5000000.00),
('Marketing',             'MKT',  'HQ - Floor 5',  2500000.00),
('Manufacturing',         'MFG',  'Plant A',       8000000.00),
('Quality Assurance',     'QA',   'Plant A',       1200000.00),
('Procurement',           'PRC',  'HQ - Floor 2',  4000000.00),
('Logistics',             'LOG',  'Warehouse B',   3000000.00),
('Research & Development','RND',  'Lab Block C',   6000000.00),
('Customer Support',      'CS',   'HQ - Floor 1',  1000000.00),
('Legal',                 'LGL',  'HQ - Floor 6',   800000.00),
('Operations',            'OPS',  'Plant B',       7000000.00),
('Administration',        'ADM',  'HQ - Floor 1',   600000.00),
('Health & Safety',       'HSE',  'Plant A',        500000.00);
GO

-- ============================================================
-- TABLE 3: JOB ROLES
-- ============================================================
CREATE TABLE JobRoles (
    JobRoleID    INT PRIMARY KEY IDENTITY(1,1),
    JobTitle     VARCHAR(100) NOT NULL UNIQUE,
    JobGrade     VARCHAR(10),
    MinSalary    DECIMAL(12,2),
    MaxSalary    DECIMAL(12,2),
    DepartmentID INT FOREIGN KEY REFERENCES Departments(DepartmentID)
);

INSERT INTO JobRoles (JobTitle, JobGrade, MinSalary, MaxSalary, DepartmentID) VALUES
('CEO',                     'L10', 200000, 500000, 14),
('CTO',                     'L10', 180000, 400000,  3),
('CFO',                     'L10', 180000, 380000,  2),
('HR Manager',              'L7',   70000, 120000,  1),
('HR Specialist',           'L5',   45000,  75000,  1),
('Financial Analyst',       'L5',   55000,  90000,  2),
('Accountant',              'L4',   45000,  70000,  2),
('Software Engineer',       'L6',   80000, 140000,  3),
('Senior Software Engineer','L7',  100000, 170000,  3),
('IT Support Specialist',   'L4',   40000,  65000,  3),
('Sales Manager',           'L7',   70000, 130000,  4),
('Sales Executive',         'L5',   40000,  80000,  4),
('Marketing Manager',       'L7',   70000, 120000,  5),
('Marketing Analyst',       'L5',   45000,  80000,  5),
('Plant Manager',           'L8',  100000, 160000,  6),
('Production Supervisor',   'L6',   60000, 100000,  6),
('Machine Operator',        'L3',   30000,  50000,  6),
('QA Engineer',             'L6',   65000, 105000,  7),
('Procurement Officer',     'L5',   50000,  85000,  8),
('Logistics Coordinator',   'L5',   45000,  75000,  9),
('R&D Engineer',            'L7',   85000, 145000, 10),
('Customer Support Agent',  'L4',   35000,  55000, 11),
('Legal Counsel',           'L8',  110000, 180000, 12),
('Operations Manager',      'L8',  100000, 155000, 13),
('Safety Officer',          'L5',   50000,  80000, 15);
GO

-- ============================================================
-- TABLE 4: EMPLOYEES
-- ============================================================
CREATE TABLE Employees (
    EmployeeID    INT PRIMARY KEY IDENTITY(1,1),
    FirstName     VARCHAR(50) NOT NULL,
    LastName      VARCHAR(50) NOT NULL,
    Email         VARCHAR(100) NOT NULL UNIQUE,
    Phone         VARCHAR(20),
    HireDate      DATE NOT NULL,
    DepartmentID  INT FOREIGN KEY REFERENCES Departments(DepartmentID),
    JobRoleID     INT FOREIGN KEY REFERENCES JobRoles(JobRoleID),
    ManagerID     INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    Salary        DECIMAL(12,2),
    Status        VARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active','Inactive','On Leave')),
    CountryID     INT FOREIGN KEY REFERENCES Countries(CountryID),
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO Employees (FirstName, LastName, Email, Phone, HireDate, DepartmentID, JobRoleID, ManagerID, Salary, Status, CountryID) VALUES
('James',    'Anderson',  'james.anderson@company.com',   '555-0101', '2010-03-15',  14,  1, NULL,   350000, 'Active', 1),
('Sarah',    'Mitchell',  'sarah.mitchell@company.com',   '555-0102', '2012-07-20',   3,  2,    1,   250000, 'Active', 1),
('Robert',   'Chen',      'robert.chen@company.com',      '555-0103', '2011-05-10',   2,  3,    1,   220000, 'Active', 1),
('Emily',    'Watson',    'emily.watson@company.com',     '555-0104', '2015-01-08',   1,  4,    1,    95000, 'Active', 2),
('Michael',  'Patel',     'michael.patel@company.com',    '555-0105', '2016-09-12',   2,  6,    3,    75000, 'Active', 4),
('Jessica',  'Brown',     'jessica.brown@company.com',    '555-0106', '2017-03-22',   3,  9,    2,   130000, 'Active', 1),
('David',    'Kim',       'david.kim@company.com',        '555-0107', '2018-06-01',   3,  8,    2,    95000, 'Active', 13),
('Laura',    'Garcia',    'laura.garcia@company.com',     '555-0108', '2019-11-15',   4, 11,    1,   110000, 'Active', 1),
('Chris',    'Johnson',   'chris.johnson@company.com',    '555-0109', '2020-02-28',   4, 12,    8,    60000, 'Active', 1),
('Angela',   'Lee',       'angela.lee@company.com',       '555-0110', '2018-04-10',   5, 13,    1,    95000, 'Active', 2),
('Tom',      'Wilson',    'tom.wilson@company.com',       '555-0111', '2015-08-19',   6, 15,    1,   140000, 'Active', 1),
('Nina',     'Sharma',    'nina.sharma@company.com',      '555-0112', '2017-12-05',   7, 18,   11,    80000, 'Active', 4),
('Carlos',   'Rivera',    'carlos.rivera@company.com',    '555-0113', '2019-07-22',   8, 19,    1,    70000, 'Active', 9),
('Sophie',   'Müller',    'sophie.muller@company.com',    '555-0114', '2016-03-14',   9, 20,    1,    65000, 'Active', 3),
('Kevin',    'Tanaka',    'kevin.tanaka@company.com',     '555-0115', '2014-10-30',  10, 21,    2,   120000, 'Active', 6),
('Rachel',   'Adams',     'rachel.adams@company.com',     '555-0116', '2021-01-11',  11, 22,    1,    45000, 'Active', 1),
('Brian',    'Clark',     'brian.clark@company.com',      '555-0117', '2013-05-25',  12, 23,    1,   150000, 'Active', 1),
('Priya',    'Nair',      'priya.nair@company.com',       '555-0118', '2020-09-03',   2,  7,    3,    55000, 'Active', 4),
('Mark',     'Evans',     'mark.evans@company.com',       '555-0119', '2019-04-17',   6, 16,   11,    85000, 'Active', 1),
('Lisa',     'Thompson',  'lisa.thompson@company.com',    '555-0120', '2022-02-14',   5, 14,   10,    60000, 'Active', 1),
('Daniel',   'Harris',    'daniel.harris@company.com',    '555-0121', '2018-11-08',   3,  8,    2,    92000, 'Active', 7),
('Aisha',    'Omar',      'aisha.omar@company.com',       '555-0122', '2021-06-20',   1,  5,    4,    52000, 'Active', 19),
('Paul',     'White',     'paul.white@company.com',       '555-0123', '2017-08-30',   6, 17,   19,    42000, 'Active', 1),
('Grace',    'Scott',     'grace.scott@company.com',      '555-0124', '2020-05-13',   4, 12,    8,    58000, 'Active', 8),
('Henry',    'Martin',    'henry.martin@company.com',     '555-0125', '2015-12-01',  13, 24,    1,   130000, 'Active', 1),
('Olivia',   'Jackson',   'olivia.jackson@company.com',  '555-0126', '2022-08-10',   3, 10,    2,    50000, 'Active', 1),
('Ethan',    'Young',     'ethan.young@company.com',      '555-0127', '2019-03-19',   7, 18,   11,    78000, 'Active', 7),
('Mia',      'Walker',    'mia.walker@company.com',       '555-0128', '2023-01-09',  11, 22,    1,    42000, 'Active', 1),
('Jason',    'Hall',      'jason.hall@company.com',       '555-0129', '2016-07-27',   8, 19,    1,    68000, 'Active', 6),
('Natalie',  'Allen',     'natalie.allen@company.com',    '555-0130', '2021-10-05',   9, 20,    1,    63000, 'Active', 1),
('Victor',   'Lewis',     'victor.lewis@company.com',     '555-0131', '2014-04-22',  10, 21,    2,   115000, 'Active', 4),
('Zoe',      'Robinson',  'zoe.robinson@company.com',     '555-0132', '2020-12-18',   2,  6,    3,    72000, 'Active', 2),
('Aaron',    'Baker',     'aaron.baker@company.com',      '555-0133', '2018-02-14',   6, 17,   19,    38000, 'Active', 1),
('Chloe',    'Nelson',    'chloe.nelson@company.com',     '555-0134', '2022-04-25',  15, 25,    1,    62000, 'Active', 1),
('Dylan',    'Carter',    'dylan.carter@company.com',     '555-0135', '2019-09-16',   3,  8,    6,    88000, 'Active', 1),
('Hannah',   'Mitchell',  'hannah.mitchell@company.com', '555-0136', '2021-07-07',   4, 12,    8,    55000, 'Active', 10),
('Ryan',     'Perez',     'ryan.perez@company.com',       '555-0137', '2016-11-23',   5, 14,   10,    62000, 'Active', 12),
('Samantha', 'Roberts',   'samantha.roberts@company.com','555-0138', '2020-08-30',   1,  5,    4,    49000, 'Active', 1),
('Jack',     'Turner',    'jack.turner@company.com',      '555-0139', '2017-06-12',  13, 24,   25,    75000, 'Active', 1),
('Emma',     'Phillips',  'emma.phillips@company.com',   '555-0140', '2023-03-27',  11, 22,    1,    40000, 'Active', 3),
('Liam',     'Campbell',  'liam.campbell@company.com',   '555-0141', '2018-10-04',   6, 16,   11,    82000, 'Active', 7),
('Sofia',    'Parker',    'sofia.parker@company.com',    '555-0142', '2022-06-15',   3,  8,    6,    85000, 'Active', 1),
('Noah',     'Edwards',   'noah.edwards@company.com',    '555-0143', '2019-02-28',   7, 18,   11,    76000, 'Active', 1),
('Isabella', 'Collins',   'isabella.collins@company.com','555-0144', '2021-04-19',   2,  7,    3,    58000, 'Active', 2),
('Lucas',    'Stewart',   'lucas.stewart@company.com',   '555-0145', '2015-09-08',  12, 23,   17,    95000, 'Active', 1),
('Ava',      'Morris',    'ava.morris@company.com',      '555-0146', '2020-11-22',  10, 21,   15,   110000, 'Active', 4),
('Oliver',   'Rogers',    'oliver.rogers@company.com',   '555-0147', '2023-05-14',   4, 12,    8,    52000, 'Active', 5),
('Madison',  'Reed',      'madison.reed@company.com',    '555-0148', '2022-09-01',   5, 14,   10,    57000, 'Active', 1),
('Elijah',   'Cook',      'elijah.cook@company.com',     '555-0149', '2018-03-11',   8, 19,   13,    65000, 'Active', 1),
('Charlotte','Bailey',    'charlotte.bailey@company.com','555-0150', '2016-01-20',   9, 20,   14,    61000, 'Active', 6);
GO

-- ============================================================
-- TABLE 5: PRODUCT CATEGORIES
-- ============================================================
CREATE TABLE ProductCategories (
    CategoryID   INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description  VARCHAR(255),
    IsActive     BIT DEFAULT 1
);

INSERT INTO ProductCategories (CategoryName, Description) VALUES
('Industrial Machinery',    'Heavy-duty machines for manufacturing processes'),
('Electrical Components',   'Wires, switches, circuit boards and related items'),
('Raw Materials',           'Base materials for manufacturing'),
('Safety Equipment',        'PPE and workplace safety products'),
('Packaging Materials',     'Boxes, wraps, tapes and shipping supplies'),
('Chemical Products',       'Industrial chemicals and solvents'),
('Electronic Devices',      'Sensors, controllers and computing units'),
('Hand Tools',              'Manually operated tools for assembly and repair'),
('Power Tools',             'Electrically powered tools'),
('Measuring Instruments',   'Gauges, meters, calipers and precision tools'),
('Fasteners & Hardware',    'Bolts, nuts, screws and fittings'),
('Lubricants & Oils',       'Machine lubrication and hydraulic fluids'),
('Conveyor Systems',        'Belt and roller conveyor components'),
('Automation & Robotics',   'Robotic arms and automated systems'),
('Office Supplies',         'Stationery and office equipment');
GO

-- ============================================================
-- TABLE 6: PRODUCTS
-- ============================================================
CREATE TABLE Products (
    ProductID      INT PRIMARY KEY IDENTITY(1,1),
    ProductName    VARCHAR(150) NOT NULL,
    ProductCode    VARCHAR(50) NOT NULL UNIQUE,
    CategoryID     INT FOREIGN KEY REFERENCES ProductCategories(CategoryID),
    UnitPrice      DECIMAL(12,2) NOT NULL,
    CostPrice      DECIMAL(12,2) NOT NULL,
    UnitOfMeasure  VARCHAR(20) DEFAULT 'Unit',
    MinStockLevel  INT DEFAULT 10,
    IsActive       BIT DEFAULT 1,
    CreatedAt      DATETIME DEFAULT GETDATE()
);

INSERT INTO Products (ProductName, ProductCode, CategoryID, UnitPrice, CostPrice, UnitOfMeasure, MinStockLevel) VALUES
('CNC Milling Machine X200',    'PRD-001', 1,  45000.00, 32000.00, 'Unit',   2),
('Hydraulic Press HP-500',      'PRD-002', 1,  28000.00, 19000.00, 'Unit',   2),
('Industrial Lathe L300',       'PRD-003', 1,  35000.00, 24000.00, 'Unit',   2),
('3-Phase Motor 15kW',          'PRD-004', 2,    850.00,   550.00, 'Unit',  20),
('Circuit Breaker 100A',        'PRD-005', 2,    120.00,    75.00, 'Unit',  50),
('Copper Wire 10mm Roll',       'PRD-006', 2,    200.00,   130.00, 'Roll',  30),
('Steel Sheet 2mm x 1m x 2m',  'PRD-007', 3,    180.00,   110.00, 'Sheet', 100),
('Aluminium Bar 50mm x 3m',     'PRD-008', 3,    145.00,    90.00, 'Bar',   80),
('Polypropylene Granules 25kg', 'PRD-009', 3,     95.00,    60.00, 'Bag',   50),
('Safety Helmet Class A',       'PRD-010', 4,     35.00,    18.00, 'Unit',  100),
('Safety Goggles Anti-Fog',     'PRD-011', 4,     22.00,    12.00, 'Unit',  100),
('High-Vis Jacket XL',          'PRD-012', 4,     45.00,    25.00, 'Unit',   80),
('Cardboard Box 40x30x30',      'PRD-013', 5,      2.50,     1.20, 'Unit', 500),
('Bubble Wrap Roll 50m',        'PRD-014', 5,     28.00,    15.00, 'Roll',  50),
('Industrial Solvent IPA 1L',   'PRD-015', 6,     18.00,    10.00, 'Litre', 50),
('Degreaser Spray 500ml',       'PRD-016', 6,     12.00,     6.50, 'Unit',  60),
('Temperature Sensor PT100',    'PRD-017', 7,     95.00,    55.00, 'Unit',  30),
('PLC Controller S7-300',       'PRD-018', 7,   2200.00,  1500.00, 'Unit',   5),
('Pressure Transducer 0-10bar', 'PRD-019', 7,    220.00,   140.00, 'Unit',  20),
('Angle Grinder 4.5"',          'PRD-020', 9,    110.00,    65.00, 'Unit',  20),
('Electric Drill 13mm',         'PRD-021', 9,     95.00,    55.00, 'Unit',  20),
('Torque Wrench 1/2"',          'PRD-022', 8,     75.00,    40.00, 'Unit',  25),
('Digital Vernier Caliper',     'PRD-023',10,     55.00,    28.00, 'Unit',  30),
('Micrometer 0-25mm',           'PRD-024',10,     80.00,    45.00, 'Unit',  25),
('M10 Bolt Hex 50mm (Box/100)', 'PRD-025',11,     18.00,     9.00, 'Box',  100),
('M8 Nut (Box/200)',            'PRD-026',11,     10.00,     5.00, 'Box',  100),
('Machine Oil ISO 46 20L',      'PRD-027',12,     85.00,    50.00, 'Drum',  20),
('Hydraulic Fluid HM46 20L',    'PRD-028',12,     95.00,    58.00, 'Drum',  20),
('Belt Conveyor 3m Section',    'PRD-029',13,   1800.00,  1200.00, 'Unit',   3),
('Robotic Arm 6-Axis',          'PRD-030',14, 120000.00, 85000.00, 'Unit',   1);
GO

-- ============================================================
-- TABLE 7: SUPPLIERS
-- ============================================================
CREATE TABLE Suppliers (
    SupplierID    INT PRIMARY KEY IDENTITY(1,1),
    SupplierName  VARCHAR(150) NOT NULL,
    ContactName   VARCHAR(100),
    Email         VARCHAR(100),
    Phone         VARCHAR(20),
    Address       VARCHAR(255),
    CountryID     INT FOREIGN KEY REFERENCES Countries(CountryID),
    PaymentTerms  VARCHAR(50) DEFAULT 'Net 30',
    Rating        DECIMAL(3,1) CHECK (Rating BETWEEN 1.0 AND 5.0),
    IsActive      BIT DEFAULT 1,
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO Suppliers (SupplierName, ContactName, Email, Phone, Address, CountryID, PaymentTerms, Rating) VALUES
('Precision Machines Ltd',       'Alan Ford',      'alan@precisionmachines.com',    '1-800-1001', '100 Industry Ave, Detroit',       1, 'Net 30', 4.7),
('ElectroTech Components',       'Mia Zhang',      'mia@electrotech.cn',            '86-21-1002', '88 Tech Road, Shanghai',           5, 'Net 45', 4.5),
('SteelWorks Global',            'Bruno Müller',   'bruno@steelworks.de',           '49-69-1003', '22 Stahl Strasse, Frankfurt',      3, 'Net 30', 4.8),
('SafeGuard Supplies',           'Emma Clark',     'emma@safeguard.co.uk',          '44-20-1004', '55 Safety Lane, Birmingham',       2, 'Net 15', 4.6),
('PackagePro Solutions',         'Raj Singh',      'raj@packagepro.in',             '91-22-1005', '200 Pack Nagar, Mumbai',           4, 'Net 30', 4.2),
('ChemCore Industries',          'Yuki Tanaka',    'yuki@chemcore.jp',              '81-3-1006',  '77 Chem Ave, Tokyo',               6, 'Net 45', 4.4),
('AutoSense Electronics',        'Carlos Vega',    'carlos@autosense.mx',           '52-55-1007', '33 Sensor Blvd, Mexico City',     12, 'Net 30', 4.3),
('FastFasten Hardware',          'Linda Park',     'linda@fastfasten.kr',           '82-2-1008',  '10 Nut Street, Seoul',            13, 'Net 30', 4.6),
('LubriMax Oils',                'Pierre Dubois',  'pierre@lubrimax.fr',            '33-1-1009',  '15 Oil Route, Paris',             10, 'Net 30', 4.5),
('ConveyorTech Systems',         'Anna Rossi',     'anna@conveyortech.it',          '39-2-1010',  '44 Belt Road, Milan',             11, 'Net 45', 4.7),
('Robolink Automation',          'Lars Hansen',    'lars@robolink.se',              '46-8-1011',  '99 Robot Way, Stockholm',         16, 'Net 60', 4.9),
('MeasurePro Instruments',       'John Nguyen',    'john@measurepro.com',           '1-800-1012', '500 Precision Dr, Chicago',        1, 'Net 30', 4.5),
('PowerTool Masters',            'Kevin O''Brien', 'kevin@ptmasters.com.au',        '61-2-1013',  '8 Power St, Sydney',               8, 'Net 30', 4.3),
('WireMesh Electricals',         'David Lee',      'david@wiremesh.sg',             '65-6-1014',  '20 Wire Ave, Singapore',          15, 'Net 30', 4.6),
('NorthPack Packaging',          'Sofia Eriksson', 'sofia@northpack.no',            '47-22-1015', '12 Pack Street, Oslo',            17, 'Net 30', 4.2);
GO

-- ============================================================
-- TABLE 8: WAREHOUSES
-- ============================================================
CREATE TABLE Warehouses (
    WarehouseID   INT PRIMARY KEY IDENTITY(1,1),
    WarehouseName VARCHAR(100) NOT NULL,
    Location      VARCHAR(200),
    ManagerID     INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    Capacity      INT,
    IsActive      BIT DEFAULT 1
);

INSERT INTO Warehouses (WarehouseName, Location, ManagerID, Capacity) VALUES
('Main Warehouse A',      'Plant Site - Block A',      14,  50000),
('Finished Goods Store',  'Plant Site - Block B',      25,  30000),
('Raw Materials Store',   'Plant Site - Block C',      30,  40000),
('Spare Parts Store',     'HQ - Basement',             13,  10000),
('Export Dispatch Bay',   'Port Access Road - Bay 1',  14,  20000);
GO

-- ============================================================
-- TABLE 9: INVENTORY
-- ============================================================
CREATE TABLE Inventory (
    InventoryID   INT PRIMARY KEY IDENTITY(1,1),
    ProductID     INT NOT NULL FOREIGN KEY REFERENCES Products(ProductID),
    WarehouseID   INT NOT NULL FOREIGN KEY REFERENCES Warehouses(WarehouseID),
    QuantityOnHand  INT DEFAULT 0,
    QuantityReserved INT DEFAULT 0,
    LastUpdated   DATETIME DEFAULT GETDATE(),
    UNIQUE (ProductID, WarehouseID)
);

INSERT INTO Inventory (ProductID, WarehouseID, QuantityOnHand, QuantityReserved) VALUES
(1, 1, 5, 1),(2, 1, 8, 2),(3, 1, 6, 0),(4, 1, 45, 5),(5, 1, 120, 10),
(6, 1, 60, 8),(7, 3, 250, 30),(8, 3, 180, 20),(9, 3, 90, 15),(10, 2, 300, 50),
(11, 2, 280, 40),(12, 2, 200, 25),(13, 2, 1500, 200),(14, 2, 100, 10),(15, 3, 150, 20),
(16, 3, 180, 15),(17, 4, 80, 5),(18, 4, 12, 2),(19, 4, 55, 8),(20, 4, 60, 10),
(21, 4, 55, 5),(22, 4, 70, 8),(23, 4, 90, 10),(24, 4, 85, 12),(25, 3, 400, 50),
(26, 3, 500, 60),(27, 1, 50, 5),(28, 1, 45, 5),(29, 1, 8, 1),(30, 5, 2, 0);
GO

-- ============================================================
-- TABLE 10: CUSTOMERS
-- ============================================================
CREATE TABLE Customers (
    CustomerID    INT PRIMARY KEY IDENTITY(1,1),
    CustomerName  VARCHAR(150) NOT NULL,
    ContactName   VARCHAR(100),
    Email         VARCHAR(100) UNIQUE,
    Phone         VARCHAR(20),
    Address       VARCHAR(255),
    CountryID     INT FOREIGN KEY REFERENCES Countries(CountryID),
    CustomerType  VARCHAR(20) DEFAULT 'Business' CHECK (CustomerType IN ('Business','Individual')),
    CreditLimit   DECIMAL(15,2) DEFAULT 50000,
    IsActive      BIT DEFAULT 1,
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO Customers (CustomerName, ContactName, Email, Phone, Address, CountryID, CustomerType, CreditLimit) VALUES
('Titan Manufacturing Co',       'Steve Rogers',  'steve@titanmfg.com',        '1-800-2001', '300 Factory Rd, Houston',       1, 'Business',  500000),
('Nordic Auto Parts',            'Erik Svensson', 'erik@nordicauto.se',         '46-8-2002',  '10 Auto Way, Gothenburg',       16, 'Business',  300000),
('Pacific Steel Works',          'Mei Lin',       'mei@pacificsteel.cn',        '86-10-2003', '50 Steel Ave, Beijing',          5, 'Business',  750000),
('BuildRight Constructions',     'Ahmed Al-Sayed','ahmed@buildright.ae',        '971-2-2004', '7 Construction Blvd, Abu Dhabi',19, 'Business',  400000),
('Omega Electronics',            'Tom Fischer',   'tom@omegaelec.de',           '49-89-2005', '30 Circuit St, Munich',          3, 'Business',  600000),
('Harrington Industrial',        'James Harrington','james@harrington.co.uk',   '44-161-2006','100 Mill St, Manchester',         2, 'Business',  450000),
('BrightPath Energy',            'Ayaan Khan',    'ayaan@brightpath.in',        '91-80-2007', '5 Energy Park, Bangalore',       4, 'Business',  350000),
('OceanPort Logistics',          'Maria Santos',  'maria@oceanport.br',         '55-11-2008', '200 Port Ave, Santos',            9, 'Business',  200000),
('SunTech Solutions',            'Hiro Nakamura', 'hiro@suntech.jp',            '81-6-2009',  '15 Sun Blvd, Osaka',             6, 'Business',  550000),
('Riverbend Machinery',          'Grace O''Connor','grace@riverbend.com',       '1-800-2010', '55 River Dr, Cleveland',          1, 'Business',  320000),
('Alpine Precision GmbH',        'Klaus Berger',  'klaus@alpine.at',            '43-1-2011',  '8 Precision Way, Vienna',         3, 'Business',  280000),
('CanTech Industries',           'Robert Bouchard','rob@cantech.ca',            '1-416-2012', '90 Tech Blvd, Toronto',           7, 'Business',  390000),
('SolarEdge Systems',            'Nadia Hassan',  'nadia@solaredge.za',         '27-11-2013', '20 Solar Rd, Johannesburg',      18, 'Business',  150000),
('GreenBuild Contractors',       'Laura Morin',   'laura@greenbuild.fr',        '33-1-2014',  '12 Green Ave, Lyon',             10, 'Business',  220000),
('TechAssemble Inc',             'Kevin Wu',      'kevin@techassemble.com',     '65-6-2015',  '77 Assembly St, Singapore',      15, 'Business',  480000),
('Metro Rail Authority',         'Danilo Cruz',   'danilo@metrorail.br',        '55-21-2016', '400 Rail Blvd, Rio',              9, 'Business',  900000),
('AeroParts Worldwide',          'Sandra Klein',  'sandra@aeroparts.de',        '49-40-2017', '5 Aero St, Hamburg',              3, 'Business',  700000),
('FastCargo Freight',            'Peter Mason',   'peter@fastcargo.com',        '1-800-2018', '500 Cargo Way, Los Angeles',      1, 'Business',  350000),
('CleanTech Enviro Solutions',   'Yuki Ito',      'yuki@cleantech.jp',          '81-3-2019',  '40 Clean St, Nagoya',             6, 'Business',  410000),
('Euro Precision Tools',         'Marco Ferrari', 'marco@europrecision.it',     '39-55-2020', '20 Precision Ave, Florence',     11, 'Business',  250000);
GO

-- ============================================================
-- TABLE 11: PURCHASE ORDERS (from Suppliers)
-- ============================================================
CREATE TABLE PurchaseOrders (
    POID            INT PRIMARY KEY IDENTITY(1,1),
    PONumber        VARCHAR(20) NOT NULL UNIQUE,
    SupplierID      INT NOT NULL FOREIGN KEY REFERENCES Suppliers(SupplierID),
    OrderedByID     INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    OrderDate       DATE NOT NULL,
    ExpectedDate    DATE,
    ReceivedDate    DATE,
    TotalAmount     DECIMAL(15,2),
    Status          VARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending','Approved','Shipped','Received','Cancelled')),
    Notes           VARCHAR(500),
    CreatedAt       DATETIME DEFAULT GETDATE()
);

INSERT INTO PurchaseOrders (PONumber, SupplierID, OrderedByID, OrderDate, ExpectedDate, ReceivedDate, TotalAmount, Status) VALUES
('PO-2024-001',  1, 13, '2024-01-10', '2024-01-25', '2024-01-24', 135000.00, 'Received'),
('PO-2024-002',  3, 13, '2024-01-15', '2024-02-01', '2024-02-01',  45000.00, 'Received'),
('PO-2024-003',  2, 29, '2024-01-22', '2024-02-10', '2024-02-09',  12500.00, 'Received'),
('PO-2024-004',  4, 13, '2024-02-05', '2024-02-20', '2024-02-20',   8500.00, 'Received'),
('PO-2024-005',  5, 49, '2024-02-12', '2024-02-28', '2024-03-01',   3200.00, 'Received'),
('PO-2024-006',  6, 13, '2024-03-01', '2024-03-20', '2024-03-19',  11000.00, 'Received'),
('PO-2024-007',  7, 29, '2024-03-10', '2024-03-28', '2024-03-30',  18700.00, 'Received'),
('PO-2024-008',  8, 13, '2024-03-18', '2024-04-05', '2024-04-04',   9200.00, 'Received'),
('PO-2024-009',  9, 49, '2024-04-02', '2024-04-20', '2024-04-20',   7800.00, 'Received'),
('PO-2024-010', 10, 13, '2024-04-15', '2024-05-05', '2024-05-06',  42000.00, 'Received'),
('PO-2024-011', 11, 13, '2024-05-01', '2024-06-01', NULL,          245000.00, 'Approved'),
('PO-2024-012',  3, 29, '2024-05-10', '2024-05-28', '2024-05-27',  27000.00, 'Received'),
('PO-2024-013',  1, 13, '2024-06-01', '2024-06-20', '2024-06-22',  90000.00, 'Received'),
('PO-2024-014',  2, 29, '2024-06-10', '2024-06-28', NULL,           16500.00, 'Shipped'),
('PO-2024-015', 12, 13, '2024-07-05', '2024-07-22', '2024-07-21',  14500.00, 'Received'),
('PO-2024-016', 13, 29, '2024-07-12', '2024-07-30', '2024-07-31',  22500.00, 'Received'),
('PO-2024-017',  4, 13, '2024-08-01', '2024-08-18', '2024-08-18',  10800.00, 'Received'),
('PO-2024-018',  5, 49, '2024-08-14', '2024-09-01', NULL,            4500.00, 'Pending'),
('PO-2024-019',  6, 13, '2024-09-03', '2024-09-22', '2024-09-22',  13200.00, 'Received'),
('PO-2024-020', 14, 29, '2024-09-15', '2024-10-05', NULL,           19000.00, 'Approved'),
('PO-2024-021',  1, 13, '2024-10-01', '2024-10-22', '2024-10-21',  78000.00, 'Received'),
('PO-2024-022',  3, 49, '2024-10-12', '2024-11-01', '2024-11-02',  38500.00, 'Received'),
('PO-2024-023',  7, 29, '2024-11-05', '2024-11-25', NULL,           21000.00, 'Shipped'),
('PO-2024-024',  9, 13, '2024-11-18', '2024-12-05', '2024-12-04',   8900.00, 'Received'),
('PO-2024-025', 15, 49, '2024-12-01', '2024-12-20', NULL,            6200.00, 'Pending');
GO

-- ============================================================
-- TABLE 12: PURCHASE ORDER ITEMS
-- ============================================================
CREATE TABLE PurchaseOrderItems (
    POItemID    INT PRIMARY KEY IDENTITY(1,1),
    POID        INT NOT NULL FOREIGN KEY REFERENCES PurchaseOrders(POID),
    ProductID   INT NOT NULL FOREIGN KEY REFERENCES Products(ProductID),
    Quantity    INT NOT NULL,
    UnitCost    DECIMAL(12,2) NOT NULL,
    TotalCost   AS (Quantity * UnitCost) PERSISTED,
    ReceivedQty INT DEFAULT 0
);

INSERT INTO PurchaseOrderItems (POID, ProductID, Quantity, UnitCost, ReceivedQty) VALUES
(1, 1, 3, 32000.00, 3),(1, 2, 1, 19000.00, 1),(1, 3, 2, 24000.00, 2),
(2, 7, 150, 110.00, 150),(2, 8, 100, 90.00, 100),
(3, 4, 10, 550.00, 10),(3, 5, 30, 75.00, 30),(3, 6, 20, 130.00, 20),
(4, 10, 200, 18.00, 200),(4, 11, 150, 12.00, 150),(4, 12, 100, 25.00, 100),
(5, 13, 1000, 1.20, 1000),(5, 14, 50, 15.00, 50),
(6, 15, 100, 10.00, 100),(6, 16, 150, 6.50, 150),
(7, 17, 50, 55.00, 50),(7, 18, 5, 1500.00, 5),(7, 19, 30, 140.00, 30),
(8, 25, 300, 9.00, 300),(8, 26, 400, 5.00, 400),
(9, 27, 40, 50.00, 40),(9, 28, 40, 58.00, 40),
(10, 29, 5, 1200.00, 5),(10, 13, 5000, 1.20, 5000),
(11, 30, 1, 85000.00, 0),
(12, 7, 200, 110.00, 200),(12, 9, 80, 60.00, 80),
(13, 1, 2, 32000.00, 2),(13, 3, 1, 24000.00, 1),
(14, 4, 20, 550.00, 0),(14, 5, 50, 75.00, 0),
(15, 23, 60, 28.00, 60),(15, 24, 55, 45.00, 55),
(16, 20, 80, 65.00, 80),(16, 21, 75, 55.00, 75),(16, 22, 60, 40.00, 60),
(17, 11, 200, 12.00, 200),(17, 12, 150, 25.00, 150),
(18, 13, 2000, 1.20, 0),(18, 14, 30, 15.00, 0),
(19, 15, 120, 10.00, 120),(19, 16, 180, 6.50, 180),
(20, 6, 60, 130.00, 0),(20, 4, 30, 550.00, 0);
GO

-- ============================================================
-- TABLE 13: SALES ORDERS (to Customers)
-- ============================================================
CREATE TABLE SalesOrders (
    OrderID       INT PRIMARY KEY IDENTITY(1,1),
    OrderNumber   VARCHAR(20) NOT NULL UNIQUE,
    CustomerID    INT NOT NULL FOREIGN KEY REFERENCES Customers(CustomerID),
    SalesRepID    INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    OrderDate     DATE NOT NULL,
    ShipDate      DATE,
    DeliveryDate  DATE,
    TotalAmount   DECIMAL(15,2),
    DiscountPct   DECIMAL(5,2) DEFAULT 0,
    TaxAmount     DECIMAL(12,2) DEFAULT 0,
    Status        VARCHAR(20) DEFAULT 'Processing' CHECK (Status IN ('Processing','Confirmed','Shipped','Delivered','Cancelled','Returned')),
    PaymentStatus VARCHAR(20) DEFAULT 'Pending' CHECK (PaymentStatus IN ('Pending','Paid','Partial','Overdue')),
    ShippingAddr  VARCHAR(300),
    Notes         VARCHAR(500),
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO SalesOrders (OrderNumber, CustomerID, SalesRepID, OrderDate, ShipDate, DeliveryDate, TotalAmount, DiscountPct, TaxAmount, Status, PaymentStatus, ShippingAddr) VALUES
('SO-2024-001',  1,  9, '2024-01-08', '2024-01-15', '2024-01-18', 135000.00, 5.0,  6750.00, 'Delivered',  'Paid',    '300 Factory Rd, Houston, USA'),
('SO-2024-002',  5,  9, '2024-01-20', '2024-01-28', '2024-02-02',  25500.00, 2.0,  1275.00, 'Delivered',  'Paid',    '30 Circuit St, Munich, Germany'),
('SO-2024-003',  3, 24, '2024-02-03', '2024-02-12', '2024-02-18', 270000.00, 8.0, 21600.00, 'Delivered',  'Paid',    '50 Steel Ave, Beijing, China'),
('SO-2024-004',  6,  9, '2024-02-14', '2024-02-22', '2024-02-28',  56250.00, 3.0,  1687.50, 'Delivered',  'Paid',    '100 Mill St, Manchester, UK'),
('SO-2024-005',  9, 24, '2024-03-01', '2024-03-10', '2024-03-16',  99000.00, 4.0,  3960.00, 'Delivered',  'Paid',    '15 Sun Blvd, Osaka, Japan'),
('SO-2024-006',  2,  9, '2024-03-12', '2024-03-20', '2024-03-27',  42000.00, 2.5,  1050.00, 'Delivered',  'Paid',    '10 Auto Way, Gothenburg, Sweden'),
('SO-2024-007', 16, 36, '2024-04-01', '2024-04-10', '2024-04-20', 180000.00, 6.0, 10800.00, 'Delivered',  'Partial', '400 Rail Blvd, Rio, Brazil'),
('SO-2024-008', 10,  9, '2024-04-15', '2024-04-24', '2024-04-30',  67500.00, 3.5,  2362.50, 'Delivered',  'Paid',    '55 River Dr, Cleveland, USA'),
('SO-2024-009',  7, 47, '2024-05-01', '2024-05-10', '2024-05-17',  35000.00, 0.0,  1750.00, 'Delivered',  'Paid',    '5 Energy Park, Bangalore, India'),
('SO-2024-010', 17, 24, '2024-05-18', '2024-05-28', '2024-06-05', 315000.00, 7.0, 22050.00, 'Delivered',  'Paid',    '5 Aero St, Hamburg, Germany'),
('SO-2024-011', 11, 36, '2024-06-02', '2024-06-12', '2024-06-18',  28000.00, 2.0,   560.00, 'Delivered',  'Paid',    '8 Precision Way, Vienna'),
('SO-2024-012',  1,  9, '2024-06-20', '2024-07-01', '2024-07-08',  90000.00, 5.0,  4500.00, 'Delivered',  'Paid',    '300 Factory Rd, Houston, USA'),
('SO-2024-013', 15, 47, '2024-07-05', '2024-07-14', '2024-07-22',  52800.00, 3.0,  1584.00, 'Delivered',  'Paid',    '77 Assembly St, Singapore'),
('SO-2024-014',  4, 36, '2024-07-18', '2024-07-27', '2024-08-03',  76500.00, 4.0,  3060.00, 'Delivered',  'Partial', '7 Construction Blvd, Abu Dhabi'),
('SO-2024-015', 12,  9, '2024-08-02', '2024-08-12', '2024-08-19',  39000.00, 1.5,   585.00, 'Delivered',  'Paid',    '90 Tech Blvd, Toronto, Canada'),
('SO-2024-016', 19, 47, '2024-08-14', '2024-08-24', '2024-09-01',  41000.00, 2.0,   820.00, 'Delivered',  'Paid',    '40 Clean St, Nagoya, Japan'),
('SO-2024-017',  8, 24, '2024-09-01', '2024-09-10', '2024-09-18',  18000.00, 0.0,   900.00, 'Delivered',  'Paid',    '200 Port Ave, Santos, Brazil'),
('SO-2024-018',  3, 36, '2024-09-15', '2024-09-26', '2024-10-05', 189000.00, 8.0, 15120.00, 'Delivered',  'Overdue', '50 Steel Ave, Beijing, China'),
('SO-2024-019', 20,  9, '2024-10-01', '2024-10-10', '2024-10-18',  22500.00, 0.0,  1125.00, 'Delivered',  'Paid',    '20 Precision Ave, Florence'),
('SO-2024-020', 13, 47, '2024-10-15', '2024-10-24', '2024-11-01',  15000.00, 0.0,   750.00, 'Delivered',  'Paid',    '20 Solar Rd, Johannesburg'),
('SO-2024-021',  1,  9, '2024-11-01', '2024-11-11', '2024-11-20', 120000.00, 5.0,  6000.00, 'Shipped',    'Partial', '300 Factory Rd, Houston, USA'),
('SO-2024-022',  5, 24, '2024-11-12', '2024-11-22', NULL,           48000.00, 3.0,  1440.00, 'Shipped',    'Pending', '30 Circuit St, Munich, Germany'),
('SO-2024-023', 14, 36, '2024-12-01', NULL,          NULL,           17500.00, 0.0,   875.00, 'Processing', 'Pending', '12 Green Ave, Lyon, France'),
('SO-2024-024', 18, 47, '2024-12-10', NULL,          NULL,           33000.00, 2.0,   660.00, 'Confirmed',  'Pending', '500 Cargo Way, Los Angeles, USA'),
('SO-2024-025',  6,  9, '2024-12-18', NULL,          NULL,           72000.00, 4.0,  2880.00, 'Processing', 'Pending', '100 Mill St, Manchester, UK');
GO

-- ============================================================
-- TABLE 14: SALES ORDER ITEMS
-- ============================================================
CREATE TABLE SalesOrderItems (
    SOItemID    INT PRIMARY KEY IDENTITY(1,1),
    OrderID     INT NOT NULL FOREIGN KEY REFERENCES SalesOrders(OrderID),
    ProductID   INT NOT NULL FOREIGN KEY REFERENCES Products(ProductID),
    Quantity    INT NOT NULL,
    UnitPrice   DECIMAL(12,2) NOT NULL,
    DiscountPct DECIMAL(5,2) DEFAULT 0,
    LineTotal   AS (Quantity * UnitPrice * (1 - DiscountPct/100)) PERSISTED
);

INSERT INTO SalesOrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPct) VALUES
(1, 1, 2, 45000.00, 5),(1, 2, 1, 28000.00, 5),(1, 3, 1, 35000.00, 5),
(2, 4, 10, 850.00, 2),(2, 17, 20, 95.00, 2),(2, 18, 5, 2200.00, 2),
(3, 3, 3, 35000.00, 8),(3, 1, 2, 45000.00, 8),(3, 29, 10, 1800.00, 8),
(4, 4, 20, 850.00, 3),(4, 5, 50, 120.00, 3),(4, 6, 30, 200.00, 3),
(5, 30, 1, 120000.00, 4),
(6, 7, 100, 180.00, 2),(6, 8, 80, 145.00, 2),(6, 9, 50, 95.00, 2),
(7, 29, 50, 1800.00, 6),(7, 13, 30000, 2.50, 6),
(8, 1, 1, 45000.00, 3),(8, 3, 1, 35000.00, 3),
(9, 10, 200, 35.00, 0),(9, 11, 200, 22.00, 0),(9, 12, 150, 45.00, 0),
(10, 1, 3, 45000.00, 7),(10, 30, 1, 120000.00, 7),
(11, 23, 80, 55.00, 2),(11, 24, 75, 80.00, 2),(11, 22, 60, 75.00, 2),
(12, 2, 2, 28000.00, 5),(12, 1, 1, 45000.00, 5),
(13, 18, 8, 2200.00, 3),(13, 17, 30, 95.00, 3),(13, 19, 40, 220.00, 3),
(14, 30, 1, 120000.00, 4),
(15, 4, 15, 850.00, 1),(15, 5, 80, 120.00, 1),(15, 6, 40, 200.00, 1),
(16, 10, 100, 35.00, 2),(16, 11, 150, 22.00, 2),(16, 27, 30, 85.00, 2),
(17, 13, 5000, 2.50, 0),(17, 14, 100, 28.00, 0),
(18, 3, 2, 35000.00, 8),(18, 2, 2, 28000.00, 8),(18, 1, 1, 45000.00, 8),
(19, 22, 50, 75.00, 0),(19, 20, 80, 110.00, 0),(19, 21, 70, 95.00, 0),
(20, 10, 150, 35.00, 0),(20, 11, 150, 22.00, 0),
(21, 30, 1, 120000.00, 5),
(22, 4, 20, 850.00, 3),(22, 5, 50, 120.00, 3),
(23, 13, 4000, 2.50, 0),(23, 14, 80, 28.00, 0),
(24, 7, 100, 180.00, 2),(24, 8, 80, 145.00, 2),
(25, 1, 1, 45000.00, 4),(25, 2, 1, 28000.00, 4);
GO

-- ============================================================
-- TABLE 15: INVOICES
-- ============================================================
CREATE TABLE Invoices (
    InvoiceID     INT PRIMARY KEY IDENTITY(1,1),
    InvoiceNumber VARCHAR(20) NOT NULL UNIQUE,
    OrderID       INT NOT NULL FOREIGN KEY REFERENCES SalesOrders(OrderID),
    CustomerID    INT NOT NULL FOREIGN KEY REFERENCES Customers(CustomerID),
    InvoiceDate   DATE NOT NULL,
    DueDate       DATE NOT NULL,
    SubTotal      DECIMAL(15,2),
    TaxAmount     DECIMAL(12,2),
    TotalAmount   DECIMAL(15,2),
    PaidAmount    DECIMAL(15,2) DEFAULT 0,
    Status        VARCHAR(20) DEFAULT 'Unpaid' CHECK (Status IN ('Unpaid','Paid','Partial','Overdue','Cancelled')),
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO Invoices (InvoiceNumber, OrderID, CustomerID, InvoiceDate, DueDate, SubTotal, TaxAmount, TotalAmount, PaidAmount, Status) VALUES
('INV-2024-001',  1,  1, '2024-01-18', '2024-02-17', 128250.00,  6412.50, 134662.50, 134662.50, 'Paid'),
('INV-2024-002',  2,  5, '2024-02-02', '2024-03-03',  24990.00,  1249.50,  26239.50,  26239.50, 'Paid'),
('INV-2024-003',  3,  3, '2024-02-18', '2024-03-19', 248400.00, 19872.00, 268272.00, 268272.00, 'Paid'),
('INV-2024-004',  4,  6, '2024-02-28', '2024-03-29',  54562.50,  1636.88,  56199.38,  56199.38, 'Paid'),
('INV-2024-005',  5,  9, '2024-03-16', '2024-04-15',  95040.00,  3801.60,  98841.60,  98841.60, 'Paid'),
('INV-2024-006',  6,  2, '2024-03-27', '2024-04-26',  40950.00,  1023.75,  41973.75,  41973.75, 'Paid'),
('INV-2024-007',  7, 16, '2024-04-20', '2024-05-20', 169200.00, 10152.00, 179352.00, 100000.00, 'Partial'),
('INV-2024-008',  8, 10, '2024-04-30', '2024-05-30',  65137.50,  2285.63,  67423.13,  67423.13, 'Paid'),
('INV-2024-009',  9,  7, '2024-05-17', '2024-06-16',  35000.00,  1750.00,  36750.00,  36750.00, 'Paid'),
('INV-2024-010', 10, 17, '2024-06-05', '2024-07-05', 292950.00, 20506.50, 313456.50, 313456.50, 'Paid'),
('INV-2024-011', 11, 11, '2024-06-18', '2024-07-18',  27440.00,   549.00,  27989.00,  27989.00, 'Paid'),
('INV-2024-012', 12,  1, '2024-07-08', '2024-08-07',  85500.00,  4275.00,  89775.00,  89775.00, 'Paid'),
('INV-2024-013', 13, 15, '2024-07-22', '2024-08-21',  51216.00,  1536.48,  52752.48,  52752.48, 'Paid'),
('INV-2024-014', 14,  4, '2024-08-03', '2024-09-02',  73440.00,  2933.00,  76373.00,  40000.00, 'Partial'),
('INV-2024-015', 15, 12, '2024-08-19', '2024-09-18',  38415.00,   576.23,  38991.23,  38991.23, 'Paid'),
('INV-2024-016', 16, 19, '2024-09-01', '2024-10-01',  40180.00,   803.60,  40983.60,  40983.60, 'Paid'),
('INV-2024-017', 17,  8, '2024-09-18', '2024-10-18',  18000.00,   900.00,  18900.00,  18900.00, 'Paid'),
('INV-2024-018', 18,  3, '2024-10-05', '2024-11-04', 173880.00, 13910.40, 187790.40,       0.00, 'Overdue'),
('INV-2024-019', 19, 20, '2024-10-18', '2024-11-17',  22500.00,  1125.00,  23625.00,  23625.00, 'Paid'),
('INV-2024-020', 20, 13, '2024-11-01', '2024-12-01',  15000.00,   750.00,  15750.00,  15750.00, 'Paid'),
('INV-2024-021', 21,  1, '2024-11-20', '2024-12-20', 114000.00,  5700.00, 119700.00,  60000.00, 'Partial'),
('INV-2024-022', 22,  5, '2024-11-22', '2024-12-22',  46560.00,  1396.80,  47956.80,       0.00, 'Unpaid'),
('INV-2024-023', 23, 14, '2024-12-01', '2024-12-31',  17500.00,   875.00,  18375.00,       0.00, 'Unpaid'),
('INV-2024-024', 24, 18, '2024-12-10', '2025-01-09',  32340.00,   646.80,  32986.80,       0.00, 'Unpaid'),
('INV-2024-025', 25,  6, '2024-12-18', '2025-01-17',  69120.00,  2764.80,  71884.80,       0.00, 'Unpaid');
GO

-- ============================================================
-- TABLE 16: PRODUCTION ORDERS
-- ============================================================
CREATE TABLE ProductionOrders (
    ProdOrderID   INT PRIMARY KEY IDENTITY(1,1),
    ProdOrderNo   VARCHAR(20) NOT NULL UNIQUE,
    ProductID     INT NOT NULL FOREIGN KEY REFERENCES Products(ProductID),
    PlannedQty    INT NOT NULL,
    ProducedQty   INT DEFAULT 0,
    StartDate     DATE,
    EndDate       DATE,
    Status        VARCHAR(20) DEFAULT 'Planned' CHECK (Status IN ('Planned','In Progress','Completed','On Hold','Cancelled')),
    AssignedToID  INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    Notes         VARCHAR(500),
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO ProductionOrders (ProdOrderNo, ProductID, PlannedQty, ProducedQty, StartDate, EndDate, Status, AssignedToID) VALUES
('PROD-2024-001', 1, 5,  5, '2024-01-15', '2024-02-05', 'Completed',  19),
('PROD-2024-002', 2, 8,  8, '2024-01-22', '2024-02-15', 'Completed',  23),
('PROD-2024-003', 3, 6,  6, '2024-02-01', '2024-02-25', 'Completed',  19),
('PROD-2024-004', 4, 50, 50,'2024-02-10', '2024-02-28', 'Completed',  41),
('PROD-2024-005', 7, 300,300,'2024-03-01','2024-03-20', 'Completed',  23),
('PROD-2024-006', 8, 200,200,'2024-03-05','2024-03-22', 'Completed',  41),
('PROD-2024-007', 18, 15, 15,'2024-03-10','2024-04-15', 'Completed',  19),
('PROD-2024-008', 29, 10, 8, '2024-04-01','2024-05-10', 'Completed',  41),
('PROD-2024-009', 30, 2,  1, '2024-05-01','2024-08-30', 'Completed',  19),
('PROD-2024-010', 1,  3,  3, '2024-05-15','2024-06-10', 'Completed',  23),
('PROD-2024-011', 2,  5,  5, '2024-06-01','2024-06-25', 'Completed',  41),
('PROD-2024-012', 17, 100, 100,'2024-06-10','2024-07-05','Completed', 19),
('PROD-2024-013', 19, 60, 60,'2024-07-01','2024-07-20', 'Completed',  23),
('PROD-2024-014', 4, 40, 40,'2024-07-10', '2024-07-25', 'Completed',  41),
('PROD-2024-015', 18, 10, 0,'2024-09-01',  NULL,        'In Progress',19),
('PROD-2024-016', 29, 8,  3,'2024-10-01',  NULL,        'In Progress',41),
('PROD-2024-017', 30, 1,  0,'2024-11-01',  NULL,        'Planned',    19),
('PROD-2024-018', 1,  4,  0,'2024-12-01',  NULL,        'Planned',    23),
('PROD-2024-019', 3,  5,  0,'2024-12-10',  NULL,        'Planned',    41),
('PROD-2024-020', 17, 80, 0,'2025-01-05',  NULL,        'Planned',    19);
GO

-- ============================================================
-- TABLE 17: QUALITY INSPECTIONS
-- ============================================================
CREATE TABLE QualityInspections (
    InspectionID     INT PRIMARY KEY IDENTITY(1,1),
    ProdOrderID      INT FOREIGN KEY REFERENCES ProductionOrders(ProdOrderID),
    POID             INT FOREIGN KEY REFERENCES PurchaseOrders(POID),
    InspectedByID    INT NOT NULL FOREIGN KEY REFERENCES Employees(EmployeeID),
    InspectionDate   DATE NOT NULL,
    InspectionType   VARCHAR(20) CHECK (InspectionType IN ('Incoming','In-Process','Final','Audit')),
    TotalInspected   INT,
    PassedQty        INT,
    FailedQty        INT,
    Result           VARCHAR(10) CHECK (Result IN ('Pass','Fail','Partial')),
    Remarks          VARCHAR(500)
);

INSERT INTO QualityInspections (ProdOrderID, POID, InspectedByID, InspectionDate, InspectionType, TotalInspected, PassedQty, FailedQty, Result, Remarks) VALUES
(1,  NULL, 12, '2024-02-06', 'Final',      5,   5,  0, 'Pass',    'All units pass dimensional and functional checks'),
(2,  NULL, 27, '2024-02-16', 'Final',      8,   7,  1, 'Partial', 'One unit has surface defect; repaired'),
(3,  NULL, 12, '2024-02-26', 'Final',      6,   6,  0, 'Pass',    'Full pass'),
(4,  NULL, 27, '2024-03-01', 'Final',     50,  48,  2, 'Partial', 'Minor insulation defect in 2 units'),
(5,  NULL, 12, '2024-03-21', 'Final',    300, 298,  2, 'Partial', '2 sheets had thickness variance'),
(NULL, 2,  27, '2024-02-02', 'Incoming', 150, 150,  0, 'Pass',    'Steel sheets meet spec'),
(NULL, 3,  12, '2024-02-10', 'Incoming',  60,  59,  1, 'Partial', '1 circuit breaker DOA'),
(6,  NULL, 27, '2024-03-23', 'Final',    200, 200,  0, 'Pass',    'All aluminium bars pass'),
(7,  NULL, 12, '2024-04-16', 'Final',     15,  14,  1, 'Partial', '1 PLC had firmware issue, reflashed'),
(NULL, 4,  27, '2024-02-21', 'Incoming', 500, 500,  0, 'Pass',    'PPE batch fully compliant'),
(8,  NULL, 12, '2024-05-12', 'Final',     10,  10,  0, 'Pass',    'Conveyor sections all pass load test'),
(9,  NULL, 27, '2024-09-01', 'Final',      2,   1,  1, 'Partial', 'Robotic arm 2 had calibration issue'),
(10, NULL, 12, '2024-06-11', 'Final',      3,   3,  0, 'Pass',    'Excellent build quality'),
(NULL, 8,  27, '2024-04-05', 'Incoming', 700, 700,  0, 'Pass',    'Fasteners OK'),
(11, NULL, 12, '2024-06-26', 'Final',      5,   5,  0, 'Pass',    'Pass'),
(NULL, 10, 27, '2024-05-07', 'Incoming',   5,   5,  0, 'Pass',    'Conveyors passed incoming check'),
(12, NULL, 12, '2024-07-06', 'Final',    100, 100,  0, 'Pass',    'All sensors calibrated and tested'),
(13, NULL, 27, '2024-07-21', 'Final',     60,  58,  2, 'Partial', '2 transducers returned for re-calibration'),
(14, NULL, 12, '2024-07-26', 'Final',     40,  40,  0, 'Pass',    'Pass'),
(NULL, 17, 27, '2024-08-19', 'Incoming', 350, 350,  0, 'Pass',    'PPE batch OK');
GO

-- ============================================================
-- TABLE 18: EMPLOYEE ATTENDANCE
-- ============================================================
CREATE TABLE Attendance (
    AttendanceID  INT PRIMARY KEY IDENTITY(1,1),
    EmployeeID    INT NOT NULL FOREIGN KEY REFERENCES Employees(EmployeeID),
    AttendanceDate DATE NOT NULL,
    CheckIn       TIME,
    CheckOut      TIME,
    Status        VARCHAR(20) DEFAULT 'Present' CHECK (Status IN ('Present','Absent','Late','Half-Day','On Leave')),
    UNIQUE (EmployeeID, AttendanceDate)
);

-- Insert attendance records for a sample month (December 2024) for first 25 employees
DECLARE @EmpID INT = 1;
DECLARE @Day INT;
WHILE @EmpID <= 25
BEGIN
    SET @Day = 2;
    WHILE @Day <= 31
    BEGIN
        DECLARE @Date DATE = DATEFROMPARTS(2024, 12, @Day);
        IF DATEPART(WEEKDAY, @Date) NOT IN (1, 7) -- Skip weekends
        BEGIN
            DECLARE @Status VARCHAR(20) = 'Present';
            DECLARE @CheckIn TIME = '09:00';
            DECLARE @CheckOut TIME = '18:00';

            IF (@EmpID + @Day) % 17 = 0 SET @Status = 'Absent';
            ELSE IF (@EmpID + @Day) % 11 = 0 BEGIN SET @Status = 'Late'; SET @CheckIn = '10:15'; END
            ELSE IF (@EmpID + @Day) % 13 = 0 SET @Status = 'On Leave';

            IF @Status NOT IN ('Absent', 'On Leave')
                INSERT INTO Attendance (EmployeeID, AttendanceDate, CheckIn, CheckOut, Status)
                VALUES (@EmpID, @Date, @CheckIn, @CheckOut, @Status);
            ELSE
                INSERT INTO Attendance (EmployeeID, AttendanceDate, CheckIn, CheckOut, Status)
                VALUES (@EmpID, @Date, NULL, NULL, @Status);
        END
        SET @Day = @Day + 1;
    END
    SET @EmpID = @EmpID + 1;
END
GO

-- ============================================================
-- TABLE 19: LEAVE REQUESTS
-- ============================================================
CREATE TABLE LeaveRequests (
    LeaveID       INT PRIMARY KEY IDENTITY(1,1),
    EmployeeID    INT NOT NULL FOREIGN KEY REFERENCES Employees(EmployeeID),
    LeaveType     VARCHAR(30) CHECK (LeaveType IN ('Annual','Sick','Maternity','Paternity','Unpaid','Compassionate')),
    StartDate     DATE NOT NULL,
    EndDate       DATE NOT NULL,
    DaysCount     INT,
    Reason        VARCHAR(300),
    Status        VARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending','Approved','Rejected','Cancelled')),
    ApprovedByID  INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    CreatedAt     DATETIME DEFAULT GETDATE()
);

INSERT INTO LeaveRequests (EmployeeID, LeaveType, StartDate, EndDate, DaysCount, Reason, Status, ApprovedByID) VALUES
(5,  'Annual',        '2024-01-15', '2024-01-19', 5,  'Family vacation',             'Approved', 3),
(9,  'Sick',          '2024-02-05', '2024-02-07', 3,  'Flu',                         'Approved', 8),
(12, 'Annual',        '2024-02-20', '2024-02-23', 4,  'Personal travel',             'Approved', 11),
(16, 'Sick',          '2024-03-01', '2024-03-02', 2,  'Medical appointment',         'Approved', 1),
(22, 'Maternity',     '2024-03-15', '2024-06-14',65,  'Maternity leave',             'Approved', 4),
(7,  'Annual',        '2024-04-10', '2024-04-17', 6,  'Holiday trip',                'Approved', 2),
(18, 'Sick',          '2024-04-22', '2024-04-24', 3,  'Back pain',                   'Approved', 3),
(24, 'Annual',        '2024-05-01', '2024-05-05', 3,  'Short break',                 'Approved', 8),
(30, 'Sick',          '2024-05-14', '2024-05-15', 2,  'Fever',                       'Approved', 14),
(6,  'Annual',        '2024-06-03', '2024-06-07', 5,  'Vacation',                    'Approved', 2),
(15, 'Annual',        '2024-07-01', '2024-07-12',10,  'Long holiday',                'Approved', 2),
(21, 'Unpaid',        '2024-07-15', '2024-07-19', 5,  'Personal reason',             'Approved', 2),
(3,  'Annual',        '2024-08-05', '2024-08-16',10,  'Summer vacation',             'Approved', 1),
(10, 'Sick',          '2024-08-20', '2024-08-21', 2,  'Cold',                        'Approved', 1),
(38, 'Annual',        '2024-09-02', '2024-09-06', 5,  'Personal travel',             'Approved', 4),
(19, 'Paternity',     '2024-09-10', '2024-09-24',10,  'Paternity leave',             'Approved', 11),
(45, 'Annual',        '2024-10-07', '2024-10-11', 5,  'Holiday',                     'Approved', 12),
(8,  'Sick',          '2024-10-15', '2024-10-17', 3,  'Stomach issue',               'Approved', 1),
(33, 'Annual',        '2024-11-04', '2024-11-08', 5,  'Year-end travel',             'Approved', 11),
(2,  'Annual',        '2024-12-23', '2024-12-31', 7,  'Christmas and New Year',      'Approved', 1),
(14, 'Annual',        '2024-12-23', '2024-12-31', 7,  'Christmas break',             'Approved', 1),
(48, 'Sick',          '2024-11-20', '2024-11-21', 2,  'Migraine',                    'Approved', 10),
(25, 'Annual',        '2024-12-02', '2024-12-06', 5,  'Family trip',                 'Approved', 1),
(50, 'Annual',        '2025-01-06', '2025-01-10', 5,  'New Year break',              'Pending',  NULL),
(42, 'Sick',          '2024-12-10', '2024-12-12', 3,  'Viral fever',                 'Approved', 2);
GO

-- ============================================================
-- TABLE 20: EXPENSE CLAIMS
-- ============================================================
CREATE TABLE ExpenseClaims (
    ClaimID       INT PRIMARY KEY IDENTITY(1,1),
    EmployeeID    INT NOT NULL FOREIGN KEY REFERENCES Employees(EmployeeID),
    ClaimDate     DATE NOT NULL,
    Category      VARCHAR(50) CHECK (Category IN ('Travel','Accommodation','Meals','Training','Equipment','Client Entertainment','Medical','Other')),
    Description   VARCHAR(300),
    Amount        DECIMAL(10,2) NOT NULL,
    Currency      CHAR(3) DEFAULT 'USD',
    Status        VARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending','Approved','Rejected','Paid')),
    ApprovedByID  INT FOREIGN KEY REFERENCES Employees(EmployeeID),
    SubmittedDate DATE DEFAULT CAST(GETDATE() AS DATE),
    PaidDate      DATE
);

INSERT INTO ExpenseClaims (EmployeeID, ClaimDate, Category, Description, Amount, Currency, Status, ApprovedByID, SubmittedDate, PaidDate) VALUES
(9,  '2024-01-10', 'Travel',              'Flight to Chicago client visit',         450.00,  'USD', 'Paid',     8,  '2024-01-12', '2024-01-31'),
(24, '2024-01-15', 'Accommodation',       'Hotel stay for trade fair',              320.00,  'USD', 'Paid',     8,  '2024-01-16', '2024-01-31'),
(5,  '2024-01-20', 'Training',            'Financial modeling course',              750.00,  'USD', 'Paid',     3,  '2024-01-22', '2024-01-31'),
(7,  '2024-02-05', 'Travel',              'Train to London for IT conference',      180.00,  'GBP', 'Paid',     2,  '2024-02-07', '2024-02-28'),
(13, '2024-02-12', 'Meals',               'Team lunch with supplier reps',          210.00,  'USD', 'Paid',     1,  '2024-02-13', '2024-02-28'),
(10, '2024-02-18', 'Client Entertainment','Client dinner – Tokyo visit',            580.00,  'JPY', 'Paid',     8,  '2024-02-20', '2024-02-28'),
(15, '2024-03-01', 'Travel',              'Flight to Berlin plant tour',            620.00,  'EUR', 'Paid',     1,  '2024-03-03', '2024-03-31'),
(21, '2024-03-08', 'Equipment',           'Laptop peripherals for remote work',     340.00,  'USD', 'Paid',     2,  '2024-03-10', '2024-03-31'),
(36, '2024-03-15', 'Travel',              'Car hire for regional sales visits',     280.00,  'USD', 'Paid',     8,  '2024-03-17', '2024-03-31'),
(18, '2024-04-02', 'Medical',             'Company-required health screening',      120.00,  'USD', 'Paid',     4,  '2024-04-03', '2024-04-30'),
(9,  '2024-04-10', 'Client Entertainment','Client lunch – Houston visit',           190.00,  'USD', 'Paid',     8,  '2024-04-12', '2024-04-30'),
(31, '2024-04-20', 'Training',            'R&D symposium registration fee',         900.00,  'USD', 'Paid',     2,  '2024-04-21', '2024-04-30'),
(14, '2024-05-05', 'Travel',              'Flight Singapore sales trip',            850.00,  'USD', 'Paid',     8,  '2024-05-06', '2024-05-31'),
(29, '2024-05-14', 'Accommodation',       'Hotel 2 nights – Singapore',             440.00,  'SGD', 'Paid',     8,  '2024-05-15', '2024-05-31'),
(25, '2024-06-01', 'Travel',              'Flight to Osaka operations review',      710.00,  'USD', 'Paid',     1,  '2024-06-03', '2024-06-30'),
(6,  '2024-06-12', 'Equipment',           'Ergonomic keyboard and mouse',           180.00,  'USD', 'Paid',     2,  '2024-06-14', '2024-06-30'),
(47, '2024-07-03', 'Travel',              'Flight to UAE client site',              950.00,  'USD', 'Paid',     8,  '2024-07-05', '2024-07-31'),
(44, '2024-07-15', 'Training',            'Accounting software certification',      500.00,  'USD', 'Paid',     3,  '2024-07-17', '2024-07-31'),
(19, '2024-08-08', 'Travel',              'Drive to plant B – mileage claim',        95.00,  'USD', 'Paid',    11,  '2024-08-09', '2024-08-31'),
(22, '2024-08-20', 'Meals',               'HR candidate interview team lunch',      165.00,  'USD', 'Paid',     4,  '2024-08-21', '2024-08-31'),
(9,  '2024-09-05', 'Travel',              'Flight to Brazil follow-up visit',       980.00,  'USD', 'Paid',     8,  '2024-09-07', '2024-09-30'),
(36, '2024-09-18', 'Client Entertainment','Customer dinner – Manchester visit',     310.00,  'GBP', 'Paid',     8,  '2024-09-20', '2024-09-30'),
(7,  '2024-10-02', 'Training',            'Cloud computing advanced course',        650.00,  'USD', 'Paid',     2,  '2024-10-04', '2024-10-31'),
(35, '2024-10-14', 'Equipment',           'Additional monitors for dev team',       480.00,  'USD', 'Approved', 2,  '2024-10-15', NULL),
(13, '2024-11-01', 'Travel',              'Trip to Netherlands supplier audit',     820.00,  'EUR', 'Approved', 1,  '2024-11-03', NULL),
(46, '2024-11-10', 'Training',            'Data science workshop',                  400.00,  'USD', 'Approved', 2,  '2024-11-12', NULL),
(24, '2024-11-20', 'Travel',              'Flight to South Africa client',          1100.00, 'USD', 'Approved', 8,  '2024-11-22', NULL),
(39, '2024-12-01', 'Accommodation',       'Hotel for year-end summit',              380.00,  'USD', 'Pending',  NULL,'2024-12-02', NULL),
(50, '2024-12-05', 'Meals',               'Year-end team dinner',                   520.00,  'USD', 'Pending',  NULL,'2024-12-06', NULL),
(16, '2024-12-10', 'Travel',              'Conference travel reimbursement',        330.00,  'USD', 'Pending',  NULL,'2024-12-11', NULL);
GO

-- ============================================================
-- VERIFICATION QUERIES
-- ============================================================
SELECT 'Countries'          AS TableName, COUNT(*) AS TotalRows FROM Countries         UNION ALL
SELECT 'Departments',                      COUNT(*)            FROM Departments        UNION ALL
SELECT 'JobRoles',                         COUNT(*)            FROM JobRoles           UNION ALL
SELECT 'Employees',                        COUNT(*)            FROM Employees          UNION ALL
SELECT 'ProductCategories',                COUNT(*)            FROM ProductCategories  UNION ALL
SELECT 'Products',                         COUNT(*)            FROM Products           UNION ALL
SELECT 'Suppliers',                        COUNT(*)            FROM Suppliers          UNION ALL
SELECT 'Warehouses',                       COUNT(*)            FROM Warehouses         UNION ALL
SELECT 'Inventory',                        COUNT(*)            FROM Inventory          UNION ALL
SELECT 'Customers',                        COUNT(*)            FROM Customers          UNION ALL
SELECT 'PurchaseOrders',                   COUNT(*)            FROM PurchaseOrders     UNION ALL
SELECT 'PurchaseOrderItems',               COUNT(*)            FROM PurchaseOrderItems UNION ALL
SELECT 'SalesOrders',                      COUNT(*)            FROM SalesOrders        UNION ALL
SELECT 'SalesOrderItems',                  COUNT(*)            FROM SalesOrderItems    UNION ALL
SELECT 'Invoices',                         COUNT(*)            FROM Invoices           UNION ALL
SELECT 'ProductionOrders',                 COUNT(*)            FROM ProductionOrders   UNION ALL
SELECT 'QualityInspections',               COUNT(*)            FROM QualityInspections UNION ALL
SELECT 'Attendance',                       COUNT(*)            FROM Attendance         UNION ALL
SELECT 'LeaveRequests',                    COUNT(*)            FROM LeaveRequests      UNION ALL
SELECT 'ExpenseClaims',                    COUNT(*)            FROM ExpenseClaims;
GO

PRINT '✅ CompanyIndustryDB created successfully with 20 tables and sample data!';
GO
