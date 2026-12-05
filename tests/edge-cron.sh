#!/bin/bash
# Run with Bash inside a disposable edge container, before /init.
set -eu

export CONTAINER_SCHEDULING_LOCATION
CONTAINER_SCHEDULING_LOCATION=$(mktemp -d)
export CRON_SAMPLE="* * * * * echo 'two words' --mode=clean"
export CRON_DISABLED=FALSE

cat > /assets/defaults/90-cron-test <<'EOF'
CRON_DISABLED="* * * * * echo should-stay-disabled"
CRON_DEFAULT="0 2 * * * echo --mode=default"
EOF

mkdir -p /var/log/container /assets/logrotate
bash /etc/cont-init.d/04-scheduling

jobs=$CONTAINER_SCHEDULING_LOCATION
grep -Fx -- "$CRON_SAMPLE" "$jobs/sample" || { cat "$jobs/sample"; exit 1; }
if grep -Ev '^[[:space:]]*(#|$)' "$jobs/disabled"; then exit 1; fi
grep -Fx -- '0 2 * * * echo --mode=default' "$jobs/default"
