FROM node:20-alpine

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .

ARG DAY50_SERVICE_NAME=day50-backend
ARG DAY50_DEPLOY_TARGET=local
ARG DAY50_APP_VERSION=local
ARG DAY50_BUILD_NUMBER=local
ARG DAY50_GIT_COMMIT=local
ARG DAY50_IMAGE_TAG=day50-local
ARG DAY50_RELEASE_CREATED_AT=local
ARG DAY50_ROLLBACK_IMAGE_TAG=day50-none
ARG DAY50_ROLLBACK_MODE=normal
ARG DAY50_STABILITY_CHECK_WINDOW_SECONDS=15
ARG DAY50_STABILITY_CHECK_INTERVAL_SECONDS=5
ARG DAY50_FORCE_STABILITY_FAILURE=false
ARG DAY50_FORCE_PRODLIKE_STABILITY_FAILURE=false
ARG DAY50_PRODLIKE_ROLLBACK_ON_FAILURE=true
ARG DAY50_PROMOTION_TARGET=none
ARG DAY50_PROMOTION_APPROVED=false
ARG DAY50_CHANGE_RECORD_ID=DAY50-CHANGE-local
ARG DAY50_RELEASE_NOTES_REQUIRED=true
ARG DAY50_RELEASE_NOTES_STATUS=draft
ARG DAY50_APPROVAL_REQUIRED=true
ARG DAY50_APPROVAL_STATUS=pending
ARG DAY50_APPROVED_BY=none
ARG DAY50_APPROVAL_REASON=none
ARG DAY50_DEPLOYMENT_WINDOW_STATUS=closed
ARG DAY50_CHANGE_FREEZE_ACTIVE=false
ARG DAY50_FREEZE_REASON=none
ARG DAY50_RELEASE_DECISION=no-go
ARG DAY50_RUNBOOK_STATUS=missing
ARG DAY50_INCIDENT_CONTACT=none

RUN printf '{\n  "service": "%s",\n  "deployTarget": "%s",\n  "appVersion": "%s",\n  "buildNumber": "%s",\n  "gitCommit": "%s",\n  "imageTag": "%s",\n  "releaseCreatedAt": "%s",\n  "rollbackImageTag": "%s",\n  "rollbackMode": "%s",\n  "stabilityCheckWindowSeconds": "%s",\n  "stabilityCheckIntervalSeconds": "%s",\n  "forceStabilityFailure": "%s",\n  "forceProdlikeStabilityFailure": "%s",\n  "prodlikeRollbackOnFailure": "%s",\n  "promotionTarget": "%s",\n  "promotionApproved": "%s",\n  "changeRecordId": "%s",\n  "releaseNotesRequired": "%s",\n  "releaseNotesStatus": "%s",\n  "approvalRequired": "%s",\n  "approvalStatus": "%s",\n  "approvedBy": "%s",\n  "approvalReason": "%s",\n  "deploymentWindowStatus": "%s",\n  "changeFreezeActive": "%s",\n  "freezeReason": "%s",\n  "releaseDecision": "%s",\n  "runbookStatus": "%s",\n  "incidentContact": "%s"\n}\n' \
  "$DAY50_SERVICE_NAME" \
  "$DAY50_DEPLOY_TARGET" \
  "$DAY50_APP_VERSION" \
  "$DAY50_BUILD_NUMBER" \
  "$DAY50_GIT_COMMIT" \
  "$DAY50_IMAGE_TAG" \
  "$DAY50_RELEASE_CREATED_AT" \
  "$DAY50_ROLLBACK_IMAGE_TAG" \
  "$DAY50_ROLLBACK_MODE" \
  "$DAY50_STABILITY_CHECK_WINDOW_SECONDS" \
  "$DAY50_STABILITY_CHECK_INTERVAL_SECONDS" \
  "$DAY50_FORCE_STABILITY_FAILURE" \
  "$DAY50_FORCE_PRODLIKE_STABILITY_FAILURE" \
  "$DAY50_PRODLIKE_ROLLBACK_ON_FAILURE" \
  "$DAY50_PROMOTION_TARGET" \
  "$DAY50_PROMOTION_APPROVED" \
  "$DAY50_CHANGE_RECORD_ID" \
  "$DAY50_RELEASE_NOTES_REQUIRED" \
  "$DAY50_RELEASE_NOTES_STATUS" \
  "$DAY50_APPROVAL_REQUIRED" \
  "$DAY50_APPROVAL_STATUS" \
  "$DAY50_APPROVED_BY" \
  "$DAY50_APPROVAL_REASON" \
  "$DAY50_DEPLOYMENT_WINDOW_STATUS" \
  "$DAY50_CHANGE_FREEZE_ACTIVE" \
  "$DAY50_FREEZE_REASON" \
  "$DAY50_RELEASE_DECISION" \
  "$DAY50_RUNBOOK_STATUS" \
  "$DAY50_INCIDENT_CONTACT" \
  > /app/release.json

EXPOSE 3000

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/health || exit 1

CMD ["node", "app.js"]
