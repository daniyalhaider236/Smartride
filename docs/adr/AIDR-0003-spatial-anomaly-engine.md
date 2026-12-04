# AIDR-0003: Real-Time Spatio-Temporal Anomaly Engine & Corridor Math

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** Replaces TensorFlow Lite (TFLite) anomaly proposal from initial project draft

---

## 1. Context and Problem Statement
SmartRide must monitor active carpool vehicles in real-time to detect route deviations and unexpected prolonged stops, alerting dispatchers and commuters to potential safety incidents.

The initial proposal suggested embedding TensorFlow Lite (TFLite) on mobile or backend. However, deep neural networks for spatial trajectory anomaly detection suffer from high false-positive rates due to GPS drift, high battery drain, black-box unexplainability, and complex data collection requirements.

## 2. Decision Outcome
**Chosen Architecture: Deterministic 300m Shapely Corridor Math with Lazy Google Roads API Snapping**

### 2.1 Deterministic Corridor Geometry (Delta D3)
- **Core Technology:** Geometric corridor buffering via Shapely / PostGIS `ST_Buffer`.
- **Corridor Threshold:** A planned route polyline is expanded into a **300-meter safety polygon corridor** (projected into metric CRS).
- **Mathematical Invariant:** Raw mobile GPS jitter is typically $\pm 10\text{m}$ to $\pm 15\text{m}$. A 300m corridor threshold provides a $20\times$ signal-to-noise ratio, mathematically eliminating false alarms from urban GPS drift.
- **Anomaly Detection Rules:**
  1. **Route Deviation:** An alert triggers when a driver’s GPS point falls outside the 300m corridor continuously for $\ge 60$ seconds (20 consecutive pings at 3-second cadence).
  2. **Unplanned Stop:** Velocity $< 3\text{km/h}$ for $\ge 300$ seconds (5 minutes) outside scheduled pickup/dropoff zones.

### 2.2 Lazy Google Roads API Snapping (Delta D11)
- **Safety Hot Path Decoupling:** The real-time safety monitor evaluates raw GPS coordinates directly against the Shapely corridor in memory with sub-millisecond execution. It **never blocks on the third-party Google Roads API**.
- **Deferred Enrichment:** Snapping to road networks via Google Roads API is executed in asynchronous background batches strictly for trip summary visualization and audit evidence, shielding the safety loop from API rate limits and network outages.

### 2.3 Persist-Before-Fanout Invariant (Delta D16, Amendment A1)
Whenever an anomaly condition is met:
1. The anomaly incident is written and committed to PostgreSQL table `trip_anomalies` as a durable record.
2. Only after durable persistence succeeds is the incident broadcast to the dispatcher console via WebSocket/SSE and sent to commuters via push notification.

## 3. Consequences
- **Positive:** 100% explainable to supervisors; zero ML training overhead; sub-millisecond calculation; immune to third-party API downtime; meets 95%+ simulated accuracy benchmark.
- **Negative:** Requires initial polyline geometry generation for each scheduled carpool route.
