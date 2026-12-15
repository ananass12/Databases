-- Реестр уполномоченных органов по возрастанию ID.
SELECT id, name, code, contact_person FROM legal_entities ORDER BY id ASC;

-- Все постановления с основными сроками и статусами по возрастанию ID.
SELECT id, order_number, target_type, status, issue_date, expiry_date
FROM interception_orders ORDER BY id ASC;

-- Все объекты и связанные с ними постановления.
SELECT id, order_id, identifier, start_time, is_active FROM targets ORDER BY id;

-- Действующие постановления, срок которых еще не истек; сортировка по ID.
SELECT id, order_number, status, expiry_date
FROM interception_orders
WHERE status = 'ACTIVE' AND expiry_date > NOW()
ORDER BY id ASC;

-- Операторы с уровнем допуска 2 или выше; сортировка по ID.
SELECT id, full_name, login, role, cert_level
FROM operators
WHERE cert_level >= 2
ORDER BY id ASC;

-- Сводка по каждому органу: число постановлений и число действующих.
SELECT e.id, e.name, COUNT(o.id) AS order_count,
       COUNT(o.id) FILTER (WHERE o.status = 'ACTIVE') AS active_count
FROM legal_entities AS e
LEFT JOIN interception_orders AS o ON o.entity_id = e.id
GROUP BY e.id, e.name
ORDER BY e.id ASC;

-- События исполнения с объектом, оператором и номером постановления.
SELECT l.id, l."timestamp", l.action, t.identifier, o.order_number,
       p.full_name AS operator_name, l.duration_sec
FROM execution_logs AS l
JOIN targets AS t ON t.id = l.target_id
JOIN interception_orders AS o ON o.id = t.order_id
JOIN operators AS p ON p.id = l.operator_id
ORDER BY l.id ASC;

-- Среднее фактическое время реакции по органу; оставить группы с 2+ замерами.
SELECT e.id, e.name, COUNT(*) AS measurement_count,
       ROUND(AVG(s.actual_response_min), 1) AS avg_response_min
FROM sla_metrics AS s
JOIN interception_orders AS o ON o.id = s.order_id
JOIN legal_entities AS e ON e.id = o.entity_id
GROUP BY e.id, e.name
HAVING COUNT(*) >= 2
ORDER BY e.id ASC;

-- Нарушения SLA за период: CTE задает период отчета.
WITH report_period AS (
    SELECT TIMESTAMPTZ '2025-11-01 00:00:00+00' AS date_from,
           TIMESTAMPTZ '2026-01-01 00:00:00+00' AS date_to
)
SELECT s.id, o.order_number, s.required_response_min, s.actual_response_min, s.measured_at
FROM sla_metrics AS s
JOIN interception_orders AS o ON o.id = s.order_id
CROSS JOIN report_period AS r
WHERE s.is_breached AND s.measured_at >= r.date_from AND s.measured_at < r.date_to
ORDER BY s.id ASC;

-- Пять последних изменений постановлений; выбранные записи выводятся по возрастанию ID.
SELECT id, table_name, record_id, operator_id, action, changed_at
FROM (
    SELECT id, table_name, record_id, operator_id, action, changed_at
    FROM audit_trail
    WHERE table_name = 'interception_orders'
    ORDER BY changed_at DESC, id DESC
    LIMIT 5
) AS latest_changes
ORDER BY id ASC;
