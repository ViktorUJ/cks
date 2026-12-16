#!/bin/bash
echo " *** master node cka mock-03 k8s-1"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/03/k8s-1/scripts"

# Untaint the control-plane node: single-node cluster
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule- || true

# metrics-server (needed by HPA)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system patch deployment metrics-server --type=json \
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'

# local-path provisioner: it is the initial default StorageClass (question 11)
kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.38/deploy/local-path-storage.yaml
kubectl patch storageclass local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'

# ingress-nginx (IngressClass nginx, NodePort 30080/30443) - questions 6 and 12
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --version 4.15.1 \
  --set controller.service.type=NodePort \
  --set controller.service.nodePorts.http=30080 \
  --set controller.service.nodePorts.https=30443 \
  --set controller.ingressClassResource.name=nginx \
  --set controller.admissionWebhooks.enabled=false \
  --wait --timeout 8m

# Gateway API (standard channel) + NGINX Gateway Fabric (GatewayClass nginx) - question 6
kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v2.9.2" | kubectl apply -f -
helm install ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric \
  --version 2.9.2 \
  --create-namespace -n nginx-gateway \
  --set nginx.service.type=NodePort \
  --wait --timeout 8m

# cert-manager in namespace cert-ops - question 5
helm repo add jetstack https://charts.jetstack.io
helm repo update
helm install cert-manager jetstack/cert-manager \
  --namespace cert-ops --create-namespace \
  --version v1.20.5 \
  --set crds.enabled=true \
  --wait --timeout 8m

# question workloads
for task in 1 2 6 7 8 10 11 12 13 16; do
  kubectl apply -f ${BASE_URL}/task${task}.yaml
done

# TLS secret for the Ingress from question 6
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /tmp/pong-tls.key -out /tmp/pong-tls.crt \
  -subj "/CN=gw.pong.k8s.local" -addext "subjectAltName=DNS:gw.pong.k8s.local"
kubectl create secret tls pong-tls -n gw-migrate --cert=/tmp/pong-tls.crt --key=/tmp/pong-tls.key
rm -f /tmp/pong-tls.key /tmp/pong-tls.crt

# question 17: nginx TLS proxy (TLSv1.3 only) behind Service pong-tls-svc
kubectl apply -f ${BASE_URL}/task17.yaml
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /tmp/static-tls.key -out /tmp/static-tls.crt \
  -subj "/CN=static.pong.local" -addext "subjectAltName=DNS:static.pong.local"
kubectl create secret tls static-tls -n pong-tls-static --cert=/tmp/static-tls.crt --key=/tmp/static-tls.key
rm -f /tmp/static-tls.key /tmp/static-tls.crt
kubectl -n pong-tls-static rollout status deployment/pong-tls-proxy --timeout=300s

# the PersistentVolume for question 10 stores data on the node
mkdir -p /mnt/data/pong-recovered
chmod 777 /mnt/data/pong-recovered

echo "*** master node cka mock-03 k8s-1 ready" > /tmp/master_ready
