# Technical PRD Sections

Include these sections in PRDs for technical projects.

## Data Model
[Schema changes - skip for CLI tools, libraries without persistence]
- New tables/fields
- Migrations needed

## API Contract
[Endpoints - skip for non-API projects]
- `POST /api/v1/...` - description
- `GET /api/v1/...` - description

## Testing Requirements
[What tests are needed for this product]
- Unit tests: [scope and coverage expectations]
- Integration tests: [if applicable, what integrations to test]
- E2E tests: [if applicable, critical user flows to cover]
- Edge cases: [specific scenarios that must be tested]

## Deployment
[How the app will be hosted and served — decide during PRD, not at deploy time]
- Public-facing or internal only?
- Custom domain needed?
- TLS: who terminates it? (app, reverse proxy, CDN/load balancer, PaaS handles it)
- Shared server or dedicated?
- Any firewall or network rules needed?
