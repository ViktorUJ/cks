#!/bin/bash
echo " *** master node cka mock-03 k8s-3"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/03/k8s-3/scripts"

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# question 14: Deployment with requests that are too high for this node
kubectl apply -f ${BASE_URL}/task14.yaml

# question 17: nginx TLS proxy (TLSv1.3 only) behind Service pong-tls-svc
kubectl apply -f ${BASE_URL}/task17.yaml
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /tmp/static-tls.key -out /tmp/static-tls.crt \
  -subj "/CN=static.pong.local" -addext "subjectAltName=DNS:static.pong.local"
kubectl create secret tls static-tls -n pong-tls-static --cert=/tmp/static-tls.crt --key=/tmp/static-tls.key
rm -f /tmp/static-tls.key /tmp/static-tls.crt
kubectl -n pong-tls-static rollout status deployment/pong-tls-proxy --timeout=300s

# question 15: break the control plane static Pods (done LAST, the API server stops working)
# kube-apiserver: wrong etcd endpoint
sed -i 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2399#' /etc/kubernetes/manifests/kube-apiserver.yaml
# kube-scheduler: CPU request that no node can satisfy
sed -i 's#cpu: 100m#cpu: "16"#' /etc/kubernetes/manifests/kube-scheduler.yaml

echo "*** master node cka mock-03 k8s-3 ready" > /tmp/master_ready
