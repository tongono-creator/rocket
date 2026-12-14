#!/usr/bin/env bash
# Check for new posts every INTERVAL_SECONDS until LOOP_SECONDS have passed.
# GitHub starts this workflow only a few times a day, whatever the cron says,
# so one long run keeps the affiliate comments close to the publish time.
# LOOP_SECONDS=0 does a single pass (manual runs).
set -uo pipefail

main() {
  local mode="${AFFILIATE_MODE:-dry-run}"
  local loop="${LOOP_SECONDS:-0}" interval="${INTERVAL_SECONDS:-600}"
  local end=$((SECONDS + loop)) pass=0 platform
  declare -A failed

  while :; do
    pass=$((pass + 1))
    echo "== pass ${pass} $(date -u +%FT%TZ)"
    if ((pass > 1)); then
      # Pick up product mappings and state pushed by the other bots.
      git pull --quiet --rebase --autostash origin "${AFFILIATE_STATE_BRANCH:-main}" \
        || echo "::warning::git pull failed on pass ${pass}; using the current checkout"
    fi
    for platform in facebook threads; do
      if python auto_affiliate.py --platform "$platform" \
        --config auto_affiliate_config.json --state auto_affiliate_state.json \
        "--${mode}" --git-state; then
        failed[$platform]=0
      else
        failed[$platform]=1
      fi
    done
    ((SECONDS + interval <= end)) || break
    sleep "$interval"
  done

  # Judge by the last pass: a glitch that recovered is not an alert.
  local status=0
  for platform in facebook threads; do
    if ((failed[$platform])); then
      echo "::error::${platform} affiliate comments failed on the last pass"
      status=1
    fi
  done
  return "$status"
}

main "$@"
exit
