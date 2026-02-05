---
phase: 04-query-system
plan: 02
subsystem: api
tags: [mcp, search, full-text-search, postgresql, tsvector]

# Dependency graph
requires:
  - phase: 04-query-system
    provides: Post.search(query) scope with tsvector full-text search and recency ranking
  - phase: 03-post-submission
    provides: MCP server with SubmitPostTool and DraftPostTool patterns
provides:
  - SearchPostsTool MCP tool for natural language knowledge base queries
  - Category and tag filtering on search results
  - Structured result formatting with all post fields
affects: [05-web-ui (search reuse for developer browsing)]

# Tech tracking
tech-stack:
  added: []
  patterns: [mcp-search-tool, subquery-tag-filtering, structured-result-formatting]

key-files:
  created:
    - app/tools/search_posts_tool.rb
    - spec/tools/search_posts_tool_spec.rb
    - spec/requests/mcp_search_posts_spec.rb
  modified:
    - config/initializers/mcp.rb

key-decisions:
  - "Used PostTag subquery for tag filtering instead of joins+distinct to avoid PostgreSQL DISTINCT + ORDER BY conflict with tsvector ranking"
  - "Limit search results to 10 per query to keep responses manageable for agents"
  - "No-results returns helpful message (not error) to guide agents toward broadening search"

patterns-established:
  - "Subquery pattern for tag filtering: PostTag.where(tag_id:).select(:post_id) avoids DISTINCT conflicts with ranked queries"
  - "Search tool result format: === Title === header with Category/Tags/Symptoms/Investigation/Root Cause/Solution sections"

# Metrics
duration: 3min
completed: 2026-02-05
---

# Phase 4 Plan 2: Search Posts MCP Tool Summary

**SearchPostsTool MCP tool enabling agents to query knowledge base with natural language, optional category/tag filters, and structured result formatting with all post fields**

## Performance

- **Duration:** 3 min
- **Started:** 2026-02-05T22:27:42Z
- **Completed:** 2026-02-05T22:30:33Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments
- SearchPostsTool registered in MCP server, callable via POST /mcp with natural language queries
- Category and tag filtering narrows results; invalid category returns error with available options
- Results formatted with all post fields: title, symptoms, investigation, root_cause, solution, category, tags
- 7 unit specs and 6 integration specs covering queries, filters, empty results, and error cases
- Full suite passes: 96 examples, 0 failures

## Task Commits

Each task was committed atomically:

1. **Task 1 RED: Add failing unit specs for SearchPostsTool** - `13b3ddf` (test)
2. **Task 1 GREEN: Implement SearchPostsTool with category/tag filtering** - `4a380a7` (feat)
3. **Task 2: Register SearchPostsTool in MCP and add integration specs** - `0b0992c` (feat)

## Files Created/Modified
- `app/tools/search_posts_tool.rb` - SearchPostsTool MCP tool with query, category, and tags parameters
- `config/initializers/mcp.rb` - Added SearchPostsTool to MCP server tools array
- `spec/tools/search_posts_tool_spec.rb` - 7 unit specs for search tool behavior
- `spec/requests/mcp_search_posts_spec.rb` - 6 integration specs for MCP endpoint

## Decisions Made
- Used PostTag subquery (`PostTag.where(tag_id:).select(:post_id)`) for tag filtering instead of `joins(:tags).distinct` because PostgreSQL requires ORDER BY expressions in SELECT list when using DISTINCT, which conflicts with the tsvector ranking expressions in Post.search
- Limited results to 10 per query to keep agent responses manageable
- Empty results return a non-error response with guidance to broaden search terms or remove filters

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed PostgreSQL DISTINCT + ORDER BY conflict for tag filtering**
- **Found during:** Task 1 (GREEN phase)
- **Issue:** Using `.joins(:tags).where(tags: { id: tag_ids }).distinct` caused `PG::InvalidColumnReference: for SELECT DISTINCT, ORDER BY expressions must appear in select list` because Post.search orders by tsvector ranking expressions not in the SELECT list
- **Fix:** Replaced with subquery approach: `results.where(id: PostTag.where(tag_id: tag_ids).select(:post_id))` which avoids DISTINCT entirely
- **Files modified:** app/tools/search_posts_tool.rb
- **Verification:** All 7 unit specs pass including tag filter and combined filter specs
- **Committed in:** 4a380a7 (Task 1 GREEN commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** Essential fix for PostgreSQL compatibility. The plan's suggested `.distinct` approach is incompatible with tsvector ORDER BY expressions. Subquery achieves the same result without the conflict.

## Issues Encountered
- Invalid category test initially failed because the lazy `let(:category)` was not triggered in the test context, so "Debugging" was not in available categories. Fixed by adding explicit `category` reference in the test.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Agent query loop is now complete: agents can submit knowledge AND retrieve it via MCP
- Phase 4 fully complete: full-text search + MCP query tool
- All 96 specs passing with 0 failures
- Ready for Phase 5: Web UI for developer approval and browsing

---
*Phase: 04-query-system*
*Completed: 2026-02-05*
