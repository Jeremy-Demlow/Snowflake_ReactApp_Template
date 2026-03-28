# REQ-010: AI Chat & Cortex Agent Integration

**Status:** Not Started
**Phase:** 2 (Backend) + 3 (Frontend)
**Depends on:** Phase 1 (Semantic View + Cortex Agent created)

## Description
Natural-language analytics powered by Snowflake Cortex Agent. Two surfaces: dedicated AI chat page and floating widget on every page. This is the core differentiator beyond ServiceTitan parity.

## Acceptance Criteria

### Dedicated AI Chat Page (/ai-chat)
- [ ] Full-width chat interface with message history
- [ ] Streaming responses (SSE) with real-time text rendering
- [ ] Inline data tables when Agent returns SQL results
- [ ] Collapsible SQL display ("Show SQL" toggle)
- [ ] Suggestion chips for follow-up questions
- [ ] Thumbs up/down feedback per response (stored in AI_FEEDBACK table)
- [ ] Clear conversation button

### Floating Widget (Every Page)
- [ ] Bottom-right floating button, expands to mini chat panel
- [ ] Same streaming + table rendering as full page (compact layout)
- [ ] Minimize back to button
- [ ] Pre-populated context when triggered from AI action buttons

### Contextual AI Actions
- [ ] Buttons on domain pages: "Explain this", "Why is this late?", "Compare to average"
- [ ] Each button opens widget with pre-loaded context (e.g., job ID, project details)
- [ ] Context sent as system message to Agent

### Backend
- [ ] POST /api/ai/agents/{name}/messages → proxy to Cortex Agents REST API
- [ ] SSE streaming from Cortex API through FastAPI to frontend
- [ ] POST /api/ai/feedback → store rating in AI_FEEDBACK
- [ ] GET /api/ai/history → recent queries from AI_QUERY_LOG
- [ ] All queries logged to AI_QUERY_LOG with latency, user, success flag

## Technical Notes
- Agent REST API: `POST https://{host}/api/v2/databases/{db}/schemas/{schema}/agents/{name}:run`
- Request body: `{"messages": [{"role": "user", "content": "..."}], "tools": [...]}`
- Response: SSE stream with `event: message.delta` events
- Auth: SPCS OAuth token in Authorization header
- Pattern adapted from: `ex_cortex_agent_widget` (sfc-gh-bhess)

## AI Telemetry
- Every query logged to AI_QUERY_LOG: user, question, agent_name, latency_ms, success, timestamp
- Feedback stored in AI_FEEDBACK: query_log_id FK, rating (1-5), comment, timestamp
