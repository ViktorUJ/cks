#!/bin/bash
echo " *** master node cka mock-04 k8s-2"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/04/k8s-2/scripts"
# The control-plane node is cp-main-01 (kubeadm --node-name), the workers are worker-special-01 and worker-maint-02.
# The cluster runs v1.36.8: question 1 upgrades the control plane to v1.37.4.

# question 6, 7: namespaces
kubectl create namespace pss-locked
kubectl create namespace restricted-sched
# question 10: Pods with emptyDir volumes spread over the workers
kubectl apply -f ${BASE_URL}/task10.yaml

echo "*** master node cka mock-04 k8s-2 ready" > /tmp/master_ready
