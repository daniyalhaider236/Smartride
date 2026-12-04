# ADR-0005: Background Task Runner, Compute Isolation & GA Failure Fallback

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** Replaces Celery proposal from initial Genesis draft

---

## 1. Context and Problem Statement
SmartRide requires background batch execution for:
1. Daily 20:00 Provisional Carpool Matching (advisory preview).
2. Daily 22:15 Binding Carpool Optimization with the DEAP Genetic Algorithm (after the 22:00 commuter skip deadline, Delta D10).
3. Nightly database backups and subscription billing status updates.

The initial proposal suggested Celery with RabbitMQ/Redis and Flower. However, for a two-person engineering team, Celery introduces high operational surface area (broker transport timeouts, prefork deadlocks with C-extensions like NumPy/GEOS, and complex worker clustering). Conversely, running a lightweight scheduler inside the FastAPI web process risks dropping scheduled jobs whenever the web server restarts. Furthermore, APScheduler lacks native dead-letter queues, so an unhandled failure in the 22:15 GA could leave hundreds of morning commuters stranded with zero ride assignments.

## 2. Decision Outcome
**Chosen Architecture: APScheduler in a Dedicated Worker Container with Deterministic Greedy Fallback**

### 2.1 Dedicated Worker Container (Delta D17, Amendment A3)
- The scheduler runs in an isolated container: `services/worker/` (Dockerfile separate from API).
- **Process Isolation:** The web API (`services/backend/`) and worker container share the same PostgreSQL database and Redis cache but run in separate Linux processes. An API crash, redeployment, or rolling restart has zero effect on the worker scheduler.
- **Concurrency Model:** APScheduler dispatches compute-heavy tasks via `ProcessPoolExecutor` using Python's `spawn` start method. This provides 100% CPU core utilization across physical cores with zero Global Interpreter Lock (GIL) contention and zero fork-safety bugs in NumPy/DEAP.

### 2.2 Schedule Matrix
| Job Name | Schedule (PKT) | Execution Engine | Output Destination |
| :--- | :--- | :--- | :--- |
| **Provisional Run** | `20:00` daily | APScheduler $\to$ ProcessPool | `carpool_provisional_matches` |
| **Confirmation Deadline** | `22:00` daily | Database lock trigger | Locks ride instance status |
| **Binding GA Run** | `22:15` daily | DEAP GA $\to$ ProcessPool | `carpool_assignments` + FCM Push |
| **Database Backup** | `03:00` daily | Shell `pg_dump` | Compressed storage |

### 2.3 The Deterministic Greedy Fallback Protocol (System Invariant)
To resolve the absence of Celery's dead-letter queues and ensure **zero riders are left unassigned**, the worker enforces an automated four-stage fallback engine:

```mermaid
flowchart TD
    Trigger["22:15 PKT Binding Run Triggered"] --> Exec["Execute DEAP Genetic Algorithm<br/>(Timeout: 120 seconds)"]
    Exec --> Check{"Execution Successful?"}
    Check -- "YES" --> Commit["Commit Optimized Roster to Database<br/>Record SEV-0 in job_runs"]
    Check -- "NO (Crash / Timeout > 120s / OOM)" --> Fallback["<b>TRIGGER DETERMINISTIC FALLBACK</b><br/>Execute greedy_baseline_matcher()"]
    Fallback --> Assign["Greedy Spatial Pairing (ST_DWithin)<br/>Commit Baseline Roster to Database"]
    Assign --> Alert["1. Record SEV-2 Incident in job_runs<br/>2. Emit Dispatcher Alert: ALGORITHM_FALLBACK<br/>3. Dispatch Commuter Notifications before 22:30"]
```

1. **Timeout & Exception Interceptor:** The binding job execution is wrapped in a hard 120-second timeout watchdog.
2. **Deterministic Baseline Execution:** If the GA raises an unhandled exception, runs out of memory, or exceeds 120 seconds, the worker immediately triggers `greedy_baseline_matcher()`. This algorithm assigns commuters to drivers sequentially using spatial proximity along active driver polylines (`ST_DWithin`).
3. **Guaranteed Assignment Invariant:** Every confirmed commuter is guaranteed a driver assignment prior to the 22:30 notification window.
4. **Audit & Alerting:** The fallback logs a `SEV-2` incident record into the `job_runs` table containing full traceback, execution parameters, and sends an urgent notification to the admin console.

## 3. Consequences
- **Positive:** Zero broker infrastructure (RabbitMQ/Flower eliminated); immune to API server restarts; bulletproof failure tolerance with zero commuter dropouts.
- **Negative:** Horizontal scaling across multiple worker physical servers requires database-backed job locking (e.g. `PostgreSQL` advisory locks in APScheduler SQLAlchemy JobStore).
