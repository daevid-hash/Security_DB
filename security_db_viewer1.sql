SELECT * FROM Incident;
UPDATE Incident SET status = 'Resolved' WHERE incident_id = 1;
SELECT * FROM VisitorLog;