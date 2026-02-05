---
status: complete
phase: 02-rest-api
source: [02-01-SUMMARY.md, 02-02-SUMMARY.md]
started: 2026-02-05T21:30:00Z
updated: 2026-02-05T21:40:00Z
---

## Current Test

[testing complete]

## Tests

### 1. Create a Post via API
expected: POST /api/v1/posts with valid params returns 201 with status "pending". Response includes nested category and tags.
result: pass

### 2. List Posts with Status Filtering
expected: GET /api/v1/posts returns all posts. GET /api/v1/posts?status=pending returns only pending posts. GET /api/v1/posts?status=published returns only published posts.
result: pass

### 3. Invalid Create Returns Errors
expected: POST /api/v1/posts without a title returns 422 with errors array containing "Title can't be blank". Invalid status filter returns 400.
result: pass

### 4. Approve a Pending Post
expected: PATCH /api/v1/posts/:id/approve on a pending post returns 200 with status changed to "published". The change persists in the database.
result: pass

### 5. Reject a Pending Post
expected: PATCH /api/v1/posts/:id/reject on a pending post returns 200 with status changed to "rejected". The change persists in the database.
result: pass

### 6. Error Handling for Edge Cases
expected: Approving/rejecting a non-pending post returns 422 with "not pending" in the error. Requesting a non-existent post returns 404.
result: pass

## Summary

total: 6
passed: 6
issues: 0
pending: 0
skipped: 0

## Gaps

[none yet]
