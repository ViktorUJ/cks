#!/bin/bash
echo " *** master node cka mock-03 k8s-4"
export KUBECONFIG=/root/.kube/config
# This node is used as a plain Linux host for question 3.

# Docker Engine is required by cri-dockerd (cri-docker.service talks to /var/run/docker.sock)
apt-get update -qq
apt-get install -y docker-ce docker-ce-cli || apt-get install -y docker.io
systemctl enable --now docker

# cri-dockerd package that the candidate has to install with dpkg
curl -fL -o /home/ubuntu/cri-dockerd_0.3.16.3-0.ubuntu-jammy_amd64.deb \
  https://github.com/Mirantis/cri-dockerd/releases/download/v0.3.16/cri-dockerd_0.3.16.3-0.ubuntu-jammy_amd64.deb
chown ubuntu:ubuntu /home/ubuntu/cri-dockerd_0.3.16.3-0.ubuntu-jammy_amd64.deb

# Remove the persistent kernel settings created by the cluster bootstrap and reset the live values,
# so that the candidate has to configure them (modules overlay and br_netfilter stay loaded)
rm -f /etc/sysctl.d/k8s.conf /etc/sysctl.d/99-kubernetes-cri.conf
for f in /etc/sysctl.conf /etc/sysctl.d/*.conf; do
  [ -f "$f" ] && sed -i -E '/^\s*net\.(bridge\.bridge-nf-call-iptables|ipv6\.conf\.all\.forwarding|ipv4\.ip_forward)\s*=/d' "$f"
done
sysctl -w net.bridge.bridge-nf-call-iptables=0 net.ipv6.conf.all.forwarding=0 net.ipv4.ip_forward=0

echo "*** master node cka mock-03 k8s-4 ready" > /tmp/master_ready
