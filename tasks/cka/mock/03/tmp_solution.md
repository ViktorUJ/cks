# Step-by-Step Solutions — CKA Mock Exam Bank 01

---

## Question 1 — Named Port & NodePort Service (`cluster1`)

```bash
kubectl config use-context cluster1

# 1. Add port 80/tcp named 'http' to the container spec of Deployment ping-gateway
kubectl -n edge-gw edit deployment ping-gateway
```

Under `spec.template.spec.containers[0]`, add:

```yaml
        ports:
        - name: http
          containerPort: 80
          protocol: TCP
```

```bash
# 2. Create NodePort Service ping-gateway-svc targeting named port 'http'
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Service
metadata:
  name: ping-gateway-svc
  namespace: edge-gw
spec:
  type: NodePort
  selector:
    app: ping-gateway
  ports:
  - name: http
    protocol: TCP
    port: 80
    targetPort: http
EOF

# 3. Verify Service, Endpoints, and NodePort reachability
kubectl -n edge-gw get svc,ep ping-gateway-svc
```

---

## Question 2 — Sidecar Container with Shared `emptyDir` (`cluster1`)

```bash
kubectl config use-context cluster1

kubectl -n log-stream edit deployment pong-processor
```

Update `spec.template.spec` to mount a shared `emptyDir` volume at `/var/log` in both the existing container and the new `sidecar` container (leaving all other settings of the primary container untouched):

```yaml
    spec:
      containers:
      - name: pong-processor
        image: viktoruj/ping_pong:alpine
        volumeMounts:
        - name: log-vol
          mountPath: /var/log
      - name: sidecar
        image: viktoruj/ping_pong:alpine
        command: ["/bin/sh", "-c", "tail -n+1 -f /var/log/pong-processor.log"]
        volumeMounts:
        - name: log-vol
          mountPath: /var/log
      volumes:
      - name: log-vol
        emptyDir: {}
```

```bash
# Verify rollout and sidecar logs
kubectl -n log-stream rollout status deployment/pong-processor
kubectl -n log-stream logs deploy/pong-processor -c sidecar
```

---

## Question 3 — `dpkg` CRI Shim & `sysctl` Kernel Tuning (`cluster4`)

```bash
ssh cluster4

# 1. Install local .deb package via dpkg
sudo dpkg -i ~/cri-dockerd_0.3.16.3-0.ubuntu-noble_amd64.deb

# 2. Enable and start cri-docker service and socket
sudo systemctl daemon-reload
sudo systemctl enable --now cri-docker.service cri-docker.socket

# 3. Ensure required bridge/overlay modules are loaded
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF
sudo modprobe overlay
sudo modprobe br_netfilter

# 4. Persist and apply sysctl parameters
cat <<EOF | sudo tee /etc/sysctl.d/99-k8s-cri.conf
net.bridge.bridge-nf-call-iptables = 1
net.ipv6.conf.all.forwarding = 1
net.ipv4.ip_forward = 1
EOF
sudo sysctl --system

# 5. Verify
systemctl is-active cri-docker.service cri-docker.socket
sysctl net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding net.ipv4.ip_forward
exit
```

---

## Question 4 — CNI Plugin (`Calico`) & Pod CIDR Alignment (`cluster2`)

```bash
kubectl config use-context cluster2

# 1. Inspect configured Pod CIDR
kubectl -n kube-system get cm kubeadm-config -o yaml | grep -i podSubnet

# 2. Copy manifest from ~/cni-options/ and update IPPool CIDR to match cluster Pod CIDR
cp ~/cni-options/calico.yaml ~/calico-aligned.yaml
vi ~/calico-aligned.yaml
# Set CALICO_IPV4POOL_CIDR or ipPools[].cidr to match the cluster's Pod CIDR

# 3. Apply and verify node and CoreDNS readiness
kubectl apply -f ~/calico-aligned.yaml
kubectl get nodes -w
kubectl -n kube-system get pods
```

---

## Question 5 — `cert-manager` CRDs (Default Output) & `kubectl explain` (`cluster1`)

```bash
kubectl config use-context cluster1

# 1. Save cert-manager CRDs using kubectl's default output format (no -o flag)
kubectl get crd | grep cert-manager | awk '{print $1}' | xargs kubectl get crd > ~/cm-resources.yaml

# 2. Save documentation for Certificate.spec.subject
kubectl explain certificate.spec.subject > ~/cm-subject.yaml

# 3. Verify outputs
cat ~/cm-resources.yaml
head -n 25 ~/cm-subject.yaml
```

---

## Question 6 — Migrate `Ingress` to `Gateway API` with HTTPS (`cluster1`)

```bash
kubectl config use-context cluster1

# 1. Inspect existing Ingress in gw-migrate
kubectl -n gw-migrate get ingress pong-ing -o yaml

# 2. Create Gateway and HTTPRoute with matching TLS secret, hostname, and backend
cat <<EOF | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: pong-gateway
  namespace: gw-migrate
spec:
  gatewayClassName: nginx
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: gw.pong.k8s.local
    tls:
      mode: Terminate
      certificateRefs:
      - kind: Secret
        name: pong-tls-secret
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: pong-route
  namespace: gw-migrate
spec:
  parentRefs:
  - name: pong-gateway
  hostnames:
  - "gw.pong.k8s.local"
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: pong-svc
      port: 8080
EOF

# 3. Test HTTPS and delete old Ingress
kubectl -n gw-migrate get gateway,httproute
GW_IP=$(kubectl -n gw-migrate get gateway pong-gateway -o jsonpath='{.status.addresses[0].value}')
curl -k --resolve gw.pong.k8s.local:443:${GW_IP} https://gw.pong.k8s.local/

kubectl -n gw-migrate delete ingress pong-ing
```

---

## Question 7 — `HorizontalPodAutoscaler` v2 with `stabilizationWindowSeconds` (`cluster1`)

```bash
kubectl config use-context cluster1

cat <<EOF | kubectl apply -f -
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: pong-api
  namespace: autoscale
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: pong-api
  minReplicas: 1
  maxReplicas: 4
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
EOF

kubectl -n autoscale describe hpa pong-api
```

---

## Question 8 — `PriorityClass` (`max - 1`) & Deployment Patch (`cluster1`)

```bash
kubectl config use-context cluster1

# 1. Inspect existing PriorityClasses (ignore system-* classes)
kubectl get priorityclasses

# Suppose highest user-defined value is 1000 -> create with 999
kubectl create priorityclass high-user-prio --value=999 --description="High priority user workloads"

# 2. Patch Deployment pong-logger in prio-work
kubectl -n prio-work patch deployment pong-logger \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"high-user-prio"}}}}'

# 3. Verify rollout
kubectl -n prio-work rollout status deployment/pong-logger
```

---

## Question 9 — Render Argo CD via `Helm` Without CRDs (`cluster1`)

```bash
kubectl config use-context cluster1

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

helm template argocd argo/argo-cd \
  --version 7.7.3 \
  --namespace argocd \
  --set crds.install=false \
  --skip-crds > ~/argo-rendered.yaml

grep -c "kind: CustomResourceDefinition" ~/argo-rendered.yaml
```

---

## Question 10 — Rebind Existing `PV` & Restore Deployment (`cluster1`)

```bash
kubectl config use-context cluster1

# 1. Inspect existing PV
kubectl get pv
kubectl get pv <pv-name> -o yaml

# Clear claimRef if the PV is in Released state
kubectl patch pv <pv-name> --type json -p '[{"op": "remove", "path": "/spec/claimRef"}]'

# 2. Create PVC pong-pvc in db-recover
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pong-pvc
  namespace: db-recover
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: manual
  resources:
    requests:
      storage: 250Mi
EOF

kubectl -n db-recover get pvc pong-pvc

# 3. Update ~/pong-store-deploy.yaml to use claimName: pong-pvc, apply, and verify
vi ~/pong-store-deploy.yaml
kubectl apply -f ~/pong-store-deploy.yaml
kubectl -n db-recover rollout status deploy/<deployment-name>
```

---

## Question 11 — Exclusive Default `StorageClass` (`cluster1`)

```bash
kubectl config use-context cluster1

# 1. Unset default annotation on any existing default StorageClass
kubectl get sc
kubectl annotate sc <previous-default-sc> storageclass.kubernetes.io/is-default-class="false" --overwrite

# 2. Create new default StorageClass local-fast
cat <<EOF | kubectl apply -f -
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-fast
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
EOF

kubectl get sc
```

---

## Question 12 — `Ingress` with `rewrite-target` (`cluster1`)

```bash
kubectl config use-context cluster1

cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: echo-ing
  namespace: rewrite-ns
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: pong.example.org
    http:
      paths:
      - path: /echo
        pathType: Prefix
        backend:
          service:
            name: pong-echo-svc
            port:
              number: 8080
EOF

kubectl -n ingress-nginx get svc
curl -o /dev/null -s -w "%{http_code}\n" -H "Host: pong.example.org" http://<node-ip>:<nodeport>/echo
```

---

## Question 13 — Least-Permissive `NetworkPolicy` Selection (`cluster2`)

```bash
kubectl config use-context cluster2

# 1. Inspect namespaces, Pods, labels, and candidate policies without editing ~/netpol-candidates/
kubectl get ns front-tier back-tier --show-labels
kubectl -n front-tier get pods --show-labels
kubectl -n back-tier get pods --show-labels
head -n 100 ~/netpol-candidates/*.yaml

# 2. Apply only the policy scoped to back-tier pods allowing TCP 8080 strictly from ping-front in front-tier
kubectl apply -f ~/netpol-candidates/<matching-policy>.yaml
```

---

## Question 14 — Balancing Requests Across `initContainers` & `containers` (`cluster3`)

```bash
kubectl config use-context cluster3

# 1. Scale Deployment to 0 so current Pods do not skew available capacity checks
kubectl -n tight-node scale deployment pong-portal --replicas=0

# 2. Check node Allocatable and current system Allocated resources
kubectl describe node | grep -A 10 -E "Allocatable:|Allocated resources:"

# Example calculation:
# Reserve ~10-15% node overhead from free Allocatable resources, divide remaining CPU and memory by 3,
# and write the exact same requests into both initContainers and containers (do not alter limits).

# 3. Edit Deployment
kubectl -n tight-node edit deployment pong-portal

# 4. Scale back to 3 replicas and confirm all 3 are Running and Ready
kubectl -n tight-node scale deployment pong-portal --replicas=3
kubectl -n tight-node get pods -w
```

---

## Question 15 — Control-Plane Static Pod Repair (`cluster3`)

```bash
kubectl config use-context cluster3
ssh cluster3

# 1. Inspect failed static containers and logs
sudo crictl ps -a
sudo crictl logs <apiserver-or-scheduler-container-id>

# 2. Fix /etc/kubernetes/manifests/kube-apiserver.yaml (e.g. --etcd-servers endpoint/port)
sudo vi /etc/kubernetes/manifests/kube-apiserver.yaml

# 3. Fix /etc/kubernetes/manifests/kube-scheduler.yaml (e.g. excessive CPU request)
sudo vi /etc/kubernetes/manifests/kube-scheduler.yaml

exit
kubectl get nodes && kubectl -n kube-system get pods
```

---

## Question 16 — `ClusterRole` + `ServiceAccount` + `RoleBinding` (`cluster1`)

```bash
kubectl config use-context cluster1

kubectl create clusterrole controller-creator-role \
  --verb=create \
  --resource=deployments,statefulsets,daemonsets

kubectl -n rbac-team create serviceaccount automation-token

kubectl -n rbac-team create rolebinding automation-creator-rb \
  --clusterrole=controller-creator-role \
  --serviceaccount=rbac-team:automation-token

kubectl auth can-i create deployments -n rbac-team --as=system:serviceaccount:rbac-team:automation-token
kubectl auth can-i delete deployments -n rbac-team --as=system:serviceaccount:rbac-team:automation-token
kubectl auth can-i create deployments -n default --as=system:serviceaccount:rbac-team:automation-token
```

---

## Question 17 — `TLSv1.2` + `immutable: true` ConfigMap + `/etc/hosts` (`cluster3`)

```bash
kubectl config use-context cluster3

# 1. Add pong-tls-svc ClusterIP for static.pong.local to /etc/hosts
SVC_IP=$(kubectl -n pong-tls-static get svc pong-tls-svc -o jsonpath='{.spec.clusterIP}')
echo "${SVC_IP} static.pong.local" | sudo tee -a /etc/hosts

# 2. Update nginx-tls-cm to allow TLSv1.2 and TLSv1.3, and set immutable: true
kubectl -n pong-tls-static edit cm nginx-tls-cm
```

Ensure the ConfigMap has `immutable: true` at the top level and `ssl_protocols TLSv1.2 TLSv1.3;` in the NGINX config:

```yaml
apiVersion: v1
kind: ConfigMap
immutable: true
metadata:
  name: nginx-tls-cm
  namespace: pong-tls-static
data:
  nginx.conf: |
    ...
    ssl_protocols TLSv1.2 TLSv1.3;
```

```bash
# 3. Restart Deployment and test TLS 1.2
kubectl -n pong-tls-static rollout restart deployment pong-tls-proxy
kubectl -n pong-tls-static rollout status deployment pong-tls-proxy
curl -k --tls-max 1.2 https://static.pong.local
```