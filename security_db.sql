SELECT version();
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. USERS (no dependencies — needed first for Personnel FK)
CREATE TABLE Users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('admin', 'guard', 'viewer'))
);

-- 2. LOCATION (no dependencies)
CREATE TABLE Location (
    location_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    zone VARCHAR(50),
    risk_level VARCHAR(20) CHECK (risk_level IN ('Low', 'Medium', 'High'))
);

-- 3. PERSONNEL (depends on Users)
CREATE TABLE Personnel (
    staff_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role_title VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    hire_date DATE,
    user_id INT UNIQUE REFERENCES Users(user_id)
);

-- 4. INCIDENT (depends on Location, Personnel)
CREATE TABLE Incident (
    incident_id SERIAL PRIMARY KEY,
    location_id INT NOT NULL REFERENCES Location(location_id),
    reported_by INT REFERENCES Personnel(staff_id),
    incident_type VARCHAR(50) NOT NULL,
    description TEXT,
    severity VARCHAR(20) CHECK (severity IN ('Low', 'Medium', 'High', 'Critical')),
    date_reported TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'Open' CHECK (status IN ('Open', 'Under Investigation', 'Resolved'))
);

-- 5. VISITOR (depends on Personnel)
CREATE TABLE Visitor (
    visitor_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    id_number VARCHAR(50),
    host_staff_id INT REFERENCES Personnel(staff_id),
    purpose VARCHAR(100)
);

-- 6. VISITORLOG (depends on Visitor, Location)
CREATE TABLE VisitorLog (
    log_id SERIAL PRIMARY KEY,
    visitor_id INT NOT NULL REFERENCES Visitor(visitor_id),
    location_id INT NOT NULL REFERENCES Location(location_id),
    check_in TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    check_out TIMESTAMP
);

-- 7. SHIFT (depends on Personnel, Location)
CREATE TABLE Shift (
    shift_id SERIAL PRIMARY KEY,
    staff_id INT NOT NULL REFERENCES Personnel(staff_id),
    location_id INT NOT NULL REFERENCES Location(location_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    CHECK (end_time IS NULL OR end_time > start_time)
);

-- 8. EQUIPMENT (depends on Location)
CREATE TABLE Equipment (
    equipment_id SERIAL PRIMARY KEY,
    location_id INT NOT NULL REFERENCES Location(location_id),
    equipment_type VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'Active' CHECK (status IN ('Active', 'Faulty', 'Under Maintenance')),
    last_maintained DATE
);

-- 9. AUDITLOG (depends on Users)
CREATE TABLE AuditLog (
    audit_id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation VARCHAR(10) NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    performed_by INT REFERENCES Users(user_id),
    record_id INT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 1. USERS (passwords hashed with pgcrypto)
INSERT INTO Users (username, password_hash, role) VALUES
('admin1', crypt('AdminPass123', gen_salt('bf')), 'admin'),
('jdoe', crypt('GuardPass123', gen_salt('bf')), 'guard'),
('msmith', crypt('GuardPass456', gen_salt('bf')), 'guard'),
('tola', crypt('GuardPass789', gen_salt('bf')), 'guard'),
('rwilliams', crypt('SuperPass123', gen_salt('bf')), 'admin'),
('viewer1', crypt('ViewPass123', gen_salt('bf')), 'viewer');

-- 2. LOCATION
INSERT INTO Location (name, zone, risk_level) VALUES
('Main Gate', 'Building A', 'High'),
('Server Room', 'Building A', 'High'),
('Reception', 'Building A', 'Low'),
('Parking Lot', 'Outdoor', 'Medium'),
('Warehouse', 'Building B', 'Medium'),
('Executive Offices', 'Building A', 'High'),
('Loading Dock', 'Building B', 'Medium');

-- 3. PERSONNEL
INSERT INTO Personnel (full_name, role_title, phone_number, email, hire_date, user_id) VALUES
('Ronke Williams', 'Supervisor', '08011112222', 'rwilliams@securityco.com', '2019-03-15', 5),
('John Chuks', 'Guard', '08022223333', 'jdoe@securityco.com', '2021-06-01', 2),
('Mary Smith', 'Guard', '08033334444', 'msmith@securityco.com', '2020-09-10', 3),
('Tola Adeyemi', 'Guard', '08044445555', 'tola@securityco.com', '2022-01-20', 4),
('Admin User', 'System Administrator', '08055556666', 'admin1@securityco.com', '2018-01-01', 1),
('Chidi Okafor', 'Guard', '08066667777', 'chidi@securityco.com', '2023-04-12', NULL),
('Grace Bello', 'Supervisor', '08077778888', 'grace@securityco.com', '2020-02-28', NULL);

UPDATE Personnel SET full_name = 'John Doe' WHERE phone_number = '08022223333'

-- 4. INCIDENT
INSERT INTO Incident (location_id, reported_by, incident_type, description, severity, date_reported, status) VALUES
(1, 2, 'Unauthorized Access', 'Individual attempted to enter without valid ID badge.', 'High', '2026-06-01 08:15:00', 'Resolved'),
(2, 3, 'Theft', 'Missing hard drive from server rack 3.', 'Critical', '2026-06-05 14:30:00', 'Under Investigation'),
(4, 4, 'Suspicious Activity', 'Unmarked vehicle parked for over 3 hours near exit.', 'Medium', '2026-06-10 22:00:00', 'Resolved'),
(3, 2, 'Fire', 'Small electrical fire in reception, extinguished quickly.', 'Critical', '2026-06-15 11:45:00', 'Resolved'),
(5, 3, 'Unauthorized Access', 'Warehouse side door found propped open overnight.', 'Medium', '2026-06-20 06:00:00', 'Open'),
(6, 6, 'Theft', 'Laptop reported missing from executive office.', 'High', '2026-07-01 09:00:00', 'Open'),
(7, 4, 'Suspicious Activity', 'Unidentified individual photographing loading dock.', 'Medium', '2026-07-05 16:20:00', 'Under Investigation'),
(1, 7, 'Unauthorized Access', 'Tailgating incident at main gate turnstile.', 'Low', '2026-07-10 07:50:00', 'Resolved');

-- 5. VISITOR
INSERT INTO Visitor (full_name, id_number, host_staff_id, purpose) VALUES
('Jane Bassey', 'ID-90211', 5, 'Vendor Delivery'),
('Mike Lee', 'ID-90212', 7, 'Client Meeting'),
('Sarah Johnson', 'ID-90213', 1, 'Equipment Installation'),
('Peter Obi', 'ID-90214', 7, 'Interview'),
('Amaka Nwosu', 'ID-90215', 5, 'Audit Visit'),
('David Chen', 'ID-90216', 1, 'IT Support Contractor');

-- 6. VISITORLOG (note: some NULL check_out — flags for your "still on site" query)
INSERT INTO VisitorLog (visitor_id, location_id, check_in, check_out) VALUES
(1, 5, '2026-07-01 09:00:00', '2026-07-01 10:30:00'),
(2, 6, '2026-07-02 13:00:00', '2026-07-02 14:15:00'),
(3, 2, '2026-07-03 08:30:00', NULL),
(4, 6, '2026-07-05 10:00:00', '2026-07-05 11:00:00'),
(5, 3, '2026-07-08 09:15:00', '2026-07-08 12:00:00'),
(6, 2, '2026-07-12 14:00:00', NULL);

-- 7. SHIFT
INSERT INTO Shift (staff_id, location_id, start_time, end_time) VALUES
(2, 1, '2026-06-01 06:00:00', '2026-06-01 14:00:00'),
(3, 2, '2026-06-05 06:00:00', '2026-06-05 14:00:00'),
(4, 4, '2026-06-10 14:00:00', '2026-06-10 22:00:00'),
(2, 3, '2026-06-15 06:00:00', '2026-06-15 14:00:00'),
(3, 5, '2026-06-19 22:00:00', '2026-06-20 06:00:00'),
(6, 6, '2026-07-01 06:00:00', '2026-07-01 14:00:00'),
(4, 7, '2026-07-05 14:00:00', '2026-07-05 22:00:00'),
(7, 1, '2026-07-10 06:00:00', '2026-07-10 14:00:00'),
(2, 1, '2026-07-15 06:00:00', NULL);

-- 8. EQUIPMENT
INSERT INTO Equipment (location_id, equipment_type, status, last_maintained) VALUES
(1, 'CCTV', 'Active', '2026-05-01'),
(2, 'CCTV', 'Active', '2026-05-01'),
(2, 'Alarm', 'Active', '2026-04-15'),
(3, 'CCTV', 'Faulty', '2026-03-20'),
(4, 'CCTV', 'Active', '2026-05-10'),
(5, 'Alarm', 'Under Maintenance', '2026-06-01'),
(6, 'CCTV', 'Active', '2026-05-01'),
(1, 'Radio', 'Active', '2026-06-10'),
(7, 'CCTV', 'Faulty', '2026-02-15');

-- 9. AUDITLOG (a few illustrative entries)
INSERT INTO AuditLog (table_name, operation, performed_by, record_id) VALUES
('Incident', 'INSERT', 2, 1),
('Incident', 'UPDATE', 3, 2),
('Equipment', 'UPDATE', 1, 4),
('Personnel', 'INSERT', 5, 6);



CREATE ROLE db_admin NOLOGIN;
CREATE ROLE db_guard NOLOGIN;
CREATE ROLE db_viewer NOLOGIN;

CREATE ROLE admin1 LOGIN PASSWORD 'AdminPass123' IN ROLE db_admin;
CREATE ROLE rwilliams LOGIN PASSWORD 'SuperPass123' IN ROLE db_admin;
CREATE ROLE jdoe LOGIN PASSWORD 'GuardPass123' IN ROLE db_guard;
CREATE ROLE msmith LOGIN PASSWORD 'GuardPass456' IN ROLE db_guard;
CREATE ROLE tola LOGIN PASSWORD 'GuardPass789' IN ROLE db_guard;
CREATE ROLE viewer1 LOGIN PASSWORD 'ViewPass123' IN ROLE db_viewer;

GRANT CONNECT ON DATABASE security_db TO db_admin, db_guard, db_viewer;
GRANT USAGE ON SCHEMA public TO db_admin, db_guard, db_viewer;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO db_admin, db_guard;

-- Admin: full access to everything
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO db_admin;

-- Guard: operational tables only — no Users, no AuditLog
GRANT SELECT, INSERT, UPDATE ON Incident, Visitor, VisitorLog, Shift, Equipment, Location, Personnel TO db_guard;

-- Viewer: read-only, and only on non-sensitive tables
GRANT SELECT ON Incident, Location, Equipment TO db_viewer;

CREATE OR REPLACE FUNCTION current_staff_id() RETURNS INT AS $$
    SELECT staff_id FROM Personnel
    WHERE user_id = (SELECT user_id FROM Users WHERE username = current_user);
$$ LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public;



ALTER TABLE Incident ENABLE ROW LEVEL SECURITY;

-- Admins see and manage everything
CREATE POLICY admin_full_access ON Incident
    FOR ALL
    TO db_admin
    USING (true)
    WITH CHECK (true);

-- Guards can only see/manage incidents THEY reported
CREATE POLICY guard_own_incidents ON Incident
    FOR SELECT, UPDATE
    TO db_guard
    USING (reported_by = current_staff_id());

-- Guards can insert new incidents, but only under their own name
CREATE POLICY guard_insert_incidents ON Incident
    FOR INSERT
    TO db_guard
    WITH CHECK (reported_by = current_staff_id());

-- Viewers can see all incidents, but cannot modify any
CREATE POLICY viewer_read_incidents ON Incident
    FOR SELECT
    TO db_viewer
    USING (true);





