# Step-by-Step Solutions — CKA Mock Exam Bank 02

---

## Question 1 — Control-Plane `kubeadm` Upgrade (`cluster2`)

```bash
kubectl config use-context cluster2

# 1. Drain control-plane node cp-main-01
kubectl drain cp-main-01 --ignore-daemonsets

# 2. SSH into cp-main-01 and upgrade kubeadm, control plane, kubelet, and kubectl to 1.34.1
ssh cp-main-01
sudo apt-get update
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm=1.34.1-1.1
sudo apt-mark hold kubeadm

sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.34.1 --etcd-upgrade=false -y

sudo apt-mark unhold kubelet kubectl
sudo apt-get install -y kubelet=1.34.1-1.1 kubectl=1.34.1-1.1
sudo apt-mark hold kubelet kubectl

sudo systemctl daemon-reload
sudo systemctl restart kubelet
exit

# 3. Uncordon cp-main-01 and verify versions and Ready status
kubectl uncordon cp-main-01
kubectl get nodes
```

---

## Question 2 — `etcd` Snapshot Save & Restore (`cluster3`)

```bash
kubectl config use-context cluster3
ssh cluster3

# 1. Save live etcd snapshot
sudo ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /srv/snapshots/etcd-current.db

# 2. Restore snapshot into /var/lib/etcd-from-golden
sudo ETCDCTL_API=3 etcdctl snapshot restore /srv/snapshots/etcd-golden.db \
  --data-dir=/var/lib/etcd-from-golden

# 3. Update /etc/kubernetes/manifests/etcd.yaml hostPath to /var/lib/etcd-from-golden
sudo vi /etc/kubernetes/manifests/etcd.yaml

sudo crictl ps | grep etcd
exit
kubectl -n golden-state get pods
```

---

## Question 3 — `Kustomize` Production Overlay (`cluster1`)

```bash
kubectl config use-context cluster1

cat <<EOF > ~/kustomize-app/overlays/production/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: pong-prod-kustom
resources:
- ../../base
images:
- name: viktoruj/ping_pong
  newTag: latest
replicas:
- name: pong-svc-app
  count: 3
EOF

kubectl kustomize ~/kustomize-app/overlays/production > ~/rendered-kustom.yaml
kubectl create ns pong-prod-kustom --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -k ~/kustomize-app/overlays/production
kubectl -n pong-prod-kustom get pods
```

---

## Question 4 — `HTTPRoute` Canary Splitting & Header Match (`cluster1`)

```bash
kubectl config use-context cluster1

cat <<EOF | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: pong-split-route
  namespace: gw-split
spec:
  parentRefs:
  - name: edge-gw
  hostnames:
  - "split.pong.k8s.local"
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
      headers:
      - name: X-Canary
        value: always
    backendRefs:
    - name: pong-canary-svc
      port: 8080
      weight: 100
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: pong-stable-svc
      port: 8080
      weight: 80
    - name: pong-canary-svc
      port: 8080
      weight: 20
EOF

kubectl -n gw-split get httproute pong-split-route -o yaml
```

---

## Question 5 — `NotReady` Node Troubleshooting (`cluster4`)

```bash
kubectl config use-context cluster4
ssh cluster4

sudo systemctl status containerd kubelet
sudo journalctl -u kubelet -n 50 --no-pager

# Inspect and fix /var/lib/kubelet/config.yaml, /etc/kubernetes/kubelet.conf, or containerd config as indicated
sudo systemctl daemon-reload
sudo systemctl enable --now containerd kubelet
exit

kubectl get nodes
```

---

## Question 6 — Pod Security Admission `restricted` (`cluster2`)

```bash
kubectl config use-context cluster2

kubectl label ns pss-locked pod-security.kubernetes.io/enforce=restricted --overwrite

# Ensure ~/pong-unhardened.yaml sets:
# - Pod/Container securityContext: runAsNonRoot: true, runAsUser: 1000, seccompProfile.type: RuntimeDefault
# - Container securityContext: allowPrivilegeEscalation: false, capabilities.drop: ["ALL"]
vi ~/pong-unhardened.yaml
kubectl apply -f ~/pong-unhardened.yaml
kubectl -n pss-locked get pods
```

---

## Question 7 — Node Taints & Pod Tolerations (`cluster2`)

```bash
kubectl config use-context cluster2

kubectl taint nodes worker-special-01 ACCESS_LEVEL=approved:NoSchedule

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: approved-pong
  namespace: restricted-sched
spec:
  nodeName: worker-special-01
  tolerations:
  - key: "ACCESS_LEVEL"
    operator: "Equal"
    value: "approved"
    effect: "NoSchedule"
  containers:
  - name: pong
    image: viktoruj/ping_pong:alpine
EOF

kubectl -n restricted-sched get pod approved-pong -o wide
```

---

## Question 8 — `WaitForFirstConsumer` & `Retain` Storage (`cluster1`)

```bash
kubectl config use-context cluster1

cat <<EOF | kubectl apply -f -
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: retain-local-sc
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: claims-data
  namespace: durable-logs
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: retain-local-sc
  resources:
    requests:
      storage: 500Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: pong-writer
  namespace: durable-logs
spec:
  containers:
  - name: pong
    image: viktoruj/ping_pong:alpine
    volumeMounts:
    - name: records
      mountPath: /mnt/records
  volumes:
  - name: records
    persistentVolumeClaim:
      claimName: claims-data
EOF

kubectl -n durable-logs wait --for=condition=Ready pod/pong-writer --timeout=60s
kubectl -n durable-logs exec pong-writer -- touch /mnt/records/verified.txt
kubectl -n durable-logs get pvc claims-data
```

---

## Question 9 — Highest CPU Pod via `kubectl top` (`cluster1`)

```bash
kubectl config use-context cluster1

kubectl -n cpu-audit top pod -l tier=compute-heavy --sort-by=cpu --no-headers | head -n 1 | awk '{print $1}' > ~/highest-cpu-pod.txt
cat ~/highest-cpu-pod.txt
```

---

## Question 10 — `kubectl drain` & Ready Un-Tainted Node Count (`cluster2`)

```bash
kubectl config use-context cluster2

kubectl drain worker-maint-02 --ignore-daemonsets --delete-emptydir-data

kubectl describe nodes | grep -E "Name:|Taints:"
echo "<count>" > ~/ready-node-count.txt
cat ~/ready-node-count.txt
```

---

## Question 11 — `CoreDNS` & `kube-dns` Endpoints Repair (`cluster4`)

```bash
kubectl config use-context cluster4

kubectl -n kube-system get pods -l k8s-app=kube-dns --show-labels
kubectl -n kube-system get svc,ep kube-dns

# Fix Service kube-dns selector or CoreMap coredns if broken
kubectl -n kube-system edit svc kube-dns
kubectl -n kube-system edit cm coredns
kubectl -n kube-system rollout restart deploy coredns

kubectl -n dns-lab exec ping-probe -- wget -qO- http://pong-target-svc.dns-lab.svc.cluster.local:8080
```

---

## Question 12 — Service Selector/`targetPort` & `NetworkPolicy` Port (`cluster1`)

```bash
kubectl config use-context cluster1

kubectl -n order-flow get pods --show-labels
kubectl -n order-flow edit svc pong-orders-svc
# Align selector with Pod labels and set targetPort: 8080
kubectl -n order-flow get ep pong-orders-svc

kubectl -n order-flow edit netpol allow-order-ingress
# Update port from 80 to 8080 while preserving Pod and namespace selectors
```

---

## Question 13 — `Helm` Release Upgrade (`cluster1`)

```bash
kubectl config use-context cluster1

helm get values pong-prod -n helm-apps
helm upgrade pong-prod ~/charts/pong-service/ \
  -n helm-apps \
  --reuse-values \
  --set replicaCount=3 \
  --set image.tag=latest \
  --set env.SERVER_NAME=helm-v2

helm history pong-prod -n helm-apps
kubectl -n helm-apps get pods
```

---

## Question 14 — Multi-Container Pod with HTTP Probes (`cluster1`)

```bash
kubectl config use-context cluster1

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: dual-pong
  namespace: health-check
spec:
  containers:
  - name: pong-primary
    image: viktoruj/ping_pong:latest
    env:
    - name: SRV_PORT
      value: "8080"
    - name: SERVER_NAME
      value: "primary"
    readinessProbe:
      httpGet:
        path: /
        port: 8080
      initialDelaySeconds: 2
      periodSeconds: 5
    livenessProbe:
      httpGet:
        path: /
        port: 8080
      initialDelaySeconds: 10
      periodSeconds: 10
  - name: pong-aux
    image: viktoruj/ping_pong:alpine
    env:
    - name: SRV_PORT
      value: "9090"
    - name: SERVER_NAME
      value: "aux"
EOF

kubectl -n health-check get pod dual-pong
```

---

## Question 15 — Live `PVC` Expansion & `ResourceQuota` (`cluster1`)

```bash
kubectl config use-context cluster1

kubectl -n quota-zone patch pvc pong-disk-pvc -p '{"spec":{"resources":{"requests":{"storage":"300Mi"}}}}'
kubectl -n quota-zone describe quota

vi ~/pong-worker.yaml
kubectl apply -f ~/pong-worker.yaml
kubectl -n quota-zone get pvc,pods
```

---

## Question 16 — `TLSv1.3`-Only ConfigMap Enforcement (`cluster3`)

```bash
kubectl config use-context cluster3

kubectl -n public-edge edit cm shield-nginx-conf
# Change 'ssl_protocols TLSv1.2 TLSv1.3;' to 'ssl_protocols TLSv1.3;'

kubectl -n public-edge rollout restart deployment shield-proxy
kubectl -n public-edge rollout status deployment shield-proxy

SVC_IP=$(kubectl -n public-edge get svc -o jsonpath='{.items[0].spec.clusterIP}')
curl -k --tls-max 1.2 https://${SVC_IP}
curl -k --tlsv1.3 https://${SVC_IP}
```

---

## Question 17 — Deployment Rollback (`cluster1`)

```bash
kubectl config use-context cluster1

kubectl -n rollout-ops rollout history deployment/pong-api-v2
kubectl -n rollout-ops rollout undo deployment/pong-api-v2
kubectl -n rollout-ops rollout status deployment/pong-api-v2
kubectl -n rollout-ops get pods
```