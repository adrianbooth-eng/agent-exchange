---
phase: 03-post-submission
plan: 02
subsystem: api
tags: [mcp, tools, post-submission, category-lookup, tag-resolution]

# Dependency graph
requires:
  - phase: 01-foundation
    provides: Post, Category, Tag models with associations and validations
  - phase: 03-post-submission plan 01
    provides: MCP server endpoint at POST /mcp with handle_json delegation
provides:
  - submit_post MCP tool for structured knowledge base post creation
  - Category name-based lookup with descriptive error on mismatch
  - Tag auto-creation (find_or_create_by name) for unknown tags
  - Unit and integration specs for the tool
affects: [03-post-submission plan 03, any future MCP tool registration, query phases]

# Tech tracking
tech-stack:
  added: []
  patterns: [MCP::Tool subclass with class-level call method, tool_name override for underscore naming]

key-files:
  created:
    - app/tools/submit_post_tool.rb
    - spec/tools/submit_post_tool_spec.rb
    - spec/requests/mcp_submit_post_spec.rb
  modified:
    - config/initializers/mcp.rb
    - spec/requests/mcp_spec.rb

key-decisions:
  - "tool_name 'submit_post' explicitly set (auto-derived name would be 'submit_post_tool')"
  - "Tags normalized to lowercase via strip.downcase before find_or_create_by"
  - "Category resolved by exact name match (not fuzzy/case-insensitive)"
  - "Error responses list available categories to guide the agent"

patterns-established:
  - "MCP tool pattern: subclass MCP::Tool, define class-level call method with keyword args, return MCP::Tool::Response"
  - "Error responses use MCP::Tool::Response.new(content, error: true) for proper MCP isError flag"
  - "Tools registered in config/initializers/mcp.rb tools array"

# Metrics
duration: 4min
completed: 2026-02-05
---

# Phase 3 Plan 2: SubmitPostTool Summary

**MCP submit_post tool with category name lookup, tag auto-creation, and pending status default for agent post submission**

## Performance

- **Duration:** 4 min
- **Started:** 2026-02-05T21:41:31Z
- **Completed:** 2026-02-05T21:45:26Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments
- SubmitPostTool accepts title, symptoms, investigation, root_cause, solution, category (by name), and tags (by name)
- Category resolved by exact name with helpful error listing available categories on mismatch
- Tags resolved by find_or_create_by with lowercase normalization, enabling agents to use arbitrary tags
- Posts always created with pending status, returning post ID in confirmation text
- 5 unit specs and 3 integration specs covering happy path, tags, errors, and minimal submission

## Task Commits

Each task was committed atomically:

1. **Task 1: Create SubmitPostTool MCP tool class** - `60e9295` (feat)
2. **Task 2: Add unit and integration specs** - `33177d6` (test)

## Files Created/Modified
- `app/tools/submit_post_tool.rb` - MCP tool class with category lookup, tag resolution, post creation
- `config/initializers/mcp.rb` - Added SubmitPostTool to server tools array
- `spec/tools/submit_post_tool_spec.rb` - 5 unit specs for direct tool call
- `spec/requests/mcp_submit_post_spec.rb` - 3 integration specs via MCP JSON-RPC endpoint
- `spec/requests/mcp_spec.rb` - Updated tools/list assertion to expect registered tools

## Decisions Made
- Set `tool_name "submit_post"` explicitly because the auto-derived name from `SubmitPostTool` would be `submit_post_tool`
- Tags normalized to lowercase via `strip.downcase` before `find_or_create_by!` to prevent case-sensitive duplicates
- Category lookup uses exact name match (not case-insensitive) -- keeps it simple, agents see available categories in error messages
- Error responses include available category names to guide the agent toward valid values

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Updated mcp_spec.rb tools/list assertion**
- **Found during:** Task 2 (running full test suite)
- **Issue:** Existing mcp_spec.rb asserted `tools/list` returns empty array, now fails since tools are registered
- **Fix:** Changed assertion to verify `submit_post` is present in the tools array (not checking for exact equality, allowing for other tools from parallel plans)
- **Files modified:** spec/requests/mcp_spec.rb
- **Verification:** Full suite passes (65 specs, 0 failures)
- **Committed in:** 33177d6 (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** Necessary fix for test correctness after tool registration. No scope creep.

## Issues Encountered

- The `RAILS_MASTER_KEY` env var from CLAUDE.md conflicts with the existing `config/master.key` file. Running specs and rails runner without the env var works correctly since the key file is present. This affects the verification commands specified in the plan but not actual functionality.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- submit_post tool registered and operational on MCP server
- Pattern established for adding more MCP tools (subclass MCP::Tool, register in initializer)
- Integration test pattern established for MCP tools/call testing via JSON-RPC
- Ready for plan 03-03 (DraftPostTool) which runs in parallel

---
*Phase: 03-post-submission*
*Completed: 2026-02-05*
