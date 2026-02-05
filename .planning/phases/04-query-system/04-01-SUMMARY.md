---
phase: 04-query-system
plan: 01
subsystem: database
tags: [postgresql, tsvector, full-text-search, gin-index, trigger]

# Dependency graph
requires:
  - phase: 01-foundation
    provides: Post model with structured text fields and status enum
provides:
  - tsvector column with GIN index on posts table
  - PostgreSQL trigger for auto-updating search_vector on INSERT/UPDATE
  - Post.search(query) scope with weighted full-text search and recency ranking
  - structure.sql schema format for PostgreSQL-specific features
affects: [04-query-system plan 02 (MCP query tool)]

# Tech tracking
tech-stack:
  added: []
  patterns: [postgresql-tsvector, gin-index, trigger-based-search-vector, structure-sql-schema]

key-files:
  created:
    - db/migrate/20260205221951_add_search_vector_to_posts.rb
    - db/structure.sql
  modified:
    - app/models/post.rb
    - spec/models/post_spec.rb
    - config/application.rb

key-decisions:
  - "Switched schema format from schema.rb to structure.sql to preserve PostgreSQL triggers and functions"
  - "Used BEFORE INSERT/UPDATE trigger for automatic search_vector population (no application-level callback needed)"
  - "Weighted search: title (A), symptoms/root_cause/solution (B), investigation (C)"
  - "Recency factor uses inverse day-age decay: 1/(1 + days_old)"
  - "Used connection.quote for query sanitization in scope to avoid bind variable complexity"

patterns-established:
  - "PostgreSQL trigger pattern: create function + trigger in migration, drop in reverse order"
  - "Full-text search scope pattern: plainto_tsquery + @@ operator + ts_rank ordering"
  - "structure.sql schema format for all future migrations"

# Metrics
duration: 5min
completed: 2026-02-05
---

# Phase 4 Plan 1: Full-Text Search Summary

**PostgreSQL tsvector full-text search on posts with weighted fields (title A, symptoms/root_cause/solution B, investigation C), GIN index, auto-update trigger, and recency-weighted ranking scope**

## Performance

- **Duration:** 5 min
- **Started:** 2026-02-05T22:19:39Z
- **Completed:** 2026-02-05T22:24:45Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments
- PostgreSQL tsvector column with GIN index on posts table for fast full-text lookups
- Auto-update trigger keeps search_vector in sync on INSERT and UPDATE of text fields
- Post.search(query) scope returns published posts ranked by relevance + recency
- 10 new search specs covering field matching, status filtering, weight ranking, recency, and edge cases
- Switched to structure.sql to properly preserve PostgreSQL triggers and functions

## Task Commits

Each task was committed atomically:

1. **Task 1: Add tsvector column, GIN index, and auto-update trigger** - `3050e01` (feat)
2. **Task 2 RED: Add failing specs for Post.search** - `26a4aab` (test)
3. **Task 2 GREEN: Implement Post.search scope** - `b817080` (feat)

## Files Created/Modified
- `db/migrate/20260205221951_add_search_vector_to_posts.rb` - Migration adding tsvector column, GIN index, trigger function, and trigger
- `db/structure.sql` - SQL schema dump preserving PostgreSQL triggers/functions
- `app/models/post.rb` - Post.search scope with plainto_tsquery, weighted ts_rank, and recency factor
- `spec/models/post_spec.rb` - 10 new search specs (22 total)
- `config/application.rb` - Schema format switched to :sql

## Decisions Made
- Switched from schema.rb to structure.sql because schema.rb cannot capture PostgreSQL triggers, functions, or custom tsvector types - required for test database to have the trigger
- Used BEFORE INSERT/UPDATE trigger rather than ActiveRecord callback for search_vector updates - more reliable, works even for raw SQL updates
- Weighted title as A, symptoms/root_cause/solution as B, investigation as C - title matches are most relevant for agents searching
- Recency factor decays by day: `1/(1 + days_since_creation)` added to ts_rank score - newer knowledge prioritized while still returning relevant older posts
- Used `connection.quote` for query parameter sanitization instead of bind variables to avoid complexity with multiple tsquery references in WHERE and ORDER BY clauses

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Switched to structure.sql schema format**
- **Found during:** Task 2 (GREEN phase)
- **Issue:** PostgreSQL trigger from migration not present in test database because schema.rb doesn't capture triggers/functions. FactoryBot-created posts had nil search_vector, causing all search specs to fail.
- **Fix:** Added `config.active_record.schema_format = :sql` to application.rb, generated structure.sql from development database, recreated test database from structure.sql
- **Files modified:** config/application.rb, db/structure.sql
- **Verification:** Trigger confirmed present on test DB, all 83 specs pass
- **Committed in:** b817080 (Task 2 GREEN commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Essential fix for test infrastructure. Without structure.sql, the PostgreSQL trigger would not be available in test environments, making all search specs fail.

## Issues Encountered
- Test database trigger missing: After running migrations on test DB, the trigger was not present. Root cause was that Rails uses schema:load (from schema.rb) when creating a fresh test database, and schema.rb cannot represent triggers. Resolved by switching to structure.sql format.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Post.search(query) scope ready for the MCP query tool (Plan 02) to consume
- All 83 specs passing with 0 failures
- structure.sql format established for future PostgreSQL-specific migrations

---
*Phase: 04-query-system*
*Completed: 2026-02-05*
