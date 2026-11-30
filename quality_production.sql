-- Pulizia se rieseguito
DROP TABLE IF EXISTS fact_production;
DROP TABLE IF EXISTS dim_machines;
DROP TABLE IF EXISTS dim_defects;
DROP TABLE IF EXISTS dim_calendar;

CREATE TABLE dim_machines (
    machine_id INTEGER PRIMARY KEY,
    machine_code TEXT NOT NULL,
    machine_name TEXT NOT NULL,
    department TEXT NOT NULL,
    target_scrap_rate REAL NOT NULL -- es. 0.02 = 2%
);

CREATE TABLE dim_defects (
    defect_id INTEGER PRIMARY KEY,
    defect_code TEXT NOT NULL,
    category TEXT NOT NULL,
    severity TEXT NOT NULL
);

CREATE TABLE dim_calendar (
    date_id TEXT PRIMARY KEY, -- formato YYYY-MM-DD
    year INTEGER NOT NULL,
    month INTEGER NOT NULL,
    month_name TEXT NOT NULL,
    quarter TEXT NOT NULL
);

CREATE TABLE fact_production (
    log_id INTEGER PRIMARY KEY,
    date_id TEXT NOT NULL,
    machine_id INTEGER NOT NULL,
    defect_id INTEGER, -- NULL se nessun difetto rilevato
    shift TEXT NOT NULL, -- 'Morning', 'Afternoon', 'Night'
    produced_qty INTEGER NOT NULL,
    scrap_qty INTEGER NOT NULL,
    planned_cycle_sec REAL NOT NULL,
    actual_cycle_sec REAL NOT NULL,
    unit_cost REAL NOT NULL,
    FOREIGN KEY (date_id) REFERENCES dim_calendar(date_id),
    FOREIGN KEY (machine_id) REFERENCES dim_machines(machine_id),
    FOREIGN KEY (defect_id) REFERENCES dim_defects(defect_id)
);

INSERT INTO dim_machines VALUES
(1, 'MCH-01', 'Tornio CNC A1', 'Machining', 0.020),
(2, 'MCH-02', 'Centro Lavoro B2', 'Machining', 0.025),
(3, 'MCH-03', 'Rettifica C1', 'Finishing', 0.015),
(4, 'MCH-04', 'Linea Montaggio D1', 'Assembly', 0.018);

INSERT INTO dim_defects VALUES
(1, 'DEF-01', 'Dimensional', 'High'),
(2, 'DEF-02', 'Surface Finish', 'Medium'),
(3, 'DEF-03', 'Assembly', 'High'),
(4, 'DEF-04', 'Minor Cosmetic', 'Low');

INSERT INTO dim_calendar VALUES
('2026-10-05', 2026, 10, 'October', 'Q4'),
('2026-10-12', 2026, 10, 'October', 'Q4'),
('2026-10-19', 2026, 10, 'October', 'Q4'),
('2026-10-26', 2026, 10, 'October', 'Q4'),
('2026-11-02', 2026, 11, 'November', 'Q4'),
('2026-11-09', 2026, 11, 'November', 'Q4'),
('2026-11-16', 2026, 11, 'November', 'Q4'),
('2026-11-23', 2026, 11, 'November', 'Q4');

INSERT INTO fact_production VALUES
(101, '2026-10-05', 1, 1, 'Morning',   500, 12, 45.0, 46.5, 18.50),
(102, '2026-10-05', 2, 2, 'Afternoon', 420, 14, 60.0, 64.0, 22.00),
(103, '2026-10-05', 3, NULL, 'Night',    380,  4, 50.0, 49.0, 15.00),
(104, '2026-10-12', 1, 2, 'Morning',   520,  9, 45.0, 45.5, 18.50),
(105, '2026-10-12', 4, 3, 'Afternoon', 600, 15, 35.0, 38.0, 12.40),
(106, '2026-10-19', 2, 1, 'Morning',   410, 18, 60.0, 66.5, 22.00),
(107, '2026-10-19', 3, 4, 'Night',     390,  5, 50.0, 51.0, 15.00),
(108, '2026-10-26', 4, NULL, 'Morning',  610,  7, 35.0, 34.5, 12.40),
(109, '2026-11-02', 1, 1, 'Afternoon', 490, 16, 45.0, 48.0, 18.50),
(110, '2026-11-02', 2, 2, 'Night',     400, 13, 60.0, 65.0, 22.00),
(111, '2026-11-09', 3, NULL, 'Morning',  410,  3, 50.0, 48.5, 15.00),
(112, '2026-11-09', 4, 3, 'Night',     580, 19, 35.0, 39.5, 12.40),
(113, '2026-11-16', 1, 4, 'Morning',   530,  8, 45.0, 45.0, 18.50),
(114, '2026-11-16', 2, 1, 'Afternoon', 395, 21, 60.0, 68.0, 22.00),
(115, '2026-11-23', 3, 2, 'Afternoon', 405,  6, 50.0, 50.5, 15.00),
(116, '2026-11-23', 4, NULL, 'Morning',  620,  6, 35.0, 34.0, 12.40);