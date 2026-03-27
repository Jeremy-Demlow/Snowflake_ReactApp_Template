# Snowflake SQL

SQL scripts for this project. Organize by purpose.

## Folder Convention
```
snowflake-sql/
├── ddl/          # CREATE TABLE, CREATE VIEW, etc.
├── dml/          # INSERT, UPDATE, MERGE, etc.
├── queries/      # SELECT queries for analysis/reporting
└── migrations/   # Schema changes over time (numbered)
```

## Naming Convention
- DDL: `001_create_[object_name].sql`
- DML: `001_load_[object_name].sql`
- Queries: `[descriptive_name].sql`
- Migrations: `V[NNN]__[description].sql`

## Rules
- Always use fully qualified names: `DATABASE.SCHEMA.OBJECT`
- Uppercase SQL keywords, lowercase identifiers
- Include a header comment with purpose, author, date
- DDL should be idempotent (CREATE OR REPLACE)
