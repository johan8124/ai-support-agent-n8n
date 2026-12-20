# AI Customer Support Agent (RAG + Human Handoff) — n8n

## Problem
Support teams spend hours answering repetitive policy questions and triaging unknowns. This project builds a self-hosted RAG support agent that answers from a company knowledge base, remembers chat context, escalates uncertain queries to humans, logs every interaction, and alerts the team in Discord.

## Architecture
- **01 — KB Ingestion**: Loads support documents -> splits chunks -> embeds with local Ollama (`nomic-embed-text`, 768 dims) -> stores vectors in Supabase pgvector.
- **02 — Support Agent**: Chat Trigger -> AI Agent (OpenRouter free LLM + Window Buffer Memory) -> Supabase Vector Store retrieval tool -> Escalation Check (`[ESCALATE]`):
  - Resolved -> Audit Log (`escalated = false`) -> Reply - Answer
  - Escalated -> Discord Webhook Alert -> Audit Log (`escalated = true`) -> Reply - Escalation
## Screenshots

### Workflow Canvas
![Support Agent Workflow](screenshots/agent-canvas.png)

### Chat Demo (Normal Answer + Escalation)
![Chat Demo](screenshots/chat-demo.png)

### Audit Log (Supabase)
![Audit Log](screenshots/audit-log.png)

### Human Handoff Alert (Discord)
![Discord Alert](screenshots/discord-alert.png)
## Tech Stack
- n8n (self-hosted via Docker/WSL2)
- Supabase Postgres + pgvector
- Ollama (`nomic-embed-text`, local free embeddings)
- OpenRouter free-tier chat model
- Supabase `support_audit_log`
- Discord Incoming Webhook

## How to Run
1. Start n8n (`curl -fsSL https://get.n8n.io | sh` inside WSL Ubuntu).
2. Run `sql/schema.sql` in Supabase SQL Editor.
3. Install Ollama, run `ollama pull nomic-embed-text`, set `OLLAMA_HOST=0.0.0.0:11434`.
4. Import both JSON workflows from `workflows/`.
5. Add credentials: Supabase (URL without `/rest/v1/` + Secret Key), Ollama (`http://host.docker.internal:11434`), OpenRouter API key, and your Discord webhook URL in `Notify Support (Discord)`.
6. Run `01 - KB Ingestion`, then open chat on `02 - Support Agent (RAG + Handoff)`.
