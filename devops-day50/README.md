# DevOps Day 50

## Goal

Day 50 introduces a release readiness dashboard and operational runbook gate.

Day 49 added post-promotion prodlike monitoring and safety rollback.

Day 50 adds:

    RELEASE_DECISION
    RUNBOOK_STATUS
    INCIDENT_CONTACT
    /api/release-dashboard
    /api/runbook
    release-notes/day50-release-dashboard.json
    release-notes/day50-runbook.md

## Project Structure

    devops-day50/
      backend/
        app.js
        package.json
        Dockerfile
        .dockerignore
      frontend/
        index.html
        nginx.conf
        Dockerfile
        .dockerignore
      deployment-audit/
        .gitkeep
      release-notes/
        .gitkeep
      .env
      .env.staging
      .env.prodlike
      .env.rollback
      .env.example
      docker-compose.yml
      Jenkinsfile
      README.md

## Backend Endpoints

    GET /health
    GET /ready
    GET /metrics
    GET /api/message
    GET /api/config
    GET /api/release
    GET /api/stability
    GET /api/change-record
    GET /api/approval-record
    GET /api/deployment-window
    GET /api/prodlike-safety
    GET /api/release-dashboard
    GET /api/runbook
    GET /api/promotion-ready
    GET /api/error-test

## Jenkins Parameters

    PROMOTE_TO_PRODLIKE = false / true
    FORCE_STAGING_STABILITY_FAILURE = false / true
    SKIP_RELEASE_NOTES = false / true
    APPROVAL_STATUS = pending / approved
    APPROVED_BY = release-manager
    APPROVAL_REASON = staging validation passed
    DEPLOYMENT_WINDOW_STATUS = open / closed
    CHANGE_FREEZE_ACTIVE = false / true
    FREEZE_REASON = none
    FORCE_PRODLIKE_STABILITY_FAILURE = false / true
    PRODLIKE_ROLLBACK_ON_FAILURE = true / false
    RELEASE_DECISION = no-go / go
    RUNBOOK_STATUS = missing / ready
    INCIDENT_CONTACT = devops-oncall

## Staging-only run

    PROMOTE_TO_PRODLIKE = false
    FORCE_STAGING_STABILITY_FAILURE = false
    SKIP_RELEASE_NOTES = false
    APPROVAL_STATUS = pending
    DEPLOYMENT_WINDOW_STATUS = closed
    CHANGE_FREEZE_ACTIVE = false
    FREEZE_REASON = none
    FORCE_PRODLIKE_STABILITY_FAILURE = false
    PRODLIKE_ROLLBACK_ON_FAILURE = true
    RELEASE_DECISION = no-go
    RUNBOOK_STATUS = missing
    INCIDENT_CONTACT = devops-oncall

## Successful promotion run

    PROMOTE_TO_PRODLIKE = true
    FORCE_STAGING_STABILITY_FAILURE = false
    SKIP_RELEASE_NOTES = false
    APPROVAL_STATUS = approved
    APPROVED_BY = release-manager
    APPROVAL_REASON = staging validation passed
    DEPLOYMENT_WINDOW_STATUS = open
    CHANGE_FREEZE_ACTIVE = false
    FREEZE_REASON = none
    FORCE_PRODLIKE_STABILITY_FAILURE = false
    PRODLIKE_ROLLBACK_ON_FAILURE = true
    RELEASE_DECISION = go
    RUNBOOK_STATUS = ready
    INCIDENT_CONTACT = devops-oncall

## Runbook block test

    PROMOTE_TO_PRODLIKE = true
    RELEASE_DECISION = go
    RUNBOOK_STATUS = missing

Expected result:

    Jenkins blocks promotion because the runbook is missing.

## No-go block test

    PROMOTE_TO_PRODLIKE = true
    RELEASE_DECISION = no-go
    RUNBOOK_STATUS = ready

Expected result:

    Jenkins blocks promotion because the final release decision is no-go.

## Manual Commands

Run staging:

    docker compose --env-file .env.staging up -d --build

Check release dashboard:

    docker exec day50_backend sh -c "wget -qO- --header='X-Request-Id: manual-day50-dashboard' http://127.0.0.1:3000/api/release-dashboard"

Check runbook:

    docker exec day50_backend sh -c "wget -qO- --header='X-Request-Id: manual-day50-runbook' http://127.0.0.1:3000/api/runbook"

## Important Day 50 Learning

Day 50 combines the recent deployment controls:

    release notes
    change record
    approval
    deployment window
    freeze check
    prodlike safety monitoring
    rollback
    release decision
    runbook

Day 50 teaches the DevOps rule:

    A release is not just deployed. It is decided, documented, monitored, and recoverable.

## Release Readiness Dashboard

Day 50 adds a release-readiness dashboard that combines the deployment decision, runbook readiness, incident contact, approval status, deployment window, release notes, and runtime health.

The release is ready only when:

- `RELEASE_DECISION=go`
- `RUNBOOK_STATUS=ready`
- `INCIDENT_CONTACT` is configured
- Release notes are generated
- Approval is complete
- The deployment window is open
- No change freeze is active
- Runtime and release manifest metadata match

The `/api/release-dashboard` endpoint reports the combined release status.

The `/api/runbook` endpoint reports runbook readiness and the configured incident contact.
