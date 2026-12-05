FROM alpine:edge AS latest

LABEL maintainer="hi@billgo.me"

ARG DOAS_VERSION
ARG FLUENTBIT_VERSION
ARG S6_OVERLAY_VERSION
ARG YQ_VERSION
ARG ZABBIX_VERSION

ENV DEBUG_MODE=FALSE \
    TIMEZONE=Asia/Shanghai \
    CONTAINER_ENABLE_SCHEDULING=TRUE \
    CONTAINER_SCHEDULING_BACKEND=cron \
    CONTAINER_ENABLE_MESSAGING=TRUE \
    CONTAINER_MESSAGING_BACKEND=msmtp \
    CONTAINER_ENABLE_MONITORING=TRUE \
    CONTAINER_MONITORING_BACKEND=zabbix \
    CONTAINER_ENABLE_LOGSHIPPING=FALSE \
    S6_GLOBAL_PATH=/command:/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/bin:/usr/local/sbin \
    S6_KEEP_ENV=1 \
    S6_VERBOSITY=1 \
    S6_BEHAVIOUR_IF_STAGE2_FAILS=2 \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0 \
    IMAGE_NAME="nethost/alpine" \
    IMAGE_REPO_URL="https://github.com/nethost/docker-alpine/"

# Keep the UID and GID used by existing volumes before apk creates the agent account.
RUN set -eu; \
    addgroup -g 10050 zabbix; \
    adduser -S -D -H -h /dev/null -s /sbin/nologin -G zabbix -u 10050 zabbix; \
    echo '@testing https://dl-cdn.alpinelinux.org/alpine/edge/testing' >> /etc/apk/repositories; \
    apk add --no-cache \
        acl bash bc busybox-extras ca-certificates curl \
        "doas${DOAS_VERSION:+~${DOAS_VERSION#v}}" \
        fail2ban "fluent-bit@testing${FLUENTBIT_VERSION:+~${FLUENTBIT_VERSION#v}}" \
        gettext-envsubst git grep iptables iputils jq less libgcc logrotate \
        msmtp musl-fts nano openssl pcre "s6-overlay${S6_OVERLAY_VERSION:+~${S6_OVERLAY_VERSION#v}}" \
        sudo tzdata yaml "yq-go${YQ_VERSION:+~${YQ_VERSION#v}}" \
        "zabbix-agent${ZABBIX_VERSION:+~${ZABBIX_VERSION#v}}" \
        "zabbix-agent2${ZABBIX_VERSION:+~${ZABBIX_VERSION#v}}" \
        "zabbix-utils${ZABBIX_VERSION:+~${ZABBIX_VERSION#v}}" zstd; \
    ln -s /usr/bin/envsubst /usr/local/bin/envsubst; \
    ln -s /usr/bin/yq /usr/local/bin/yq; \
    ln -s /usr/bin/zabbix_get /usr/sbin/zabbix_get; \
    ln -s /usr/bin/zabbix_sender /usr/sbin/zabbix_sender; \
    cp "/usr/share/zoneinfo/${TIMEZONE}" /etc/localtime; \
    echo "${TIMEZONE}" > /etc/timezone; \
    echo 'Set disable_coredump false' > /etc/sudo.conf; \
    mkdir -p /usr/src /etc/cont-init.d /etc/cont-finish.d /etc/services.d \
        /etc/fluent-bit/conf.d /etc/fluent-bit/parsers.d \
        /etc/zabbix/zabbix_agentd.conf.d \
        /var/lib/zabbix/modules /var/lib/zabbix/enc; \
    install -d -o zabbix -g root -m 0770 /var/lib/zabbix/run /var/log/zabbix; \
    install -d -o root -g root -m 0700 /var/run/fail2ban; \
    find /etc/fail2ban/action.d -type f ! -name 'iptables*.conf' -delete; \
    rm -rf /etc/fail2ban/filter.d /etc/fail2ban/fail2ban.d /etc/fail2ban/jail.d/* \
        /etc/fail2ban/paths* /etc/logrotate.d/*; \
    mkdir -p /etc/fail2ban/filter.d

COPY install/ /

SHELL ["/bin/bash", "-c"]
EXPOSE 2020/tcp 10050/tcp
ENTRYPOINT ["/init"]
