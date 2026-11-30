SELECT
    m.machine_code,
    m.machine_name,
    m.department,
    SUM(f.produced_qty) AS total_produced,
    SUM(f.scrap_qty) AS total_scrap,
    ROUND(CAST(SUM(f.scrap_qty) AS REAL) / NULLIF(SUM(f.produced_qty), 0) * 100, 2) AS scrap_rate_pct,
    ROUND(m.target_scrap_rate * 100, 2) AS target_scrap_pct,
    ROUND((CAST(SUM(f.scrap_qty) AS REAL) / NULLIF(SUM(f.produced_qty), 0) - m.target_scrap_rate) * 100, 2) AS variance_vs_target_pct,
    ROUND(SUM(f.scrap_qty * f.unit_cost), 2) AS scrap_cost
FROM fact_production f
JOIN dim_machines m ON f.machine_id = m.machine_id
GROUP BY
    m.machine_id,
    m.machine_code,
    m.machine_name,
    m.department,
    m.target_scrap_rate
ORDER BY scrap_cost DESC;

SELECT
    d.defect_code,
    d.category,
    d.severity,
    COUNT(f.log_id) AS occurrences,
    SUM(f.scrap_qty) AS total_scrap_qty,
    ROUND(SUM(f.scrap_qty * f.unit_cost), 2) AS defect_cost,
    ROUND(
        SUM(f.scrap_qty * f.unit_cost) * 100.0 /
        NULLIF(SUM(SUM(f.scrap_qty * f.unit_cost)) OVER (), 0),
        2
    ) AS share_of_total_scrap_cost_pct
FROM fact_production f
JOIN dim_defects d ON f.defect_id = d.defect_id
WHERE f.defect_id IS NOT NULL
GROUP BY
    d.defect_id,
    d.defect_code,
    d.category,
    d.severity
ORDER BY defect_cost DESC;

-- Performance per turno (scarti + scostamento tempi ciclo)
SELECT
    f.shift,
    COUNT(f.log_id) AS total_batches,
    SUM(f.produced_qty) AS total_produced,
    SUM(f.scrap_qty) AS total_scrap,
    ROUND(CAST(SUM(f.scrap_qty) AS REAL) / NULLIF(SUM(f.produced_qty), 0) * 100, 2) AS scrap_rate_pct,
    ROUND(AVG(f.planned_cycle_sec), 2) AS avg_planned_cycle_sec,
    ROUND(AVG(f.actual_cycle_sec), 2) AS avg_actual_cycle_sec,
    ROUND(AVG(f.actual_cycle_sec - f.planned_cycle_sec), 2) AS avg_cycle_variance_sec,
    ROUND(SUM(f.scrap_qty * f.unit_cost), 2) AS scrap_cost
FROM fact_production f
GROUP BY f.shift
ORDER BY scrap_rate_pct DESC;