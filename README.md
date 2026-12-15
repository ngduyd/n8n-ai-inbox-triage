# n8n AI Inbox Triage

n8n workflow that triages inbound messages, classifies intent/urgency, drafts a safe reply, routes the message, and logs every action.

Portfolio/demo for Upwork jobs like AI inbox assistant, support triage, Gmail/WhatsApp automation, and lead qualification.

## What this solves

Support/sales inboxes mix spam, leads, billing issues, and urgent requests. Manual triage is slow and inconsistent.

This workflow:
- ingests a message (Gmail trigger in production, webhook in demo)
- cleans message content
- classifies with a rule-based classifier (Code node); there is no AI/LLM node in this workflow — to use one, replace the `Classify (Rule-Based Fallback)` Code node (or insert an LLM node right after it) and map its output to the same `classification` shape (`intent`, `urgency`, `spam`, `summary`, `suggested_reply`) before `Route by Intent`
- routes by intent/urgency (spam, lead, support, billing, other)
- creates a **draft reply** (does not auto-send)
- logs actions for audit
- captures failures in a dead-letter log

## Demo

![Demo](docs/demo.gif)

## Workflow diagram

![Workflow diagram](docs/workflow-diagram.png)

## Workflow map

Production (`workflows/ai-inbox-triage.json`):

```text
Gmail Trigger
  -> Normalize Message (Code)
  -> Classify (Rule-Based Fallback) (Code)
  -> Route by Intent (Switch)
     spam    -> Log Spam/Other (Sheets)
     lead    -> Create Draft (Gmail) -> Log Task (Sheets) -> Notify (Slack)
     support -> Create Draft (Gmail) -> Log Task (Sheets) -> Notify (Slack)
     billing -> Create Draft (Gmail) -> Log Task (Sheets) -> Notify (Slack)
     other   -> Log Spam/Other (Sheets)
```

Demo (`workflows/ai-inbox-triage.demo.json`):

```text
Webhook
  -> Normalize Message (Code)
  -> Classify (Rule-Based Fallback) (Code)
  -> Route by Intent (Switch)
     spam    -> Respond Spam
     lead    -> Respond Lead
     support -> Respond Support
     billing -> Respond Billing
     other   -> Respond Other
```

Error handler, production (`workflows/error-handler.json`):

```text
Error Trigger -> Format Error (Code) -> Append Dead Letter (Sheets)
```

Error handler, demo (`workflows/error-handler.demo.json`):

```text
Error Trigger -> Format Error (Demo) (Code)
```

## Repo contents

- `workflows/ai-inbox-triage.demo.json` — demo-mode, no credentials (webhook + rule-based classifier)
- `workflows/ai-inbox-triage.json` — production template (Gmail trigger + rule-based classifier + Sheets/Gmail/Slack placeholders)
- `workflows/error-handler.json` / `error-handler.demo.json`
- `sample-payloads/` — lead/support/spam sample messages
- `scripts/demo.sh` — post sample messages
- `scripts/render-demo-video.sh` — render demo mp4 (no personal data)

## Demo mode (no credentials, no personal email)

```bash
docker run -it --rm --name n8n-demo -p 5678:5678 n8nio/n8n
```
Import `workflows/ai-inbox-triage.demo.json`, activate, then:
```bash
./scripts/demo.sh http://localhost:5678/webhook/inbox-triage
```

## Production setup

Import `workflows/ai-inbox-triage.json` and connect credentials in n8n UI:
- Gmail OAuth2 (trigger + draft)
- Google Sheets OAuth2 (logs/tasks/dead letters)
- Slack/Telegram (urgent alerts)
- OpenAI/Claude credential only if you swap in your own LLM classification node (see "What this solves"); the shipped classifier is rule-based and needs no credential

Set env vars in n8n:
- `INBOX_SHEET_ID` (spreadsheet id)

> Credentials are set inside n8n UI, never stored in this repo.

## Safety

- Drafts are created, **never auto-sent**.
- Classification output is structured JSON (`classification` object) consumed by `Route by Intent`.
- Every message is logged with action taken.
- Errors go to dead-letter log.

## Sample outputs

| Input | Expected |
|---|---|
| `lead.json` | intent=lead, urgency=high, action=create_draft_and_notify |
| `support.json` | intent=support, urgency=high, action=create_draft_and_task |
| `spam.json` | intent=spam, action=log_only |
