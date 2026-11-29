# Sparky LMS — Production Operational Runbook & Disaster Recovery

**Document Version:** 1.0.0  
**Target Environment:** Production Docker Compose & Bare-Metal Linux Deployments  
**Standard Review Cycle:** Quarterly  

---

## 1. Automated Database Backup & Restoration Verification

Sparky LMS mandates automated daily backups with gzip compression, non-blocking snapshot isolation, and regular restoration drills.

### A. Backup Architecture & Scripts
- **Script Location:** `scripts/backup.sh`
- **Engine Support:** MariaDB 10.6+ / 10.11+ and MySQL 8.0+
- **Snapshot Parameters:**
  - `--single-transaction`: Guarantees consistent ACID read snapshots for all InnoDB tables without table locks.
  - `--quick`: Streams rows row-by-row directly to gzip without buffering massive datasets in RAM.
  - `--routines --triggers --events`: Backs up stored procedures, triggers, and scheduled database events.
  - `--default-character-set=utf8mb4`: Enforces 4-byte UTF-8 character encoding fidelity.

### B. Daily Backup Automation via Cron
Add the following job to `/etc/cron.d/sparky-backup` or the host root crontab:
```cron
# Execute daily database backup at 02:00 AM UTC
0 2 * * * root /bin/bash /opt/sparky-lms/scripts/backup.sh >> /var/log/sparky-backup.log 2>&1
```

### C. Live Restoration into an Empty Database
Before applying any backup in production, verify the dump by restoring into an empty staging or test database:
```bash
# 1. Verify archive integrity
gzip -t /var/backups/sparky-lms/sparky_lms_backup_20261129.sql.gz

# 2. Create a clean empty database
mariadb -u root -p -e "CREATE DATABASE sparky_drill_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 3. Restore the archive
./scripts/restore.sh /var/backups/sparky-lms/sparky_lms_backup_20261129.sql.gz sparky_drill_test

# 4. Verify table counts and row integrity
mariadb -u root -p -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='sparky_drill_test';"
# Expected: >= 150 tables

# 5. Clean up drill database
mariadb -u root -p -e "DROP DATABASE sparky_drill_test;"
```

---

## 2. Health Monitoring & Logging Architecture

Sparky LMS services emit structured logs and provide health check probes for automated orchestration.

### A. Service Health Probes
| Service | Probe Command | Interval | Timeout | Healthy Condition |
| :--- | :--- | :--- | :--- | :--- |
| **Nginx Web Gateway** | `curl -f -k https://localhost/health \|\| exit 1` | 10s | 5s | HTTP 200 / 302 |
| **PHP-FPM Application** | `php-fpm-healthcheck \|\| cgi-fcgi -bind -connect 127.0.0.1:9000` | 10s | 5s | FastCGI responder active |
| **MariaDB 10.11** | `healthcheck.sh --connect --innodb_initialized` | 10s | 5s | mysqld ready for connections |
| **Redis 7 In-Memory** | `redis-cli -a "$REDIS_PASSWORD" ping` | 10s | 5s | PONG |

### B. Log Locations & Rotation
- **Nginx Access & Error Logs:**
  - Host path: `docker compose logs -f web`
  - Container path: `/var/log/nginx/access.log` and `/var/log/nginx/error.log`
- **PHP-FPM Error & Slow Request Logs:**
  - Host path: `docker compose logs -f app`
  - Container path: `/var/log/php-fpm.log` and `/var/log/php-fpm-slow.log`
  - Sparky application log: `app/logs/prod.log`
- **MariaDB Error Log:**
  - Host path: `docker compose logs -f db`
- **Redis Server Log:**
  - Host path: `docker compose logs -f redis`

---

## 3. Redis Memory Exhaustion Behavior & Mitigation

Sparky LMS relies on Redis for high-speed student session state and caching. Redis is configured with:
```conf
maxmemory 512mb
maxmemory-policy noeviction
```

### A. Technical Behavior under Memory Exhaustion
1. **The `noeviction` Policy:**
   - Under `noeviction`, when memory reaches 512MB, Redis will **refuse to evict any existing keys**, regardless of TTL or LRU/LFU state.
   - Every write or mutating command (`SET`, `SETEX`, `HSET`, `LPUSH`) will immediately fail with the error:
     `-OOM command not allowed when used memory > 'maxmemory'`
   - All read commands (`GET`, `MGET`, `EXISTS`, `TTL`, `PING`) continue to execute normally with microsecond latency.
2. **Impact on PHP Sessions:**
   - When Redis returns `-OOM`, PHP's Redis session handler (`session_write_close()`) fails to persist session modifications.
   - Learners already logged in will experience read access, but progress updates, exam answers, or login sessions will not persist.
3. **Why `noeviction` was Chosen:**
   - Eviction policies like `allkeys-lru` or `volatile-lru` would silently terminate active learner sessions and destroy in-progress assessment attempts during high traffic.
   - `noeviction` ensures data determinism and alerts operators immediately rather than failing silently.

### B. Operational Mitigations & Monitoring
- **Alerting Thresholds:**
  - **Warning (75% / 384MB):** Operators notified to review session TTLs and run garbage collection.
  - **Critical (90% / 460MB):** Automated scaling or emergency session purge of expired tokens.
- **Session TTL Setting:**
  All sessions have an automatic TTL of 86,400 seconds (24 hours). Expired keys are continuously purged by Redis active expiration threads.
- **Scaling Procedure:**
  To increase Redis memory dynamically without restarting the container:
  ```bash
  docker compose exec redis redis-cli -a "$REDIS_PASSWORD" CONFIG SET maxmemory 1024mb
  ```

---

## 4. Storage & Upload Limits Verification

Large multimedia uploads (course videos, lecture slide decks, SCORM packages) require strict parity between web edge and application runtimes.

| Layer | Configuration Directive | Value | File Location |
| :--- | :--- | :--- | :--- |
| **Nginx Edge** | `client_max_body_size` | `512M` | `docker/nginx.conf` |
| **PHP-FPM** | `upload_max_filesize` | `512M` | `Dockerfile` (`php.ini`) |
| **PHP-FPM** | `post_max_size` | `512M` | `Dockerfile` (`php.ini`) |
| **PHP-FPM** | `memory_limit` | `512M` | `Dockerfile` (`php.ini`) |
| **PHP-FPM** | `max_execution_time` | `300` | `Dockerfile` (`php.ini`) |

### Persistent Volume Isolation
Mutable user uploads and course assets are strictly isolated from the container rootfs:
- **`sparky_upload`**: Mounted to `/var/www/sparky-lms/app/upload`.
- **`sparky_courses`**: Mounted to `/var/www/sparky-lms/app/courses`.
- **Direct PHP execution disabled:** Nginx blocks all `.php`, `.phtml`, and script execution within `/app/upload` and `/app/courses`.

---

## 5. Release Rollback Standard Operating Procedure (SOP)

If a newly deployed release exhibits unexpected defects or fails smoke testing, follow this procedure to restore service in under 2 minutes.

```text
[ Trigger: Deployment Defect Detected ]
                   │
                   ▼
  1. Freeze Gateway Traffic (Optional Maintenance Notice)
                   │
                   ▼
  2. Revert Docker Compose Image Tags to Previous Release
                   │
                   ▼
  3. Restart Application & Web Containers (Zero Data Loss)
                   │
                   ▼
  4. (If Schema Modified) Restore Pre-Deployment Database Snapshot
                   │
                   ▼
  5. Verify Health Checks & Run Smoke Test Suite
```

### Fast Rollback Execution (< 2 Minutes)

1. **Revert to Previous Container Images:**
   Edit `.env` (or pass previous release tags):
   ```bash
   export RELEASE_TAG=v1.0.4-previous
   docker compose up -d --no-deps app web
   ```
2. **If Database Schema Migration was Applied:**
   Restore the pre-deployment database backup taken prior to upgrading:
   ```bash
   ./scripts/restore.sh /var/backups/sparky-lms/pre_deploy_snapshot.sql.gz sparky_lms
   ```
3. **Verify Restored Stack Health:**
   ```bash
   docker compose ps
   # Run automated acceptance verification:
   docker compose exec app php tests/run_test_suite.php
   ```
4. **Volume Preservation Guarantee:**
   Never use `docker compose down -v` during a rollback. Persistent named volumes (`mariadb_data`, `redis_data`, `sparky_upload`, `sparky_courses`) remain intact.
