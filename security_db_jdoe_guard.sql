SELECT incident_id, incident_type, reported_by, status FROM Incident;
SELECT * FROM Users;
INSERT INTO Incident (location_id, reported_by, incident_type, description, severity)
VALUES (3, 3, 'Theft', 'Test insert under wrong staff_id', 'Low');

INSERT INTO Incident (location_id, reported_by, incident_type, description, severity)
VALUES (3, 2, 'Suspicious Activity', 'Test insert under correct staff_id', 'Low');

UPDATE Incident SET status = 'Resolved' WHERE incident_id = 2;
UPDATE Incident SET status = 'Resolved' WHERE incident_id = 1;