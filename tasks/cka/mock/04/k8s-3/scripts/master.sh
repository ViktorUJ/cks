#!/bin/bash
echo " *** master node cka mock-04 k8s-3"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/04/k8s-3/scripts"

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# crictl: to check the control-plane containers (etcd, kube-apiserver) on the node
# (/etc/crictl.yaml is already written by the runtime script)
apt-get install -y cri-tools

# etcdctl / etcdutl (v3.5: etcdctl snapshot restore is still available)
ETCD_VER=v3.5.21
case $(uname -m) in
  x86_64)  etcd_arch=amd64 ;;
  aarch64) etcd_arch=arm64 ;;
esac
curl -fL -o /tmp/etcd.tar.gz https://github.com/etcd-io/etcd/releases/download/${ETCD_VER}/etcd-${ETCD_VER}-linux-${etcd_arch}.tar.gz
tar -xzf /tmp/etcd.tar.gz -C /tmp
install /tmp/etcd-${ETCD_VER}-linux-${etcd_arch}/etcdctl /tmp/etcd-${ETCD_VER}-linux-${etcd_arch}/etcdutl /usr/local/bin/
rm -rf /tmp/etcd.tar.gz /tmp/etcd-${ETCD_VER}-linux-${etcd_arch}
mkdir -p /srv/snapshots

# question 2: the "golden" state is saved when the Pods of namespace golden-state exist,
# then the Deployment is removed, so the candidate has to restore the snapshot to get it back
kubectl apply -f ${BASE_URL}/task2.yaml
kubectl -n golden-state rollout status deployment/golden-app --timeout=300s
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /srv/snapshots/etcd-golden.db
kubectl -n golden-state delete deployment golden-app

echo "*** master node cka mock-04 k8s-3 ready" > /tmp/master_ready
