# Sparky LMS — PHP Support Lifecycle Policy & Compatibility Report

**Document Version:** 1.0.0  
**Effective Date:** November 2026  
**Primary Certified Production Target:** PHP 8.3 (`php:8.3-fpm-alpine`)  

---

## 1. Executive Summary

This document defines the official PHP support lifecycle for Sparky LMS, details the deprecation and removal of legacy runtimes, reviews the impending sunset of PHP 8.2, presents compatibility findings for PHP 8.4 and PHP 8.5, and outlines the migration roadmap.

| PHP Version | Support Status | Active Support End | Security Support End | Sparky LMS Status |
| :--- | :--- | :--- | :--- | :--- |
| **PHP 8.1** | **End of Life (EOL)** | November 25, 2023 | December 31, 2024 | **Removed** from production targets |
| **PHP 8.2** | **Security Fixes Only** | December 31, 2024 | December 31, 2026 | **Deprecated**; transition target only |
| **PHP 8.3** | **Active Support** | December 31, 2025 | December 31, 2027 | **Primary Production Standard** |
| **PHP 8.4** | **Active Support** | December 31, 2026 | December 31, 2028 | **Compatibility Tested / Experimental** |
| **PHP 8.5** | **Pre-release (Nightly)** | Late 2027 (Expected) | Late 2029 (Expected) | **Preview / Future Target** |

---

## 2. Removal of PHP 8.1

### Rationale
- PHP 8.1 reached official End-of-Life (EOL) from the PHP Foundation on December 31, 2024.
- Running enterprise LMS software on an unpatched PHP runtime introduces critical vulnerabilities (CVEs), unmaintained OpenSSL bindings, and incompatibilities with modern PECL libraries (e.g. Redis 6.0+).
- In accordance with enterprise deployment standards, PHP 8.1 has been **formally removed** from:
  1. `composer.json` (`"require": { "php": "^8.2 || ^8.3" }`).
  2. `composer.lock` platform constraints.
  3. `tests/run_test_suite.php` minimum runtime contract (`version_compare(PHP_VERSION, '8.2.0', '>=')`).
  4. Production Docker images (which standardize on Alpine with PHP 8.3).

---

## 3. Review of PHP 8.2 Support (Sunset: December 2026)

### Analysis
- PHP 8.2 entered security-only maintenance mode at the end of 2024.
- Official security support will permanently terminate on **December 31, 2026**.
- While Sparky LMS retains syntactic and functional compatibility with PHP 8.2 for organizations currently operating Debian 12 (Bookworm) default packages, **new production installations should exclusively deploy PHP 8.3**.
- **Action Plan:**
  - Retain PHP 8.2 compatibility in `composer.json` and verification matrices through Q3 2026.
  - Issue formal deprecation notices in release logs.
  - Terminate PHP 8.2 support in Sparky LMS upon PHP 8.2 reaching upstream EOL in December 2026.

---

## 4. Production Standard: PHP 8.3

### Architecture Details
- **Docker Base Image:** `php:8.3-fpm-alpine` (pinned in `Dockerfile`).
- **Compiler Optimizations:** Built with Zend OPcache, JIT compilation support, and high-performance extensions:
  - `pdo_mysql`, `mysqli` (database drivers).
  - `redis` PECL (in-memory sessions and caching).
  - `gd`, `intl`, `zip`, `mbstring`, `xml`, `fileinfo`, `bcmath`, `soap`.
- **Memory & Upload Limits:**
  - `memory_limit = 512M`
  - `upload_max_filesize = 512M`
  - `post_max_size = 512M`
  - `max_execution_time = 300`

---

## 5. PHP 8.4 & PHP 8.5 Compatibility Audit

### PHP 8.4 Findings
1. **Implicitly Nullable Parameter Types (RFC Deprecation):**
   - In PHP 8.4, declarations like `function example(Type $var = null)` emit `E_DEPRECATED: Implicitly marking parameter $var as nullable is deprecated, the explicit nullable type must be used instead (?Type $var = null)`.
   - Chamilo 1.11 legacy vendor components (specifically older Doctrine DBAL 2.x and Symfony 3.4/4.x components) use implicit nullability across various internal signatures.
   - Under standard `error_reporting = E_ALL & ~E_DEPRECATED`, Sparky LMS core execution runs cleanly on PHP 8.4.
2. **Standard Library Additions:**
   - New array inspection functions (`array_find`, `array_all`, `array_any`) and multi-byte trim methods do not conflict with Sparky LMS namespaces or API helpers.
3. **PECL Redis Compatibility:**
   - Redis extension version `6.1.0+` compiles and functions properly under PHP 8.4.

### PHP 8.5 Preview
- PHP 8.5 is currently under active development in the PHP Git repository (alpha nightly builds).
- Dependency verification indicates that Chamilo 2.0 / Next-gen Sparky LTS will require upstream vendor package modernization (upgrading to Symfony 6/7 and Doctrine 3.x) to achieve native zero-deprecation compliance on PHP 8.5+.

---

## 6. Migration Recommendations for System Administrators

1. **Docker Deployments:**
   No administrator intervention is needed; the official `docker-compose.yml` and `Dockerfile` automatically build against the certified `php:8.3-fpm-alpine` base image.
2. **Bare-Metal / Virtual Machine Deployments:**
   - On Ubuntu 22.04 / 24.04: Use `ppa:ondrej/php` to install `php8.3-fpm`, `php8.3-mysql`, `php8.3-redis`, `php8.3-gd`, `php8.3-intl`, `php8.3-zip`.
   - On Debian 12: Use Sury repository (`deb.sury.org`) to install PHP 8.3.
