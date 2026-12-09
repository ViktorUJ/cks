#!/bin/bash
echo " *** master node cka mock-04 k8s-4"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/04/k8s-4/scripts"

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# question 11: workloads and a broken DNS (the selector of Service kube-dns and the Corefile)
kubectl apply -f ${BASE_URL}/task11.yaml
kubectl -n dns-lab rollout status deployment/pong-target --timeout=300s
kubectl -n kube-system patch svc kube-dns -p '{"spec":{"selector":{"k8s-app":"kube-dns-old"}}}'
kubectl -n kube-system get cm coredns -o yaml | sed 's/kubernetes cluster.local/kubernetes cluster.locall/' | kubectl replace -f -
kubectl -n kube-system rollout restart deployment/coredns
kubectl -n kube-system rollout status deployment/coredns --timeout=300s

# question 5: break the kubelet configuration (done LAST, the node becomes NotReady)
sed -i 's#/etc/kubernetes/pki/ca.crt#/etc/kubernetes/pki/ca-kubelet.crt#' /var/lib/kubelet/config.yaml
systemctl restart kubelet

echo "*** master node cka mock-04 k8s-4 ready" > /tmp/master_ready
