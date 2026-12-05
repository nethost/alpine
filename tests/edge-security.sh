#!/bin/sh
# Use /bin/sh as the entrypoint in a disposable edge image and pass this script.
set -eu

jail=/etc/fail2ban/jail.d/edge-smoke.conf
if [ "${1:-}" != check ]; then
    export ZABBIX_ENCRYPT_PSK_ID=edge-smoke
    export ZABBIX_ENCRYPT_PSK_FILE=/tmp/edge-smoke.psk
    (umask 077; openssl rand -hex 32 > "$ZABBIX_ENCRYPT_PSK_FILE")
    chmod 0400 "$ZABBIX_ENCRYPT_PSK_FILE"
    export CONTAINER_ENABLE_FIREWALL=TRUE CONTAINER_ENABLE_FAIL2BAN=TRUE
    export FAIL2BAN_CONFIG_PATH=/etc/fail2ban FAIL2BAN_STARTUP_DELAY=0
    printf '[edge-smoke]\nenabled = false\n' > "$jail"
    cp "$jail" /tmp/edge-smoke.conf
    exec /init /bin/sh "$0" check
fi

config=/etc/zabbix/zabbix_agentd.conf
agent_ping() {
    zabbix_get -s 127.0.0.1 -k agent.ping --tls-connect psk \
        --tls-psk-identity "$ZABBIX_ENCRYPT_PSK_ID" --tls-psk-file "$ZABBIX_ENCRYPT_PSK_FILE"
}
for _ in $(seq 1 30); do
    if fail2ban-client ping >/dev/null 2>&1 && [ "$(agent_ping 2>/dev/null)" = 1 ]; then break; fi
    sleep 1
done
fail2ban-client ping
cmp "$jail" /tmp/edge-smoke.conf
test "$(stat -c '%u:%a' "$ZABBIX_ENCRYPT_PSK_FILE")" = 0:400
key=$(sed -n 's/^TLSPSKFile=//p' "$config")
test "$(stat -c '%U:%a' "$key")" = zabbix:600
test "$(agent_ping)" = 1
printf '%s passed TLS-PSK and Fail2ban checks\n' "$(apk --print-arch)"
