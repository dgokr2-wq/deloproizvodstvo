WITH period AS (
 SELECT timestamptz '2026-12-01 00:00+03' AS d1, timestamptz '2027-01-01 00:00+03' AS d2
)
SELECT count(*) AS total,
 count(*) FILTER(WHERE accepted_at<=due_at) AS on_time,
 round(100.0*count(*) FILTER(WHERE accepted_at<=due_at)/NULLIF(count(*),0),2) AS on_time_pct
FROM task,period WHERE due_at>=d1 AND due_at<d2;

SELECT d.reg_no,t.due_at,e.name
FROM task t JOIN document d ON d.id=t.document_id JOIN employee e ON e.id=t.employee_id
WHERE t.accepted_at IS NULL AND t.due_at<current_timestamp ORDER BY t.due_at;

SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY extract(epoch FROM (registered_at-received_at))/60.0)
 AS median_minutes FROM document
WHERE received_at>=timestamptz '2026-12-01 00:00+03' AND received_at<timestamptz '2027-01-01 00:00+03';
