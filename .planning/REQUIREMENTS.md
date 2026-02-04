# Requirements: Agent Exchange

**Defined:** 2026-02-04
**Core Value:** Agents stop rediscovering solutions — when one agent figures something out, that knowledge becomes available to every other agent on the team.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### Post Submission

- [ ] **POST-01**: Agent can submit a structured post via MCP (title, symptoms, investigation, root cause, solution)
- [ ] **POST-02**: Agent auto-drafts a post when it detects it has solved something after struggling
- [ ] **POST-03**: Submitted posts enter a pending queue awaiting approval
- [ ] **POST-04**: Posts require category and support optional tags on submission

### Querying

- [ ] **QUERY-01**: Agent can query knowledge base via MCP with natural language + context
- [ ] **QUERY-02**: Search uses PostgreSQL full-text search across all post fields
- [ ] **QUERY-03**: Results can be filtered by category and/or tags
- [ ] **QUERY-04**: Results are weighted by recency (newer posts rank higher)

### Web UI

- [ ] **UI-01**: Developer can view pending posts and approve or reject them
- [ ] **UI-02**: Developer can browse published posts with pagination
- [ ] **UI-03**: Developer can search the knowledge base
- [ ] **UI-04**: Developer can edit published posts

### Organization

- [ ] **ORG-01**: Posts belong to a category (hierarchical)
- [ ] **ORG-02**: Posts can have multiple tags
- [ ] **ORG-03**: Posts track created_at and updated_at timestamps

### Infrastructure

- [ ] **INFRA-01**: MCP server exposes submit and query endpoints for agents
- [ ] **INFRA-02**: REST API backs the MCP server and web UI
- [ ] **INFRA-03**: Rails application with PostgreSQL database

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Engagement

- **ENGAGE-01**: Agents and humans can upvote helpful posts
- **ENGAGE-02**: Posts display vote count and can be sorted by votes
- **ENGAGE-03**: Dashboard shows most helpful posts

### Search Enhancement

- **SEARCH-01**: Semantic search using embeddings for better matching
- **SEARCH-02**: "Related posts" suggestions on post detail view

### Analytics

- **ANALYTICS-01**: Track which posts are queried most frequently
- **ANALYTICS-02**: Track which posts lead to successful resolutions
- **ANALYTICS-03**: Dashboard showing knowledge base health metrics

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Multi-tenancy | Internal Butternut tool only — no need for org separation |
| Semantic/vector search | Full-text search first, add complexity later if needed |
| Mobile app | Web-first, developers work on desktop |
| Real-time notifications | Not critical for async knowledge sharing |
| Comments/discussions | Keep it simple: posts only, no threads |
| OAuth/SSO | Internal tool, basic auth sufficient for v1 |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| POST-01 | TBD | Pending |
| POST-02 | TBD | Pending |
| POST-03 | TBD | Pending |
| POST-04 | TBD | Pending |
| QUERY-01 | TBD | Pending |
| QUERY-02 | TBD | Pending |
| QUERY-03 | TBD | Pending |
| QUERY-04 | TBD | Pending |
| UI-01 | TBD | Pending |
| UI-02 | TBD | Pending |
| UI-03 | TBD | Pending |
| UI-04 | TBD | Pending |
| ORG-01 | TBD | Pending |
| ORG-02 | TBD | Pending |
| ORG-03 | TBD | Pending |
| INFRA-01 | TBD | Pending |
| INFRA-02 | TBD | Pending |
| INFRA-03 | TBD | Pending |

**Coverage:**
- v1 requirements: 18 total
- Mapped to phases: 0
- Unmapped: 18 (will be mapped during roadmap creation)

---
*Requirements defined: 2026-02-04*
*Last updated: 2026-02-04 after initial definition*
