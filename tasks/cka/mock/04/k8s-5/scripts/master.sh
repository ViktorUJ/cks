#!/bin/bash
echo " *** master node cka mock-04 k8s-5"
export KUBECONFIG=/root/.kube/config
# This cluster is used only for question 5, so that the broken kubelet does not block other questions.

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# crictl is needed to debug containerd while the node is NotReady
# (/etc/crictl.yaml is already written by the runtime script)
apt-get install -y cri-tools

# question 5: break the kubelet configuration (done LAST, the node becomes NotReady)
sed -i 's#/etc/kubernetes/pki/ca.crt#/etc/kubernetes/pki/ca-kubelet.crt#' /var/lib/kubelet/config.yaml
systemctl restart kubelet

echo "*** master node cka mock-04 k8s-5 ready" > /tmp/master_ready
