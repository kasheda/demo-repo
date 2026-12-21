# Day 51 — Promote by digest and recover a previous release

This lab uses the Day 50 Express application and Nginx dashboard, adapted for Day 51. Its two Compose projects keep staging and prodlike running independently. Each release is a previously published backend image. The image contains the application version and commit metadata. `app.env` holds lab defaults, and Compose supplies the target and failure-drill setting when the container starts. The dashboard’s approval and change-control fields are simulated by those defaults.

## Setup

Put this directory alongside `devops-day50/`. Run the commands from `devops-day51/` in Bash on a personal Docker host or Codespace with Docker and Compose v2. The Compose plugin must support `up --wait`. Use a single operator or Jenkins job for the fixed lab project names and ports. Only run the lab on a disposable training environment.

Start a registry bound to loopback, then build the shared gateway once. If you already have an authenticated registry, use its repository in place of `127.0.0.1:5001/day51-backend` and skip the registry container. For the local registry, the Docker daemon must run on the host that publishes port 5001.

```bash
docker run -d --name day51-registry -p 127.0.0.1:5001:5000 registry:2
docker build -t day51-gateway:lab gateway
```

## Publish the two releases

```bash
repo=127.0.0.1:5001/day51-backend
good=$(bash scripts/publish.sh "$repo" v1-app)
candidate=$(bash scripts/publish.sh "$repo" v2-app)
printf 'A=%s\nB=%s\n' "$good" "$candidate"
bash scripts/release.sh bootstrap "$good"
```

The build bakes a release label into each image. Check that A and B have different digests and that prodlike serves `v1-app` before running the drill. The baseline must use the full application build from this bundle.

```bash
curl -fsS http://127.0.0.1:8152/api/release
```

## Run the rollback drill

Predict the order of stages and which image each environment should serve at the end. Then run:

```bash
set -o pipefail
mkdir -p evidence
bash scripts/release.sh promote "$good" "$candidate" --fail-safety 2>&1 | tee evidence/rollback.log
```

The candidate passes the staging checks. Prodlike starts the same candidate image, then returns HTTP 503 on the safety route. The script restores A, verifies its image ID and gateway response, and reports `recovered_previous` with elapsed seconds. The release command exits `1` because B failed. Exit `2` with `rollback_failed` means recovery could not be verified. A staging failure exits `1` with `blocked_before_promotion` and leaves prodlike serving A.

```bash
curl -fsS http://127.0.0.1:8151/api/release   # staging serves v2-app
curl -fsS http://127.0.0.1:8152/api/release   # prodlike serves v1-app
docker inspect --format '{{.Image}}' "$(docker ps -q --filter label=com.docker.compose.project=day51-prodlike --filter label=com.docker.compose.service=backend)"
docker image inspect --format '{{.Id}}' "$good"
```

For a successful control run, repeat `bash scripts/release.sh promote "$good" "$candidate"` without the failure flag. Both gateways should then serve `v2-app`. For subsequent promotions B is the previous known-good release, so supply B’s digest and a new candidate digest. This Compose lab recreates containers within each environment, so prodlike can briefly stop serving during switchover. Open port `8151` or `8152` in your personal browser to see the corresponding dashboard.

## Jenkins and completion evidence

Use your existing Jenkins or start the custom image from this directory.

```bash
docker compose -p day51-jenkins -f jenkins-custom/compose.yaml up -d --build
docker compose -p day51-jenkins -f jenkins-custom/compose.yaml exec -T jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

Open `http://127.0.0.1:8180` and complete the Jenkins setup. The custom lab controller can control the host Docker daemon through its socket. Use it with trusted jobs on your personal Docker host. Keep Codespaces forwarded ports private.

For a Pipeline from SCM job, set the script path to `devops-day51/Jenkinsfile`. The agent needs Bash, Docker, Compose v2, registry access, and `day51-gateway:lab` on the Docker daemon it uses. Publish A and B first. Bootstrap A once, then use **promote** with the two full digest references. **FAIL_SAFETY** produces a failed Jenkins build after successful recovery. The job archives `evidence/release.log` for inspection.

If a new job initially offers **Build Now**, run it once to load the Jenkinsfile and register its parameters. Without image references that run stops at input validation. Then use **Build with Parameters**. For **bootstrap**, set `KNOWN_GOOD_REF` to A and leave `CANDIDATE_REF` blank. For **promote**, supply A and B.

Keep the recorded B digest verified in both environments, A’s running image ID and gateway response after rollback, the recovery time, and the release status. Explain why the image ID confirms identity and why the safety response answers a different question.

## Templates

- `templates/day50.env.example` is the checked-in Day 50 example for reference. The Day 51 app reads `app.env` and Compose overrides.
- Copy `templates/release-record.md` and `templates/runbook.md` into `evidence/` for the drill.
- To enable the optional Day 51 GitHub check, copy `templates/github-actions-ci.yml` to `.github/workflows/day51-ci.yml` at the repository root. The check validates source and Compose configuration. Jenkins runs the release drill.

## Cleanup

Use the image reference variables from setup to render the Compose file. Stop both projects before removing the registry. Remove the registry only if you created it for this lab and no longer need its evidence images.

```bash
BACKEND_IMAGE="$candidate" DEPLOY_TARGET=staging GATEWAY_PORT=8151 docker compose -p day51-staging down
BACKEND_IMAGE="$good" DEPLOY_TARGET=prodlike GATEWAY_PORT=8152 docker compose -p day51-prodlike down
docker rm -f day51-registry
```
