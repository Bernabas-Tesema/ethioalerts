# AI assistance (optional)

EthioAlert may use AI as a **decision-support** layer only. High-impact public alerts must always be approved by authorized humans.

## Recommended use cases

| Capability | Purpose | Human gate |
|------------|---------|------------|
| Duplicate report detection | Cluster similar citizen reports by location/time/text | Moderator confirms merge |
| Spam / abuse scoring | Flag low-trust submissions | Moderator dismisses or escalates |
| Incident clustering | Suggest related reports for verification | Verifier decides |
| Trend analysis | Summarize regional alert volumes | Analyst reviews before briefing |

## Design rules

1. AI never publishes alerts directly.
2. AI suggestions appear in the admin moderation queue as recommendations.
3. Every AI-assisted decision creates an audit log entry.
4. Models must not store raw National ID numbers or unnecessary PII.
5. Feature flags control enablement per environment.

## Integration sketch

- Worker job consumes new `Report` rows.
- Embedding / classifier service returns `{ score, clusterId, rationale }`.
- Admin UI shows a "Suggested action" chip; publish/verify endpoints remain RBAC-protected.

This repository ships without a bound model provider so deployments can choose an approved government or enterprise AI endpoint.
