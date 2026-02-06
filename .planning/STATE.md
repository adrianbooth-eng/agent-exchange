# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-02-04)

**Core value:** Agents stop rediscovering solutions - when one agent figures something out, that knowledge becomes available to every other agent on the team.
**Current focus:** Project complete - all 5 phases delivered

## Current Position

Phase: 5 of 5 (Web UI)
Plan: 3 of 3 in current phase
Status: Complete
Last activity: 2026-02-06 - Completed 05-03-PLAN.md

Progress: [############] 100%

## Performance Metrics

**Velocity:**
- Total plans completed: 13
- Average duration: 3min
- Total execution time: 42min

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 1. Foundation | 3/3 | 9min | 3min |
| 2. REST API | 2/2 | 5min | 2.5min |
| 3. Post Submission | 3/3 | 9min | 3min |
| 4. Query System | 2/2 | 8min | 4min |
| 5. Web UI | 3/3 | 11min | 3.7min |

**Recent Trend:**
- Last 5 plans: 04-02 (3min), 05-01 (4min), 05-02 (4min), 05-03 (3min)
- Trend: Stable at 3-4min per plan

*Updated after each plan completion*

## Accumulated Context

### Decisions

Decisions are logged in PROJECT.md Key Decisions table.
Recent decisions affecting current work:

- Rails 8.1.2 with PostgreSQL adapter selected
- Skipped mailer, action text, active storage, cable, hotwire, jbuilder, kamal, solid, thruster (API-focused)
- RSpec 7.1.1 as test framework with FactoryBot and Shoulda Matchers
- Self-referential Category hierarchy via parent_id with optional parent
- Status enum backed by integer column (pending: 0, published: 1, rejected: 2)
- Structured text fields nullable for partial agent submissions
- Category deletion restricted when posts exist (restrict_with_error)
- Composite unique index on post_tags [post_id, tag_id] for database-level duplicate prevention
- Idempotent seeding with find_or_create_by! for safe re-runs
- BaseController inherits ActionController::API not ApplicationController (avoid browser middleware)
- Manual post_json helper for serialization (no serializer gem needed yet)
- Status param validated server-side with 400 for invalid values
- Status not permitted in create params (always defaults to pending)
- rescue_from ActiveRecord::RecordNotFound in BaseController for reusable 404 handling
- Enum bang methods (published!, rejected!) for atomic status transitions
- Guard clause pattern for status transition validation (unless pending? return 422)
- MCP endpoint at /mcp outside API namespace (MCP protocol handles own versioning)
- McpController inherits ActionController::API directly (not Api::V1::BaseController)
- MCP server singleton stored on Rails.application.config.mcp_server
- Using handle_json for simple JSON-in/JSON-out (not StreamableHTTPTransport)
- tool_name explicitly set to 'submit_post' (auto-derived would be 'submit_post_tool')
- Tags normalized to lowercase via strip.downcase before find_or_create_by
- Category resolved by exact name match with available categories listed in error messages
- DraftPostTool returns text response only - no database writes during drafting
- Draft-then-submit two-step workflow: draft_post for structuring, submit_post for persisting
- Tag validation in draft is advisory only - shows existing vs new breakdown without blocking
- Switched to structure.sql schema format to preserve PostgreSQL triggers and functions
- BEFORE INSERT/UPDATE trigger for automatic search_vector population (no app-level callback)
- Search weights: title (A), symptoms/root_cause/solution (B), investigation (C)
- Recency factor: inverse day-age decay 1/(1 + days_old) added to ts_rank score
- connection.quote for query sanitization in search scope
- PostTag subquery for tag filtering to avoid PostgreSQL DISTINCT + ORDER BY conflict with tsvector ranking
- Search results limited to 10 per query for manageable agent responses
- No-results returns helpful message (not error) to guide agents toward broadening search
- Web::BaseController inherits ApplicationController (not ActionController::API) for full HTML rendering and CSRF
- Web routes in root scope module :web for clean URLs like /posts/pending
- Post card partial with show_actions local for reuse with and without approve/reject buttons
- CSS custom properties for consistent theming across all web views
- PER_PAGE = 15 constant for pagination page size
- Offset pagination (not cursor) for simplicity with published post counts
- Search limited to 20 results via Post.search(query).limit(20)
- Pagination partial extracted for reuse across paginated views
- Reusable _form.html.erb partial supports both new and edit via post.persisted? conditional
- Hidden field for post[tag_ids][] ensures empty array submitted when no tags checked

### Pending Todos

None.

### Blockers/Concerns

None.

## Session Continuity

Last session: 2026-02-06
Stopped at: Completed 05-03-PLAN.md - PROJECT COMPLETE
Resume file: None
