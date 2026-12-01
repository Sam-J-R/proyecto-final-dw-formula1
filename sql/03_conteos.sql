-- Conteos bronze
SELECT 'bronze.circuits' AS tabla, COUNT(*) AS filas FROM bronze.circuits
UNION ALL SELECT 'bronze.constructors' AS tabla, COUNT(*) AS filas FROM bronze.constructors
UNION ALL SELECT 'bronze.drivers' AS tabla, COUNT(*) AS filas FROM bronze.drivers
UNION ALL SELECT 'bronze.races' AS tabla, COUNT(*) AS filas FROM bronze.races
UNION ALL SELECT 'bronze.results' AS tabla, COUNT(*) AS filas FROM bronze.results
UNION ALL SELECT 'bronze.status' AS tabla, COUNT(*) AS filas FROM bronze.status
UNION ALL SELECT 'bronze.pit_stops' AS tabla, COUNT(*) AS filas FROM bronze.pit_stops;

-- Conteos silver
SELECT 'silver.circuits' AS tabla, COUNT(*) AS filas FROM silver.circuits
UNION ALL SELECT 'silver.constructors' AS tabla, COUNT(*) AS filas FROM silver.constructors
UNION ALL SELECT 'silver.drivers' AS tabla, COUNT(*) AS filas FROM silver.drivers
UNION ALL SELECT 'silver.races' AS tabla, COUNT(*) AS filas FROM silver.races
UNION ALL SELECT 'silver.results' AS tabla, COUNT(*) AS filas FROM silver.results
UNION ALL SELECT 'silver.status' AS tabla, COUNT(*) AS filas FROM silver.status
UNION ALL SELECT 'silver.pit_stops' AS tabla, COUNT(*) AS filas FROM silver.pit_stops
UNION ALL SELECT 'silver.quarantine_results' AS tabla, COUNT(*) AS filas FROM silver.quarantine_results;

-- Conteos gold
SELECT 'gold.dim_date' AS tabla, COUNT(*) AS filas FROM gold.dim_date
UNION ALL SELECT 'gold.dim_race' AS tabla, COUNT(*) AS filas FROM gold.dim_race
UNION ALL SELECT 'gold.dim_driver' AS tabla, COUNT(*) AS filas FROM gold.dim_driver
UNION ALL SELECT 'gold.dim_constructor' AS tabla, COUNT(*) AS filas FROM gold.dim_constructor
UNION ALL SELECT 'gold.dim_circuit' AS tabla, COUNT(*) AS filas FROM gold.dim_circuit
UNION ALL SELECT 'gold.dim_status' AS tabla, COUNT(*) AS filas FROM gold.dim_status
UNION ALL SELECT 'gold.fact_race_results' AS tabla, COUNT(*) AS filas FROM gold.fact_race_results
UNION ALL SELECT 'gold.fact_pit_stops' AS tabla, COUNT(*) AS filas FROM gold.fact_pit_stops;
