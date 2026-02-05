---
phase: 02-rest-api
plan: 01
subsystem: api
tags: [rails, rest, json-api, actioncontroller-api, strong-params]

# Dependency graph
requires:
  - phase: 01-foundation
    provides: Post, Category, Tag models with associations and validations
provides:
  - Api::V1::BaseController with JSON-only API foundation
  - PostsController with create (201/422) and index (with status filtering)
  - Namespaced routes under /api/v1/
  - Request specs covering all success and error paths
affects: [02-rest-api, 03-post-submission, 05-web-ui]

# Tech tracking
tech-stack:
  added: []
  patterns: [ActionController::API inheritance, namespaced API controllers, strong params, manual JSON serialization]

key-files:
  created:
    - app/controllers/api/v1/base_controller.rb
    - app/controllers/api/v1/posts_controller.rb
    - spec/requests/api/v1/posts_spec.rb
  modified:
    - config/routes.rb

key-decisions:
  - "BaseController inherits ActionController::API not ApplicationController (avoid browser middleware)"
  - "Manual post_json helper for serialization (no jbuilder/serializer gem needed yet)"
  - "Status param validated server-side with 400 for invalid values"
  - "Status not permitted in create params (always defaults to pending)"

patterns-established:
  - "API namespace: Api::V1::BaseController < ActionController::API for all API controllers"
  - "Error responses: render_errors(model) returns { errors: [...] } with 422"
  - "JSON structure: { posts: [...] } for collections, { post: {...} } for singles"
  - "Nested associations: category and tags included inline in post JSON"

# Metrics
duration: 3min
completed: 2026-02-05
---

# Phase 2 Plan 1: Posts API Create and Index Summary

**API v1 namespace with PostsController supporting post creation (pending default) and index with status filtering**

## Performance

- **Duration:** 3 min
- **Started:** 2026-02-05T21:02:26Z
- **Completed:** 2026-02-05T21:04:59Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments
- Established JSON-only API base controller inheriting from ActionController::API
- PostsController create action with strong params, pending-by-default status, and 201/422 responses
- PostsController index action with optional status filtering and 400 for invalid status values
- 14 request specs covering all success and error paths with 0 failures

## Task Commits

Each task was committed atomically:

1. **Task 1: Create API v1 namespace with base controller and routes** - `55eaed0` (feat)
2. **Task 2: Implement PostsController create and index with request specs** - `9dbe5fb` (feat)

## Files Created/Modified
- `app/controllers/api/v1/base_controller.rb` - JSON-only API base controller with render_errors helper
- `app/controllers/api/v1/posts_controller.rb` - Posts create and index actions with status filtering
- `config/routes.rb` - API v1 namespaced routes for posts index and create
- `spec/requests/api/v1/posts_spec.rb` - 14 request specs for create/index endpoints

## Decisions Made
- BaseController inherits from ActionController::API (not ApplicationController) to avoid browser-specific middleware (allow_browser, stale_when_importmap_changes) that would interfere with JSON API requests
- Manual post_json serialization helper rather than introducing a serializer gem (keeps it simple for current scope)
- Invalid status filter returns 400 Bad Request with descriptive error message rather than silently returning all posts
- Status param excluded from strong params on create to enforce pending-only creation

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- API foundation ready for 02-02 (approve/reject actions)
- BaseController pattern established for all future API controllers
- Request spec patterns established for future endpoint testing
- Full test suite passes (43 examples, 0 failures)

---
*Phase: 02-rest-api*
*Completed: 2026-02-05*
