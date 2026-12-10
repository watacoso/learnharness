#!/bin/sh
set -eu
apk add --no-cache iptables ip6tables >/dev/null

for t in iptables ip6tables; do
	$t -F OUTPUT
	$t -A OUTPUT -o lo -j ACCEPT
	$t -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
done

for ns in $(awk '/^nameserver/ {print $2}' /etc/resolv.conf | grep -v :); do
	iptables -A OUTPUT -d "$ns" -p udp --dport 53 -j ACCEPT
	iptables -A OUTPUT -d "$ns" -p tcp --dport 53 -j ACCEPT
done

for net in 0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 169.254.0.0/16 172.16.0.0/12 \
	192.0.0.0/24 192.168.0.0/16 198.18.0.0/15 224.0.0.0/3; do
	iptables -A OUTPUT -d "$net" -j REJECT
done
iptables -A OUTPUT -j ACCEPT
ip6tables -A OUTPUT -j REJECT

touch /tmp/ready
exec sleep infinity
