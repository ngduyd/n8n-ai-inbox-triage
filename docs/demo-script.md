# 90-second demo (no personal data)
1. Show README + workflow map.
2. Import `workflows/ai-inbox-triage.demo.json` in n8n.
3. Post 3 sample payloads (`./scripts/demo.sh <url>`): lead -> draft+notify, support -> draft+task, spam -> log only.
4. Point out: drafts are not auto-sent; AI node can replace rule-based classifier in production; error handler logs dead letters.
