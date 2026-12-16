#!/bin/bash
echo " *** master node cka mock-03 k8s-3"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/03/k8s-3/scripts"

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# question 14: Deployment with requests that are too high for this node
kubectl apply -f ${BASE_URL}/task14.yaml

echo "*** master node cka mock-03 k8s-3 ready" > /tmp/master_ready
