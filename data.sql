BEGIN;
SET LOCAL app.operator_id = '1';

INSERT INTO legal_entities (id, name, code, contact_person, phone) VALUES
(1, 'ФСБ России', 'FSB-001', 'Иванов Иван Иванович', '+7 (000) 000-00-01'),
(2, 'МВД России', 'MVD-042', 'Петрова Анна Викторовна', '+7 (000) 000-00-02'),
(3, 'ФТС России', 'FTS-003', 'Сидоров Алексей Павлович', '+7 (000) 000-00-03'),
(4, 'Росгвардия', 'RG-004', 'Кузнецова Мария Сергеевна', '+7 (000) 000-00-04'),
(5, 'ФСО России', 'FSO-005', 'Смирнов Дмитрий Андреевич', '+7 (000) 000-00-05');

INSERT INTO operators (id, full_name, role, login, department, cert_level) VALUES
(1, 'Сидоров Сергей Павлович', 'OPERATOR', 'fsb_operator_01', 'Отдел эксплуатации', 2),
(2, 'Кузнецова Анна Викторовна', 'AUDITOR', 'fsb_auditor_01', 'Служба внутреннего контроля', 3),
(3, 'Петров Алексей Николаевич', 'OPERATOR', 'fsb_operator_02', 'Отдел эксплуатации', 1),
(4, 'Смирнова Елена Андреевна', 'ADMIN', 'fsb_admin_01', 'Административный отдел', 3);

INSERT INTO interception_orders
(id, entity_id, order_number, issue_date, expiry_date, target_type, status, reason_code) VALUES
(101, 1, 'П-2025/001', '2025-11-01 10:00:00+00', '2027-02-01 10:00:00+00', 'PHONE', 'ACTIVE', 'EDU-01'),
(102, 1, 'П-2025/002', '2025-11-05 09:00:00+00', '2025-12-05 09:00:00+00', 'IP', 'EXPIRED', 'EDU-02'),
(103, 2, 'П-2025/003', '2025-11-10 13:30:00+00', '2027-03-10 13:30:00+00', 'EMAIL', 'ACTIVE', 'EDU-03'),
(104, 2, 'П-2025/004', '2025-12-01 08:00:00+00', '2026-01-01 08:00:00+00', 'IP', 'CANCELLED', 'EDU-01'),
(105, 3, 'П-2025/005', '2025-12-12 11:15:00+00', '2027-04-12 11:15:00+00', 'PHONE', 'ACTIVE', 'EDU-04'),
(106, 4, 'П-2026/006', '2026-01-15 12:00:00+00', '2027-05-15 12:00:00+00', 'EMAIL', 'ACTIVE', 'EDU-02'),
(107, 5, 'П-2026/007', '2026-02-20 14:00:00+00', '2026-03-20 14:00:00+00', 'IP', 'EXPIRED', 'EDU-03');

INSERT INTO targets (id, order_id, identifier, start_time, end_time, is_active, notes) VALUES
(1001, 101, '+7 (000) 000-00-11', '2025-11-01 12:00:00+00', NULL, TRUE, NULL),
(1002, 101, '+7 (000) 000-00-12', '2025-11-02 12:00:00+00', '2025-12-01 12:00:00+00', FALSE, NULL),
(1003, 102, '192.0.2.50', '2025-11-05 10:00:00+00', '2025-12-01 10:00:00+00', FALSE, NULL),
(1004, 103, 'v.pavlova@gmai.com', '2025-11-10 14:00:00+00', NULL, TRUE, NULL),
(1005, 104, '198.51.100.23', '2025-12-01 09:00:00+00', '2025-12-15 09:00:00+00', FALSE, NULL),
(1006, 105, '+7 (000) 000-00-13', '2025-12-12 12:00:00+00', NULL, TRUE, NULL),
(1007, 106, 'a.smirnov@gmai.com', '2026-01-15 13:00:00+00', NULL, TRUE, NULL),
(1008, 107, '203.0.113.8', '2026-02-20 15:00:00+00', '2026-03-10 15:00:00+00', FALSE, NULL);

INSERT INTO execution_logs
(id, target_id, operator_id, action, "timestamp", session_id, duration_sec) VALUES
(5001, 1001, 1, 'START', '2025-11-01 12:00:00+00', 'edu_sess_001', NULL),
(5002, 1001, 1, 'VIEW', '2025-11-01 12:20:00+00', 'edu_sess_001', NULL),
(5003, 1002, 2, 'STOP', '2025-12-01 12:00:00+00', 'edu_sess_002', 3600),
(5004, 1003, 3, 'STOP', '2025-12-01 10:00:00+00', 'edu_sess_003', 1800),
(5005, 1004, 1, 'START', '2025-11-10 14:00:00+00', 'edu_sess_004', NULL),
(5006, 1005, 2, 'STOP', '2025-12-15 09:00:00+00', 'edu_sess_005', 7200),
(5007, 1006, 3, 'START', '2025-12-12 12:00:00+00', 'edu_sess_006', NULL),
(5008, 1007, 4, 'EXPORT', '2026-01-15 13:10:00+00', 'edu_sess_007', NULL),
(5009, 1008, 2, 'STOP', '2026-03-10 15:00:00+00', 'edu_sess_008', 900);

INSERT INTO sla_metrics
(id, order_id, required_response_min, actual_response_min, is_breached, measured_at) VALUES
(1, 101, 30, 25, FALSE, '2025-11-01 12:25:00+00'),
(2, 102, 30, 35, TRUE, '2025-11-05 10:35:00+00'),
(3, 103, 45, 40, FALSE, '2025-11-10 14:10:00+00'),
(4, 103, 45, 50, TRUE, '2025-11-12 10:50:00+00'),
(5, 104, 30, 20, FALSE, '2025-12-01 08:20:00+00'),
(6, 105, 60, 55, FALSE, '2025-12-12 12:55:00+00'),
(7, 106, 30, 42, TRUE, '2026-01-15 13:42:00+00'),
(8, 107, 45, 44, FALSE, '2026-02-20 15:44:00+00');

SELECT setval(pg_get_serial_sequence('legal_entities', 'id'), (SELECT MAX(id) FROM legal_entities));
SELECT setval(pg_get_serial_sequence('operators', 'id'), (SELECT MAX(id) FROM operators));
SELECT setval(pg_get_serial_sequence('interception_orders', 'id'), (SELECT MAX(id) FROM interception_orders));
SELECT setval(pg_get_serial_sequence('targets', 'id'), (SELECT MAX(id) FROM targets));
SELECT setval(pg_get_serial_sequence('execution_logs', 'id'), (SELECT MAX(id) FROM execution_logs));
SELECT setval(pg_get_serial_sequence('sla_metrics', 'id'), (SELECT MAX(id) FROM sla_metrics));

COMMIT;
