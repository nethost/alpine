#!/bin/sh
# Pass this script as the command to a freshly built edge image using its default entrypoint.
set -eu

test "$(cat /proc/1/comm)" = s6-svscan
test "$(date +%z)" = +0800
test -d /usr/src
for binary in zabbix_agent2 zabbix_agentd fluent-bit yq msmtp; do
    command -v "$binary" >/dev/null
done

for _ in $(seq 1 30); do
    if pgrep -x crond >/dev/null && [ "$(zabbix_get -s 127.0.0.1 -k agent.ping 2>/dev/null)" = 1 ]; then
        break
    fi
    sleep 1
done
pgrep -x crond >/dev/null
test "$(zabbix_get -s 127.0.0.1 -k agent.ping)" = 1
crontab -l | grep -Fq /etc/logrotate.conf
grep -Fxq 'Server=127.0.0.1' /etc/zabbix/zabbix_agentd.conf
if grep -Fqx 'AllowKey=system.run[*]' /etc/zabbix/zabbix_agentd.conf; then
    echo 'Unexpected unrestricted Zabbix command permission' >&2
    exit 1
fi
printf '%s passed s6, cron, timezone and Zabbix checks\n' "$(apk --print-arch)"
