---
phase: 03-post-submission
plan: 03
subsystem: api
tags: [mcp, draft-post, knowledge-base, json-rpc]

# Dependency graph
requires:
  - phase: 03-post-submission
    provides: MCP server endpoint and SubmitPostTool pattern
provides:
  - DraftPostTool MCP tool for auto-drafting structured posts from agent narratives
  - Category validation and tag status reporting in draft responses
  - Unit and integration specs for draft_post tool
affects: [any phase extending MCP tools, agent workflow documentation]

# Tech tracking
tech-stack:
  added: []
  patterns: [draft-then-submit two-step tool workflow, narrative-to-structured-post extraction]

key-files:
  created:
    - app/tools/draft_post_tool.rb
    - spec/tools/draft_post_tool_spec.rb
    - spec/requests/mcp_draft_post_spec.rb
  modified:
    - config/initializers/mcp.rb

key-decisions:
  - "DraftPostTool returns text response only - no database writes during drafting"
  - "Extract_section uses full narrative as fallback for all sections (simple approach, agent refines in review)"
  - "Tag validation is advisory only - shows existing vs new breakdown without blocking"

patterns-established:
  - "Draft-then-submit workflow: draft_post for structuring, submit_post for persisting"
  - "Tool response includes next-step instructions guiding agent to submit_post"

# Metrics
duration: 3min
completed: 2026-02-05
---

# Phase 3 Plan 3: Draft Post Tool Summary

**MCP draft_post tool accepting free-form narratives and returning structured knowledge base drafts with category/tag validation**

## Performance

- **Duration:** 3 min
- **Started:** 2026-02-05T21:42:18Z
- **Completed:** 2026-02-05T21:45:55Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments
- DraftPostTool accepts narrative or structured fields and returns formatted draft without creating database records
- Category validation reports valid/invalid with available options listed
- Tag status shows existing vs new breakdown for suggested tags
- 8 specs (6 unit + 2 integration) all passing, full suite 73/73 green

## Task Commits

Each task was committed atomically:

1. **Task 1: Create DraftPostTool MCP tool class** - `c3e0b9e` (feat)
2. **Task 2: Add specs for DraftPostTool** - `02230ef` (test)

## Files Created/Modified
- `app/tools/draft_post_tool.rb` - MCP tool for auto-drafting structured posts from agent narratives
- `config/initializers/mcp.rb` - Registered DraftPostTool alongside SubmitPostTool (coordinated with 03-02)
- `spec/tools/draft_post_tool_spec.rb` - 6 unit specs covering full draft, minimal, narrative, invalid category, no db writes, submit instructions
- `spec/requests/mcp_draft_post_spec.rb` - 2 integration specs for MCP tools/call draft_post endpoint

## Decisions Made
- DraftPostTool does zero database writes -- strictly returns text. This keeps drafting side-effect-free so agents can iterate.
- extract_section uses the full narrative for all missing sections as a simple fallback. The agent is expected to refine during review before calling submit_post.
- Tag validation is advisory: shows which tags exist and which would be new, but does not block or error. The actual creation happens in submit_post.
- Coordinated with parallel plan 03-02: initializer already had both tools registered by 03-02, so 03-03 only needed to create the tool class file.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed not_change matcher syntax in specs**
- **Found during:** Task 2 (Add specs for DraftPostTool)
- **Issue:** Used `not_change` which is not a valid RSpec matcher; correct form is `change(...).by(0)`
- **Fix:** Changed `.to not_change(Post, :count).and not_change(Tag, :count)` to `.to change(Post, :count).by(0).and change(Tag, :count).by(0)`
- **Files modified:** spec/tools/draft_post_tool_spec.rb
- **Verification:** All 8 specs pass
- **Committed in:** 02230ef (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** Minor test syntax fix. No scope creep.

## Issues Encountered
- Parallel execution with 03-02: The initializer was already updated by 03-02 with both SubmitPostTool and DraftPostTool in the tools array, so no initializer change was needed from this plan. This was handled cleanly per the parallel coordination instructions.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Both MCP tools (submit_post and draft_post) are registered and functional
- Agents can draft posts, review them, then submit via the two-step workflow
- Full test suite passing with 73 specs

---
*Phase: 03-post-submission*
*Completed: 2026-02-05*
