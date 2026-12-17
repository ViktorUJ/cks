#!/bin/bash
echo " *** master node cka mock-04 k8s-1"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/04/k8s-1/scripts"

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# metrics-server (kubectl top, question 9)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system patch deployment metrics-server --type=json \
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'

# local-path provisioner (rancher.io/local-path) - question 8
kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.38/deploy/local-path-storage.yaml
kubectl patch storageclass local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'

# Gateway API (standard channel) + NGINX Gateway Fabric (GatewayClass nginx) - question 4
kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v2.9.2" | kubectl apply -f -
helm install ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric \
  --version 2.9.2 \
  --create-namespace -n nginx-gateway \
  --set nginx.service.type=NodePort \
  --wait --timeout 8m

# question workloads
for task in 4 9 12 15 16 17; do
  kubectl apply -f ${BASE_URL}/task${task}.yaml
done
kubectl create namespace pong-prod-kustom   # question 3
kubectl create namespace durable-logs       # question 8
kubectl create namespace health-check       # question 14

# question 16: nginx proxy with a ConfigMap that allows TLSv1.2 and TLSv1.3 (the workload comes from task16.yaml)
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /tmp/shield-tls.key -out /tmp/shield-tls.crt \
  -subj "/CN=shield.pong.local" -addext "subjectAltName=DNS:shield.pong.local"
kubectl create secret tls shield-tls -n public-edge --cert=/tmp/shield-tls.crt --key=/tmp/shield-tls.key
rm -f /tmp/shield-tls.key /tmp/shield-tls.crt
kubectl -n public-edge rollout status deployment/shield-proxy --timeout=300s

# question 15: remember the original UID of the PVC (it must be expanded, not recreated)
kubectl -n quota-zone annotate pvc pong-disk-pvc cka.mock/original-uid=$(kubectl -n quota-zone get pvc pong-disk-pvc -o jsonpath='{.metadata.uid}')
mkdir -p /mnt/data/pong-disk
chmod 777 /mnt/data/pong-disk

# question 17: roll out a broken image, the previous revision is the good one
kubectl -n rollout-ops rollout status deployment/pong-api-v2 --timeout=300s
kubectl -n rollout-ops set image deployment/pong-api-v2 pong-api=viktoruj/ping_pong:nonexistent-v99

echo "*** master node cka mock-04 k8s-1 ready" > /tmp/master_ready
