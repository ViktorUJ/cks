#!/bin/bash
echo " *** master node cka mock-03 k8s-2"
export KUBECONFIG=/root/.kube/config
# This cluster has NO CNI plugin on purpose (question 4): the nodes stay NotReady
# until the candidate installs one.

echo "*** master node cka mock-03 k8s-2 ready" > /tmp/master_ready
