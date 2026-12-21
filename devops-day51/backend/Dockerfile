FROM node:22-alpine

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY app.js ./

ARG RELEASE_VERSION
ARG GIT_REVISION=local
ENV SERVICE_NAME=day51-backend \
    APP_VERSION=$RELEASE_VERSION \
    IMAGE_TAG=$RELEASE_VERSION \
    GIT_COMMIT=$GIT_REVISION
RUN test -n "$APP_VERSION" && node -e 'const {SERVICE_NAME: service, APP_VERSION: appVersion, GIT_COMMIT: gitCommit, IMAGE_TAG: imageTag} = process.env; require("node:fs").writeFileSync("release.json", JSON.stringify({service, appVersion, gitCommit, imageTag}));'

USER node
EXPOSE 3000
CMD ["node", "app.js"]
