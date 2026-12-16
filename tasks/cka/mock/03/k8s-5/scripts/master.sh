#!/bin/bash
echo " *** master node cka mock-03 k8s-5"
export KUBECONFIG=/root/.kube/config
# This cluster is used only for question 15, so that the broken control plane does not block other questions.

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# crictl is needed to debug the control plane while kubectl does not work
# (/etc/crictl.yaml is already written by the runtime script)
apt-get install -y cri-tools

# question 15: break the control plane static Pods (done LAST, the API server stops working)
# kube-apiserver: wrong etcd endpoint
sed -i 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2399#' /etc/kubernetes/manifests/kube-apiserver.yaml
# kube-scheduler: CPU request that no node can satisfy
sed -i 's#cpu: 100m#cpu: "16"#' /etc/kubernetes/manifests/kube-scheduler.yaml

echo "*** master node cka mock-03 k8s-5 ready" > /tmp/master_ready
