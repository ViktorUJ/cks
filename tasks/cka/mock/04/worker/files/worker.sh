#!/bin/bash
echo " *** worker pc cka mock-04"
export KUBECONFIG=/root/.kube/config
HOME_DIR=/home/ubuntu

# The IPs come from the local kubeconfig, so the host names are added before waiting for the APIs.
# Short host aliases for the control-plane nodes: ssh cluster1 ... ssh cluster5, ssh cp-main-01
for n in 1 2 3 4 5; do
  server=$(kubectl config view --minify --context cluster${n}-admin@cluster${n} -o jsonpath='{.clusters[0].cluster.server}')
  ip=$(echo "$server" | sed -E 's#https?://([^:/]+).*#\1#')
  if [ -n "$ip" ] && ! grep -q " cluster${n}$" /etc/hosts; then
    echo "$ip cluster${n}" >> /etc/hosts
  fi
  if [ "$n" = "2" ] && [ -n "$ip" ] && ! grep -q " cp-main-01$" /etc/hosts; then
    echo "$ip cp-main-01" >> /etc/hosts
  fi
done

# ---------------------------------------------------------------- question 4: host name of the Gateway
# cluster1 is a single node, so the NodePort of the Gateway is reachable on its IP
cluster1_ip=$(awk '$2=="cluster1"{print $1; exit}' /etc/hosts)
if [ -n "$cluster1_ip" ] && ! grep -q " split.pong.k8s.local$" /etc/hosts; then
  echo "$cluster1_ip split.pong.k8s.local" >> /etc/hosts
fi

# Wait until the API servers of clusters 1-4 answer and cluster2 has its 3 nodes (cp-main-01 and 2 workers).
# cluster5 is skipped on purpose: its kubelet is broken by the exam scenario (question 5).
for ctx in cluster1-admin@cluster1 cluster2-admin@cluster2 cluster3-admin@cluster3 cluster4-admin@cluster4; do
  echo "Waiting for $ctx ..."
  until kubectl get nodes --context $ctx >/dev/null 2>&1; do
    sleep 5
  done
done
until [ "$(kubectl get nodes --context cluster2-admin@cluster2 --no-headers 2>/dev/null | wc -l)" -ge 3 ]; do
  echo "Waiting for the nodes of cluster2 ..."
  sleep 5
done

# ---------------------------------------------------------------- question 3: Kustomize application
mkdir -p $HOME_DIR/kustomize-app/base $HOME_DIR/kustomize-app/overlays/production
cat > $HOME_DIR/kustomize-app/base/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pong-svc-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: pong-svc-app
  template:
    metadata:
      labels:
        app: pong-svc-app
    spec:
      containers:
      - name: pong-svc-app
        image: viktoruj/ping_pong:alpine
        env:
        - name: SERVER_NAME
          value: pong-svc-app
        ports:
        - containerPort: 8080
YAML
cat > $HOME_DIR/kustomize-app/base/service.yaml <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: pong-svc-app
spec:
  selector:
    app: pong-svc-app
  ports:
  - port: 8080
    targetPort: 8080
YAML
cat > $HOME_DIR/kustomize-app/base/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
YAML
cat > $HOME_DIR/kustomize-app/overlays/production/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
YAML

# ---------------------------------------------------------------- question 6: manifest to harden
cat > $HOME_DIR/pong-unhardened.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pong-unhardened
  namespace: pss-locked
spec:
  replicas: 1
  selector:
    matchLabels:
      app: pong-unhardened
  template:
    metadata:
      labels:
        app: pong-unhardened
    spec:
      tolerations:
      - key: ACCESS_LEVEL
        operator: Equal
        value: approved
        effect: NoSchedule
      containers:
      - name: pong
        image: viktoruj/ping_pong:alpine
YAML

# ---------------------------------------------------------------- question 13: local Helm chart and the release revision 1
mkdir -p $HOME_DIR/charts/pong-service/templates
cat > $HOME_DIR/charts/pong-service/Chart.yaml <<'YAML'
apiVersion: v2
name: pong-service
description: ping_pong application
type: application
version: 0.1.0
appVersion: "1.0"
YAML
cat > $HOME_DIR/charts/pong-service/values.yaml <<'YAML'
replicaCount: 1
image:
  repository: viktoruj/ping_pong
  tag: alpine
env:
  SERVER_NAME: helm-v1
YAML
cat > $HOME_DIR/charts/pong-service/templates/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}
    spec:
      containers:
      - name: pong
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        env:
        - name: SERVER_NAME
          value: {{ .Values.env.SERVER_NAME | quote }}
YAML
until [ "$(kubectl get nodes --context cluster1-admin@cluster1 --no-headers 2>/dev/null | grep -cw Ready)" -ge 1 ]; do
  sleep 5
done
helm install pong-prod $HOME_DIR/charts/pong-service -n helm-apps --create-namespace --kube-context cluster1-admin@cluster1

# ---------------------------------------------------------------- question 15: Deployment that must satisfy the ResourceQuota
cat > $HOME_DIR/pong-worker.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pong-worker
  namespace: quota-zone
spec:
  replicas: 2
  selector:
    matchLabels:
      app: pong-worker
  template:
    metadata:
      labels:
        app: pong-worker
    spec:
      containers:
      - name: pong-worker
        image: viktoruj/ping_pong:alpine
YAML

chown -R ubuntu:ubuntu $HOME_DIR/kustomize-app $HOME_DIR/charts $HOME_DIR/pong-unhardened.yaml $HOME_DIR/pong-worker.yaml
chmod -R a+rX /var/work/tests
