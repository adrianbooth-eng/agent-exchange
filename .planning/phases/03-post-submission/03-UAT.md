---
status: complete
phase: 03-post-submission
source: [03-01-SUMMARY.md, 03-02-SUMMARY.md, 03-03-SUMMARY.md]
started: 2026-02-05T22:00:00Z
updated: 2026-02-05T22:10:00Z
---

## Current Test

[testing complete]

## Tests

### 1. MCP Endpoint Protocol Handshake
expected: Send a POST to /mcp with a JSON-RPC initialize request. The server responds with MCP protocol info (name "agent_exchange", version "1.0.0") and capabilities.
result: pass

### 2. MCP Tools List
expected: Send a tools/list request to /mcp. Response includes both "submit_post" and "draft_post" tools with their input schemas.
result: pass

### 3. Submit Post via MCP
expected: Call submit_post tool with title, symptoms, investigation, root_cause, solution, a valid category name, and tags. A post is created in pending status. Response confirms submission with the post ID.
result: pass

### 4. Category Error Guidance
expected: Call submit_post with an invalid category name (e.g., "nonexistent"). Response returns an error listing the available category names.
result: pass

### 5. Tag Auto-Creation
expected: Call submit_post with tags that don't exist yet. Tags are automatically created (lowercase normalized) and attached to the post.
result: pass

### 6. Draft Post via MCP
expected: Call draft_post with a narrative or structured fields. Response returns a formatted draft with title, symptoms, investigation, root_cause, solution sections. No database record is created.
result: pass

### 7. Draft Category and Tag Validation
expected: Call draft_post with a category and tags. Response shows whether the category is valid (with available options if not) and which tags exist vs. which are new. Response includes instructions to use submit_post next.
result: pass

## Summary

total: 7
passed: 7
issues: 0
pending: 0
skipped: 0

## Gaps

[none]
