# Data Dictionary

All data objects used in this project. Keep this updated as tables, views, and models are created.

## Tables

| Object Name (fully qualified) | Type  | Description | Owner | Key Columns | Notes |
|-------------------------------|-------|-------------|-------|-------------|-------|
| REACT_APP_DB.PUBLIC.SAMPLE_DATA | Table | Sample dataset for demonstrating the React app querying native Snowflake tables | REACT_APP_ADMIN | id (PK) | Template sample data, replace with real data |

## Views

| Object Name (fully qualified) | Type | Description | Source Tables | Notes |
|-------------------------------|------|-------------|---------------|-------|
| | | | | |

## Stage/File Objects

| Object Name | Type | Format | Location | Notes |
|-------------|-------|--------|----------|-------|
| REACT_APP_DB.PUBLIC.REACT_APP_STAGE | Stage | YAML | Internal | Holds SPCS service specification files |

## Image Repositories

| Object Name (fully qualified) | Description | Images | Notes |
|-------------------------------|-------------|--------|-------|
| REACT_APP_DB.PUBLIC.REACT_APP_REPO | Container image repository for SPCS | react-app-frontend, react-app-backend | Push via docker push to registry URL |

## Compute Pools

| Name | Instance Family | Min/Max Nodes | Auto-Suspend | Notes |
|------|----------------|---------------|--------------|-------|
| REACT_APP_POOL | CPU_X64_XS | 1 / 2 | 600s | Dedicated pool for React app service |

## Roles

| Role Name | Purpose | Granted To | Key Privileges |
|-----------|---------|------------|----------------|
| REACT_APP_ADMIN | Owns all objects, manages services | SYSADMIN | ALL on DB, CREATE SERVICE, MANAGE COMPUTE POOL |
| REACT_APP_DEVELOPER | Builds and deploys, CRUD on tables | REACT_APP_ADMIN | READ/WRITE on tables, READ on image repo, USAGE on compute pool |
| REACT_APP_VIEWER | Read-only access, can access service endpoint | REACT_APP_DEVELOPER | SELECT on tables, SERVICE ROLE endpoint usage |

## Column Reference

| Column Name | Data Type | Definition | Valid Values | Source |
|-------------|-----------|------------|--------------|--------|
| id | NUMBER | Auto-increment primary key | Positive integers | SAMPLE_DATA |
| name | VARCHAR(255) | Sample record name | Any string | SAMPLE_DATA |
| category | VARCHAR(100) | Sample category grouping | Any string | SAMPLE_DATA |
| value | FLOAT | Sample numeric value | Any number | SAMPLE_DATA |
| created_at | TIMESTAMP_NTZ | Record creation timestamp | Auto-populated | SAMPLE_DATA |
