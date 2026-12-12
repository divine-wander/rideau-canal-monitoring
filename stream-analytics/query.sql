--ChatGPT was used to generate the query below. The query aggregates sensor readings from the Rideau Canal monitoring system, classifies ice conditions based on average ice thickness and surface temperature, and stores the results in both Cosmos DB and Blob Storage for further analysis and dashboard visualization.
-- Aggregate sensor readings every five minutes
WITH SensorStats AS
(
    SELECT
        location,
        System.Timestamp() AS windowEnd,
        AVG(iceThickness) AS avgIceThickness,
        MIN(iceThickness) AS minIceThickness,
        MAX(iceThickness) AS maxIceThickness,
        AVG(surfaceTemperature) AS avgSurfaceTemperature,
        MIN(surfaceTemperature) AS minSurfaceTemperature,
        MAX(surfaceTemperature) AS maxSurfaceTemperature,
        MAX(snowAccumulation) AS maxSnowAccumulation,
        AVG(externalTemperature) AS avgExternalTemperature,
        COUNT(*) AS readingCount
    FROM [sensor-input] TIMESTAMP BY [timestamp]
    GROUP BY
        location,
        TumblingWindow(minute, 5)
),

-- Generate document IDs and classify ice conditions
ProcessedReadings AS
(
    SELECT
        CONCAT(location, '-', CAST(windowEnd AS nvarchar(max))) AS id,
        location,
        windowEnd AS [timestamp],
        avgIceThickness,
        minIceThickness,
        maxIceThickness,
        avgSurfaceTemperature,
        minSurfaceTemperature,
        maxSurfaceTemperature,
        maxSnowAccumulation,
        avgExternalTemperature,
        readingCount,
        CASE
            WHEN avgIceThickness >= 30
                AND avgSurfaceTemperature <= -2
                THEN 'Safe'
            WHEN avgIceThickness >= 25
                AND avgSurfaceTemperature <= 0
                THEN 'Caution'
            ELSE 'Unsafe'
        END AS safetyStatus
    FROM SensorStats
)

-- Store aggregated readings for the dashboard
SELECT *
INTO [cosmos-output]
FROM ProcessedReadings;

-- Archive aggregated readings
SELECT *
INTO [blob-output]
FROM ProcessedReadings;