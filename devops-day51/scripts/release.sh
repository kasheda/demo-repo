#!/usr/bin/env bash
set -euo pipefail

lab_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

usage() {
  if [[ $# -gt 0 ]]; then
    printf 'Invalid release input: %s\n' "$1" >&2
  fi
  echo 'Usage: bash scripts/release.sh bootstrap <known-good-ref>' >&2
  echo '       bash scripts/release.sh promote <known-good-ref> <candidate-ref> [--fail-staging|--fail-safety]' >&2
  exit 2
}

is_digest_ref() {
  [[ $1 =~ ^[^[:space:]@]+@sha256:[0-9a-f]{64}$ ]]
}

stack() {
  local target=$1 image=$2 inject_failure=$3
  local port=8151 staging_failure=false prodlike_failure=false
  shift 3

  if [[ $target == prodlike ]]; then
    port=8152
    prodlike_failure=$inject_failure
  else
    staging_failure=$inject_failure
  fi

  BACKEND_IMAGE="$image" DEPLOY_TARGET="$target" GATEWAY_PORT="$port" \
    FORCE_STAGING_SAFETY_FAILURE="$staging_failure" \
    FORCE_PRODLIKE_SAFETY_FAILURE="$prodlike_failure" \
    docker compose -f "$lab_dir/compose.yaml" -p "day51-$target" "$@"
}

verify_image() {
  local target=$1 image=$2 container expected_id actual_id
  container=$(stack "$target" "$image" false ps -q backend) || return 1
  [[ -n $container ]] || return 1
  expected_id=$(docker image inspect --format '{{.Id}}' "$image") || return 1
  actual_id=$(docker inspect --format '{{.Image}}' "$container") || return 1
  if [[ $actual_id != "$expected_id" ]]; then
    printf 'image_mismatch target=%s expected=%s actual=%s\n' "$target" "$expected_id" "$actual_id" >&2
    return 1
  fi
  printf 'verified_image target=%s ref=%s image_id=%s\n' "$target" "$image" "$actual_id"
}

probe() {
  local target=$1 image=$2 path=$3 response
  response=$(stack "$target" "$image" false exec -T gateway \
    wget -q -T 4 -O - "http://127.0.0.1/api/$path") || return 1
  printf 'probe target=%s endpoint=%s response=%s\n' "$target" "$path" "$response"
}

safety_window() {
  local target=$1 image=$2 attempt
  for attempt in 1 2 3; do
    probe "$target" "$image" prodlike-safety || return 1
    if [[ $attempt != 3 ]]; then sleep 2; fi
  done
}

deploy() {
  local target=$1 image=$2 inject_failure=$3
  printf 'deploy target=%s ref=%s\n' "$target" "$image"
  stack "$target" "$image" "$inject_failure" up -d --no-build --pull never \
    --force-recreate --wait --wait-timeout 45 || return 1
  verify_image "$target" "$image" && probe "$target" "$image" ready
}

[[ $# -ge 2 ]] || usage 'Supply an action and KNOWN_GOOD_REF.'
action=$1
known_good=$2

is_digest_ref "$known_good" ||
  usage 'KNOWN_GOOD_REF must be a full repository@sha256:... reference.'

case "$action" in
  bootstrap)
    [[ $# == 2 ]] || usage 'Bootstrap takes only KNOWN_GOOD_REF.'
    docker pull "$known_good"
    deploy prodlike "$known_good" false
    safety_window prodlike "$known_good"
    printf 'release_status=baseline_ready ref=%s\n' "$known_good"
    ;;

  promote)
    [[ $# == 3 || $# == 4 ]] ||
      usage 'Promote takes two image references and one optional failure flag.'

    candidate=$3
    is_digest_ref "$candidate" ||
      usage 'CANDIDATE_REF must be a full repository@sha256:... reference.'
    [[ ${candidate##*@} != "${known_good##*@}" ]] ||
      usage 'CANDIDATE_REF must have a different digest from KNOWN_GOOD_REF.'

    inject_staging_failure=false
    inject_prodlike_failure=false
    case "${4:-}" in
      '') ;;
      --fail-staging) inject_staging_failure=true ;;
      --fail-safety) inject_prodlike_failure=true ;;
      *) usage 'Use --fail-staging or --fail-safety.' ;;
    esac

    docker pull "$known_good"
    verify_image prodlike "$known_good"
    probe prodlike "$known_good" prodlike-safety
    docker pull "$candidate"

    if ! deploy staging "$candidate" "$inject_staging_failure" ||
       ! safety_window staging "$candidate"; then
      echo 'release_status=blocked_before_promotion' >&2
      exit 1
    fi

    if deploy prodlike "$candidate" "$inject_prodlike_failure" &&
       safety_window prodlike "$candidate"; then
      printf 'release_status=promoted ref=%s\n' "$candidate"
      exit 0
    fi

    recovery_start=$SECONDS
    printf 'release_status=candidate_failed ref=%s\n' "$candidate" >&2

    if deploy prodlike "$known_good" false &&
       safety_window prodlike "$known_good"; then
      printf 'release_status=recovered_previous ref=%s recovery_seconds=%s\n' \
        "$known_good" "$((SECONDS - recovery_start))"
      exit 1
    fi

    echo 'release_status=rollback_failed' >&2
    exit 2
    ;;

  *)
    usage 'ACTION must be bootstrap or promote.'
    ;;
esac
