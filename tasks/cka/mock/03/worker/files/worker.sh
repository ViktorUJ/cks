#!/bin/bash
echo " *** worker pc cka mock-03"
export KUBECONFIG=/root/.kube/config
HOME_DIR=/home/ubuntu

# The IPs come from the local kubeconfig, so the names are added before waiting for the APIs.
# Short host aliases for the control-plane nodes: ssh cluster1 ... ssh cluster5
for n in 1 2 3 4 5; do
  server=$(kubectl config view --minify --context cluster${n}-admin@cluster${n} -o jsonpath='{.clusters[0].cluster.server}')
  ip=$(echo "$server" | sed -E 's#https?://([^:/]+).*#\1#')
  if [ -n "$ip" ] && ! grep -q " cluster${n}$" /etc/hosts; then
    echo "$ip cluster${n}" >> /etc/hosts
  fi
done

# ---------------------------------------------------------------- questions 6, 12: host names of the Gateway and the Ingress
# cluster1 is a single node, so the NodePorts of the Gateway and the ingress controller are reachable on its IP
cluster1_ip=$(awk '$2=="cluster1"{print $1; exit}' /etc/hosts)
for name in gw.pong.k8s.local pong.example.org; do
  if [ -n "$cluster1_ip" ] && ! grep -q " ${name}$" /etc/hosts; then
    echo "$cluster1_ip $name" >> /etc/hosts
  fi
done

# Wait until the API of clusters 1-4 answers.
# cluster5 is skipped on purpose: its control plane is broken by the exam scenario (question 15).
for ctx in cluster1-admin@cluster1 cluster2-admin@cluster2 cluster3-admin@cluster3 cluster4-admin@cluster4; do
  echo "Waiting for $ctx ..."
  until kubectl get nodes --context $ctx >/dev/null 2>&1; do
    sleep 5
  done
done

# ---------------------------------------------------------------- question 4: CNI options
mkdir -p $HOME_DIR/cni-options
curl -fsSL -o $HOME_DIR/cni-options/calico.yaml \
  https://raw.githubusercontent.com/projectcalico/calico/v3.31.0/manifests/calico.yaml
curl -fsSL -o $HOME_DIR/cni-options/flannel.yaml \
  https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

# ---------------------------------------------------------------- question 13: NetworkPolicy candidates
mkdir -p $HOME_DIR/netpol-candidates
cat > $HOME_DIR/netpol-candidates/netpol-1.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-any-namespace
  namespace: back-tier
spec:
  podSelector:
    matchLabels:
      app: pong-back
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector: {}
    ports:
    - protocol: TCP
      port: 8080
YAML
cat > $HOME_DIR/netpol-candidates/netpol-2.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-front-tier-namespace
  namespace: back-tier
spec:
  podSelector:
    matchLabels:
      app: pong-back
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: front-tier
    ports:
    - protocol: TCP
      port: 8080
YAML
cat > $HOME_DIR/netpol-candidates/netpol-3.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-ping-front-only
  namespace: back-tier
spec:
  podSelector:
    matchLabels:
      app: pong-back
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: front-tier
      podSelector:
        matchLabels:
          app: ping-front
    ports:
    - protocol: TCP
      port: 8080
YAML
cat > $HOME_DIR/netpol-candidates/netpol-4.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-front-or-label
  namespace: back-tier
spec:
  podSelector:
    matchLabels:
      app: pong-back
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: front-tier
    - podSelector:
        matchLabels:
          app: ping-front
    ports:
    - protocol: TCP
      port: 8080
YAML
cat > $HOME_DIR/netpol-candidates/netpol-5.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-ping-front-port-80
  namespace: back-tier
spec:
  podSelector:
    matchLabels:
      app: pong-back
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: front-tier
      podSelector:
        matchLabels:
          app: ping-front
    ports:
    - protocol: TCP
      port: 80
YAML
# checksums let the check script verify that the candidates were not modified
(cd $HOME_DIR/netpol-candidates && sha256sum *.yaml) > /var/work/tests/netpol-candidates.sha256

# ---------------------------------------------------------------- question 10: Deployment manifest to update
cat > $HOME_DIR/pong-store-deploy.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pong-store
  namespace: db-recover
spec:
  replicas: 1
  selector:
    matchLabels:
      app: pong-store
  template:
    metadata:
      labels:
        app: pong-store
    spec:
      containers:
      - name: pong-store
        image: viktoruj/ping_pong:alpine
        # TODO: mount the PersistentVolumeClaim pong-pvc at /data
YAML

# ---------------------------------------------------------------- question 5, 9: output files are created by the candidate
chown -R ubuntu:ubuntu $HOME_DIR/cni-options $HOME_DIR/netpol-candidates $HOME_DIR/pong-store-deploy.yaml
chmod -R a+rX /var/work/tests
