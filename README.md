# Rideau Canal Skateway – Real-Time IoT Monitoring System

## 1. Student Information

| Information | Details |
|---|---|
| Student Name | Morgan Wahome Githae |
| Student ID | 041190944 |
| Institution | Algonquin College |
| Course | CST8916 – Remote Data |
| Assignment | Final Project |
| GitHub | [divine-wander](https://github.com/divine-wander) |
| Completion Date | December 12, 2026 |

## 2. Project Overview

The Rideau Canal Skateway Monitoring System is a cloud-based IoT application designed to monitor simulated environmental conditions across three locations along the Rideau Canal in Ottawa, Ontario.

The system collects sensor telemetry, processes environmental measurements, determines safety classifications and presents the results through an interactive web dashboard.

Microsoft Azure services are used to implement an end-to-end architecture covering data ingestion, stream processing, operational storage, historical storage and web application hosting.

### Project Links

| Resource | Link |
|---|---|
| Main Project Repository | [rideau-canal-monitoring](https://github.com/divine-wander/rideau-canal-monitoring) |
| Sensor Simulation Repository | [rideau-canal-sensor-simulation](https://github.com/divine-wander/rideau-canal-sensor-simulation) |
| Dashboard Repository | [rideau-canal-dashboard](https://github.com/divine-wander/rideau-canal-dashboard) |
| Live Azure Dashboard | [Open Monitoring Dashboard](https://rideau-dashboard-mwg.azurewebsites.net) |
| Video Demonstration | [Watch on YouTube](https://youtu.be/VrcpxfGrqH0) |

## 3. Scenario and Problem Statement

The Rideau Canal Skateway experiences changing environmental conditions throughout the winter season. Ice thickness, surface temperature, snowfall and external air temperature can vary across different locations.

Traditional monitoring approaches may require manual inspection and periodic reporting, making it difficult to continuously evaluate conditions across multiple locations.

This project demonstrates how IoT devices and cloud-based stream processing can support centralized environmental monitoring by automatically collecting, processing and visualizing sensor measurements.

The implementation uses simulated sensor readings and is intended exclusively for educational purposes.

## 4. Project Objectives

- Simulate environmental telemetry from three monitoring locations.
- Securely transmit sensor readings to Azure IoT Hub every 10 seconds.
- Process incoming telemetry using five-minute tumbling windows.
- Classify simulated skating conditions as Safe, Caution or Unsafe.
- Store aggregated records in Azure Cosmos DB.
- Archive historical aggregations in Azure Blob Storage.
- Develop a responsive dashboard supported by REST API endpoints.
- Visualize environmental trends from the previous hour.
- Deploy and validate the application using Azure App Service.
- Apply secure credential handling and version control practices.

## 5. System Architecture

![Rideau Canal Monitoring Architecture](architecture/architecture-diagram.png)

### Architecture Overview

The system consists of six logical layers.

| Layer | Component | Responsibility |
|---|---|---|
| Simulation | Python sensor simulator | Generates environmental telemetry from three locations |
| Ingestion | Azure IoT Hub | Receives authenticated sensor messages |
| Processing | Azure Stream Analytics | Aggregates telemetry and applies safety classification rules |
| Operational storage | Azure Cosmos DB | Stores processed records for dashboard queries |
| Historical storage | Azure Blob Storage | Archives processed aggregations |
| Application and presentation | Flask, Azure App Service and Chart.js | Retrieves and visualizes environmental measurements |

### End-to-End Data Flow

1. Three simulated IoT devices generate environmental measurements every 10 seconds.
2. Sensor messages are transmitted to Azure IoT Hub using individual device credentials.
3. Azure Stream Analytics consumes incoming messages through a dedicated consumer group.
4. Measurements are grouped by monitoring location using five-minute tumbling windows.
5. Aggregated measurements are evaluated against the configured safety classification rules.
6. Processed records are written to Cosmos DB and Blob Storage.
7. The Flask REST API retrieves operational data from Cosmos DB.
8. The dashboard displays current conditions and historical trends, refreshing approximately every 30 seconds.

## 6. Azure Infrastructure

All Azure resources were deployed under the Azure for Students subscription.

| Resource | Resource Name | Region | Configuration |
|---|---|---|---|
| Resource Group | `cst8916-final-rg` | Sweden Central | Central resource management |
| IoT Hub | `rideau-iot-mwg` | Canada Central | F1 Free |
| Stream Analytics | `rideau-analytics-mwg` | Canada Central | 1 SU V2 |
| Storage Account | `rideaustmwg` | Canada Central | Standard LRS |
| Cosmos DB | `rideau-cosmos-mwg` | Sweden Central | NoSQL, 400 RU/s |
| App Service Plan | `rideau-plan-mwg` | Sweden Central | Linux F1 Free |
| Web App | `rideau-dashboard-mwg` | Sweden Central | Python 3.14 |

Resources were distributed across Canada Central and Sweden Central because of regional service availability and subscription quota restrictions.

## 7. Component Implementation

### 7.1 IoT Sensor Simulation

The Python sensor simulator represents three monitoring devices.

| Monitoring Location | Device ID | Expected Status |
|---|---|---|
| Dow's Lake | `dows-lake-sensor` | Safe |
| Fifth Avenue | `fifth-avenue-sensor` | Caution |
| National Arts Centre (NAC) | `nac-sensor` | Unsafe |

Each device generates the following measurements:

- Ice thickness in centimetres.
- Surface temperature in degrees Celsius.
- Snow accumulation in centimetres.
- External air temperature in degrees Celsius.
- UTC timestamp and device identification.

Example simulated telemetry:

```json
{
  "deviceId": "dows-lake-sensor",
  "location": "Dow's Lake",
  "timestamp": "2026-12-12T15:25:00Z",
  "iceThickness": 35.42,
  "surfaceTemperature": -5.63,
  "snowAccumulation": 4.82,
  "externalTemperature": -8.15
}
```

The simulator uses randomized measurements within predefined ranges to represent different environmental conditions.

Implementation and configuration instructions are available in the [Sensor Simulation Repository](https://github.com/divine-wander/rideau-canal-sensor-simulation).

### 7.2 Azure IoT Hub

Azure IoT Hub provides the ingestion layer for sensor telemetry.

Three devices were registered, with individual SAS-based authentication credentials used to establish secure connections.

A dedicated consumer group named `rideau-analytics` was configured for Stream Analytics to consume incoming telemetry independently.

### 7.3 Azure Stream Analytics

Azure Stream Analytics processes incoming sensor telemetry using five-minute tumbling windows grouped by monitoring location.

| Aggregation | Purpose |
|---|---|
| Average, minimum and maximum ice thickness | Evaluate ice conditions and variations |
| Average, minimum and maximum surface temperature | Evaluate temperature conditions |
| Maximum snow accumulation | Identify the highest recorded snow accumulation |
| Average external temperature | Monitor surrounding weather conditions |
| Reading count | Measure the number of processed telemetry records |
| Safety classification | Determine simulated skating conditions |

The processing job uses the following input and outputs:

| Configuration | Name |
|---|---|
| IoT Hub input | `sensor-input` |
| Cosmos DB output | `cosmos-output` |
| Blob Storage output | `blob-output` |
| Aggregation window | 5 minutes |

The complete processing query is available in [stream-analytics/query.sql](stream-analytics/query.sql).

### 7.4 Safety Classification

Safety status is calculated using average ice thickness and average surface temperature.

| Classification | Conditions |
|---|---|
| Safe | Ice thickness ≥ 30 cm AND surface temperature ≤ -2°C |
| Caution | Ice thickness ≥ 25 cm AND surface temperature ≤ 0°C, when Safe criteria are not met |
| Unsafe | Conditions do not satisfy either Safe or Caution criteria |

The Safe condition is evaluated first, followed by Caution. All remaining conditions are classified as Unsafe.

These thresholds are assignment-defined simulation rules and are not official skating safety guidelines.

### 7.5 Azure Cosmos DB

Cosmos DB provides operational storage for processed environmental measurements.

| Configuration | Value |
|---|---|
| API | NoSQL |
| Database | `RideauCanalDB` |
| Container | `SensorAggregations` |
| Partition key | `/location` |
| Provisioned throughput | 400 RU/s |
| Document identifier | Location and aggregation timestamp |

Partitioning records by location supports efficient retrieval of the latest measurements for each monitoring location.

Example aggregated document:

```json
{
  "id": "Dow's Lake-2026-12-12T15:25:00.0000000Z",
  "location": "Dow's Lake",
  "timestamp": "2026-12-12T15:25:00Z",
  "avgIceThickness": 34.89,
  "minIceThickness": 32.42,
  "maxIceThickness": 37.47,
  "avgSurfaceTemperature": -5.58,
  "minSurfaceTemperature": -7.83,
  "maxSurfaceTemperature": -3.04,
  "maxSnowAccumulation": 9.84,
  "avgExternalTemperature": -6.01,
  "readingCount": 30,
  "safetyStatus": "Safe"
}
```

The document above illustrates the aggregation schema.

### 7.6 Azure Blob Storage

Azure Blob Storage provides historical archival storage for processed measurements.

| Configuration | Value |
|---|---|
| Storage account | `rideaustmwg` |
| Container | `historical-data` |
| Redundancy | Locally redundant storage |
| Output format | Line-separated JSON |
| Access | Private |
| Output path | `aggregations/{date}/{time}` |

Historical records are organized by date and hour.

Example directory structure:

```text
historical-data/
└── aggregations/
    └── 2026/
        └── 12/
            └── 12/
                └── 13/
                    └── [aggregation files]
```

Blob Storage provides a separate historical archive without requiring the monitoring dashboard to query archived files.

### 7.7 Flask REST API

The Flask backend retrieves aggregated records from Cosmos DB using read-only database credentials.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Render the monitoring dashboard |
| GET | `/api/latest` | Retrieve the latest aggregation for each location |
| GET | `/api/history` | Retrieve aggregations from the previous hour |
| GET | `/api/status` | Retrieve overall safety status and reporting statistics |
| GET | `/health` | Verify application and database connectivity |

Detailed endpoint documentation is available in the [Dashboard API Documentation](https://github.com/divine-wander/rideau-canal-dashboard/blob/main/docs/api-documentation.md).

### 7.8 Monitoring Dashboard

The monitoring dashboard was implemented using HTML, CSS, JavaScript and Chart.js.

Its features include:

- Individual monitoring cards for all three locations.
- Safety classification badges.
- Average, minimum and maximum environmental measurements.
- Overall system safety status.
- Number of reporting locations.
- Four historical line charts covering the previous hour.
- Automatic refresh approximately every 30 seconds.
- Stale-data detection and connection error handling.
- Responsive interface design.

The application was deployed using Azure App Service with Python 3.14, Gunicorn and HTTPS-only access.

**Live Application:** https://rideau-dashboard-mwg.azurewebsites.net

Implementation and deployment instructions are available in the [Dashboard Repository](https://github.com/divine-wander/rideau-canal-dashboard).

## 8. Security Implementation

| Security Control | Implementation |
|---|---|
| Device authentication | Individual IoT device SAS credentials |
| Local credential management | Environment variables stored in `.env` files |
| Cloud credential management | Azure App Service application settings |
| Database access | Read-only Cosmos DB credentials for the dashboard |
| Transport security | HTTPS-only web application access |
| Historical storage | Private Blob Storage container |
| Source code security | Sensitive files excluded through `.gitignore` |
| Deployment security | Credentials and local virtual environments excluded from ZIP packages |

The public dashboard exposes simulated environmental measurements through read-only API endpoints. Database credentials remain on the backend and are not exposed to browser clients.

## 9. Setup and Reproduction

### Prerequisites

- Azure subscription.
- Python 3.14.
- Azure CLI.
- Git.
- Registered IoT Hub devices.
- Configured Stream Analytics job.
- Azure Cosmos DB and Blob Storage.
- Azure App Service for cloud deployment.

### Implementation Sequence

1. Provision Azure IoT Hub and register the three simulated devices.
2. Configure the sensor simulator using individual device connection strings.
3. Provision Cosmos DB and create the database and container.
4. Create the Storage Account and historical archive container.
5. Configure Stream Analytics input, outputs and processing query.
6. Start the Stream Analytics job and sensor simulator.
7. Verify processed records in Cosmos DB and Blob Storage.
8. Configure and run the Flask dashboard locally.
9. Validate the dashboard and REST API endpoints.
10. Deploy the dashboard to Azure App Service and verify public access.

Detailed installation, configuration and deployment instructions are maintained in the individual component repositories.

## 10. Testing and Validation

The complete system was tested locally and in Azure.

### Validation Results

| Test | Expected Result | Observed Result |
|---|---|---|
| IoT device registration | Three registered devices | 3 devices |
| Sensor telemetry ingestion | Messages received by IoT Hub | Passed |
| Stream Analytics processing | Five-minute aggregations | Passed |
| Cosmos DB output | Aggregated documents stored | Passed |
| Blob Storage output | Historical JSON files created | Passed |
| Dow's Lake status | Safe | Safe |
| Fifth Avenue status | Caution | Caution |
| NAC status | Unsafe | Unsafe |
| Overall safety status | Unsafe | Unsafe |
| Reporting locations | 3/3 | 3/3 |
| Readings per complete location window | 30 | 30 |
| Historical API records | Approximately 36 | 36 |
| Local dashboard | Accessible | Passed |
| Azure dashboard | Publicly accessible through HTTPS | Passed |
| Health endpoint | Healthy and connected | Passed |

### Azure Health Check

```json
{
  "database": "connected",
  "status": "healthy"
}
```

### Overall System Status

The following response was observed during Azure testing:

```json
{
  "lastUpdated": "2026-12-12T15:25:00Z",
  "locationsReporting": 3,
  "overallStatus": "Unsafe",
  "statusCounts": {
    "Caution": 1,
    "Safe": 1,
    "Unsafe": 1
  },
  "totalLocations": 3
}
```

The overall status correctly reflected the Unsafe classification reported by the NAC monitoring location.

## 11. Results and Performance Analysis

### Expected Telemetry Throughput

| Metric | Value |
|---|---:|
| Number of simulated devices | 3 |
| Transmission interval | 10 seconds |
| Messages per device per minute | 6 |
| Total messages per minute | 18 |
| Total messages per five-minute window | 90 |
| Total messages per hour | 1,080 |
| Aggregated records per five-minute window | 3 |
| Aggregated records per hour | 36 |
| Dashboard refresh interval | 30 seconds |

### Data Reduction

The system converts approximately 1,080 raw sensor messages per hour into 36 aggregated records.

This represents an approximately 96.67% reduction in the number of records stored by the aggregation pipeline.

Aggregation reduces operational storage requirements and simplifies historical dashboard queries while retaining useful statistical measurements.

However, individual raw sensor readings are not retained in the configured historical aggregation output.

### Observed Results

During testing, complete five-minute aggregation windows contained 30 sensor readings per location.

The historical API returned 36 records during a complete one-hour monitoring period, matching the expected aggregation rate.

The dashboard successfully displayed all three safety classifications and retrieved updated measurements from Cosmos DB.

The dashboard refresh interval is independent of the Stream Analytics aggregation interval. Although the application checks for updates approximately every 30 seconds, new aggregated measurements are normally produced every five minutes.

## 12. Challenges and Solutions

| Challenge | Resolution |
|---|---|
| IoT Hub unavailable in the initially selected region | Deployed IoT Hub in Canada Central |
| Azure resource provider registration | Registered the required resource provider |
| IoT Hub SAS authentication restrictions | Configured local and device authentication settings |
| Incorrect environment configuration | Corrected `.env` formatting and verified variable names |
| Python interpreter mismatch | Verified the virtual environment and installed dependencies |
| Cosmos DB regional capacity restrictions | Provisioned Cosmos DB in Sweden Central |
| App Service F1 quota restriction in Canada Central | Created the free App Service plan in Sweden Central |
| PowerShell interpretation of the runtime separator | Used `PYTHON:3.14` during Web App creation |
| Azure deployment startup timeout | Examined startup logs and independently verified the running application |
| Sensitive configuration management | Excluded credentials from Git and configured cloud environment variables |

The Azure CLI reported a startup timeout during deployment. However, the application startup logs confirmed successful initialization, and subsequent browser and API testing verified that the deployed application was operational.

The exact cause of the deployment status discrepancy was not established.

## 13. Implementation Evidence

### 13.1 Registered IoT Devices

![IoT Hub Devices](screenshots/01-iot-hub-devices.png)

### 13.2 IoT Hub Telemetry Metrics

![IoT Hub Metrics](screenshots/02-iot-hub-metrics.png)

### 13.3 Stream Analytics Query

![Stream Analytics Query](screenshots/03-stream-analytics-query.png)

### 13.4 Running Stream Analytics Job

![Stream Analytics Running](screenshots/04-stream-analytics-running.png)

### 13.5 Cosmos DB Aggregated Records

![Cosmos DB Data](screenshots/05-cosmos-db-data.png)

### 13.6 Blob Storage Historical Files

![Blob Storage Files](screenshots/06-blob-storage-files.png)

### 13.7 Local Monitoring Dashboard

![Local Dashboard](screenshots/07-dashboard-local.png)

### 13.8 Azure-hosted Monitoring Dashboard

![Azure Dashboard](screenshots/08-dashboard-azure.png)

## 14. Limitations and Future Improvements

The current implementation successfully demonstrates the required cloud-based IoT monitoring workflow. However, several improvements could support a production deployment.

- Integration with physical environmental sensors.
- Managed identity instead of key-based database authentication.
- Azure Key Vault for centralized secret management.
- Alert notifications when Unsafe conditions are detected.
- Per-location stale-data detection and device health monitoring.
- Retention of raw telemetry for additional analysis.
- Automated CI/CD deployment pipelines.
- Application monitoring using Azure Monitor and Application Insights.
- Additional monitoring locations and scalable hosting resources.

The current safety classifications are based entirely on simulated readings and assignment-defined thresholds.

## 15. Lessons Learned

This project provided practical experience in integrating IoT devices, real-time stream processing, cloud storage and web applications.

It also demonstrated the importance of secure credential management, regional service availability, resource quotas, deployment diagnostics and independent application validation.

Working with multiple Azure services reinforced the importance of understanding data flow and dependencies when troubleshooting distributed cloud applications.

## 16. Conclusion

The Rideau Canal Skateway Monitoring System successfully demonstrates an end-to-end cloud-based IoT architecture.

Simulated sensor telemetry is securely transmitted to Azure IoT Hub, processed by Stream Analytics, stored in Cosmos DB and Blob Storage, and visualized through an Azure-hosted monitoring dashboard.

The observed results confirmed successful data ingestion, aggregation, storage, safety classification and application integration across all three monitoring locations.

## 17. Video Demonstration

**YouTube Demonstration:** [Watch the Project Demonstration](https://youtu.be/VrcpxfGrqH0)

The demonstration will cover the system architecture, sensor simulation, Azure resources, stream processing query, stored measurements, dashboard functionality and implementation challenges.

## 18. AI Disclosure

ChatGPT was used throughout the project to assist with architecture planning, Python and JavaScript code development, Stream Analytics query construction, troubleshooting, deployment guidance, technical explanations and documentation.


## 19. References

1. Microsoft. Azure IoT Hub documentation. https://learn.microsoft.com/en-us/azure/iot-hub/
2. Microsoft. Azure Stream Analytics documentation. https://learn.microsoft.com/en-us/azure/stream-analytics/
3. Microsoft. Azure Cosmos DB documentation. https://learn.microsoft.com/en-us/azure/cosmos-db/
4. Microsoft. Azure Blob Storage documentation. https://learn.microsoft.com/en-us/azure/storage/blobs/
5. Microsoft. Azure App Service documentation. https://learn.microsoft.com/en-us/azure/app-service/
6. Pallets. Flask documentation. https://flask.palletsprojects.com/
7. Chart.js. Chart.js documentation. https://www.chartjs.org/docs/latest/

---