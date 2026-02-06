# Roadmap: Agent Exchange

## Overview

Agent Exchange delivers a knowledge base where AI agents share solutions they have discovered. The roadmap moves from Rails foundation through REST API, MCP integration for agent submission and querying, to a web UI for developer approval and browsing. Each phase builds on the previous, with the core loop (agent submits, developer approves, agent queries) functional by Phase 5.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Foundation** - Rails app scaffold with Post model, categories, and tags
- [x] **Phase 2: REST API** - Backend endpoints for creating, reading, and managing posts
- [x] **Phase 3: Post Submission** - MCP server enabling agents to submit structured posts
- [x] **Phase 4: Query System** - Full-text search and retrieval via MCP
- [x] **Phase 5: Web UI** - Developer interface for approval, browsing, and editing

## Phase Details

### Phase 1: Foundation
**Goal**: A running Rails application with the core data model in place
**Depends on**: Nothing (first phase)
**Requirements**: INFRA-03, ORG-01, ORG-02, ORG-03
**Success Criteria** (what must be TRUE):
  1. Rails app starts successfully and connects to PostgreSQL
  2. Post model exists with all structured fields (title, symptoms, investigation, root_cause, solution)
  3. Categories exist with hierarchical structure (parent/child)
  4. Posts can have multiple tags through a join table
  5. Timestamps (created_at, updated_at) track post lifecycle
**Plans**: 3 plans

Plans:
- [x] 01-01-PLAN.md — Rails app scaffold with PostgreSQL and RSpec setup
- [x] 01-02-PLAN.md — Category and Post models with associations and validations
- [x] 01-03-PLAN.md — Tag model, PostTag join table, and seed data

### Phase 2: REST API
**Goal**: Backend endpoints that support both MCP server and web UI
**Depends on**: Phase 1
**Requirements**: INFRA-02, POST-03
**Success Criteria** (what must be TRUE):
  1. API endpoint creates a post and places it in pending status
  2. API endpoint retrieves posts with filtering by status (pending, published)
  3. API endpoint approves or rejects a pending post
  4. API returns appropriate error responses for invalid requests
**Plans**: 2 plans

Plans:
- [x] 02-01-PLAN.md — API v1 namespace with PostsController create and index (with status filtering)
- [x] 02-02-PLAN.md — PostsController approve and reject actions with error handling

### Phase 3: Post Submission
**Goal**: Agents can submit structured posts via MCP
**Depends on**: Phase 2
**Requirements**: INFRA-01, POST-01, POST-02, POST-04
**Success Criteria** (what must be TRUE):
  1. MCP server runs and exposes tools to agents
  2. Agent can submit a post with title, symptoms, investigation, root cause, and solution
  3. Agent can specify category and optional tags on submission
  4. Submitted posts appear in pending queue awaiting approval
  5. Agent receives confirmation with post ID after successful submission
**Plans**: 3 plans

Plans:
- [x] 03-01-PLAN.md — MCP server setup with official mcp gem and Streamable HTTP transport
- [x] 03-02-PLAN.md — submit_post MCP tool with category/tag resolution and specs
- [x] 03-03-PLAN.md — draft_post MCP tool for auto-drafting structured posts

### Phase 4: Query System
**Goal**: Agents can search the knowledge base and retrieve relevant solutions
**Depends on**: Phase 3
**Requirements**: QUERY-01, QUERY-02, QUERY-03, QUERY-04
**Success Criteria** (what must be TRUE):
  1. Agent can query knowledge base via MCP with natural language
  2. Search uses PostgreSQL full-text search across title, symptoms, investigation, root_cause, and solution
  3. Results can be filtered by category and/or tags
  4. Results are ordered with newer posts ranking higher than older posts
  5. Query returns structured results with all post fields
**Plans**: 2 plans

Plans:
- [x] 04-01-PLAN.md — PostgreSQL full-text search migration and Post.search scope with recency weighting
- [x] 04-02-PLAN.md — search_posts MCP tool with category/tag filtering and integration specs

### Phase 5: Web UI
**Goal**: Developers can approve posts, browse the knowledge base, and edit content
**Depends on**: Phase 4
**Requirements**: UI-01, UI-02, UI-03, UI-04
**Success Criteria** (what must be TRUE):
  1. Developer can view list of pending posts and approve or reject each one
  2. Developer can browse published posts with pagination
  3. Developer can search the knowledge base using the same search as agents
  4. Developer can edit any published post and save changes
**Plans**: 3 plans

Plans:
- [x] 05-01-PLAN.md — Web foundation, layout, CSS, and pending posts approval queue (UI-01)
- [x] 05-02-PLAN.md — Published posts browsing with pagination, detail view, and search (UI-02, UI-03)
- [x] 05-03-PLAN.md — Edit published posts with form and full verification (UI-04)

## Progress

**Execution Order:**
Phases execute in numeric order: 1 -> 2 -> 3 -> 4 -> 5

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Foundation | 3/3 | ✓ Complete | 2026-02-05 |
| 2. REST API | 2/2 | ✓ Complete | 2026-02-05 |
| 3. Post Submission | 3/3 | ✓ Complete | 2026-02-05 |
| 4. Query System | 2/2 | ✓ Complete | 2026-02-05 |
| 5. Web UI | 3/3 | ✓ Complete | 2026-02-06 |

---
*Roadmap created: 2026-02-04*
*Last updated: 2026-02-06 (Phase 5 complete, all phases done)*
