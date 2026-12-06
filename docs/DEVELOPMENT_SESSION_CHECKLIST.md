# Deep Planning, Repository Audit and QA Session

> Prepared only. Do not begin the full planning/audit phase until explicitly requested.

## Stage 1 — Establish a trustworthy baseline
- [ ] Confirm repository, active branch and working tree assumptions
- [ ] Record branch commit SHA
- [ ] Identify open pull requests and unmerged work
- [ ] Inventory project files, scenes, scripts, assets and workflows
- [ ] Run existing CI and record exact run IDs/results
- [ ] Separate verified implementation from documentation, plans and placeholders

## Stage 2 — Repository health audit
- [ ] Inspect project configuration and import
- [ ] Inspect scripts, scenes, resources and dependencies
- [ ] Inspect flight model, autopilot and mission planner
- [ ] Inspect recovery and stage architecture
- [ ] Inspect World persistence and isolation
- [ ] Inspect UI and control paths
- [ ] Inspect Android export and APK build
- [ ] Inspect GitHub Actions, artifacts and test coverage
- [ ] Inspect Cloudflare integration and configuration state
- [ ] Produce evidence-backed findings and prioritised fixes

## Stage 3 — Master feature catalogue
- [ ] Review existing design documents
- [ ] Identify missing systems and useful extensions
- [ ] Convert ideas into implementable feature specifications
- [ ] Map dependencies and sequencing
- [ ] Define acceptance criteria and automated tests
- [ ] Assess Android performance and scope
- [ ] Prioritise implementation phases
- [ ] Reconcile catalogue against audit findings

## Stage 4 — Cloudflare QA agent programme
- [ ] Verify Worker deployment and health
- [ ] Verify D1 schema and R2 binding
- [ ] Verify GitHub secrets without exposing their values
- [ ] Verify authenticated ingestion and read paths
- [ ] Verify local GitHub artifact retention remains authoritative
- [ ] Define agent roles, seeds, scenarios and run budgets
- [ ] Define reproducibility and duplicate detection
- [ ] Define regression gates and human review controls
- [ ] Expand agent count only after stable baseline tests
- [ ] Verify dashboard data against stored evidence

## Stage 5 — Controlled implementation
- [ ] Agree implementation order
- [ ] Work in isolated, reviewable commits
- [ ] Run relevant tests after each change
- [ ] Preserve unmerged branch boundaries
- [ ] Do not merge or deploy without explicit approval
- [ ] Update documentation to match verified code
