#!/usr/bin/env bats
# CKA mock exam 03: automatic checks. The maximum score is 100 points.
export KUBECONFIG=/home/ubuntu/.kube/_config
C1="cluster1-admin@cluster1"
C2="cluster2-admin@cluster2"
C3="cluster3-admin@cluster3"
C4="cluster4-admin@cluster4"
C5="cluster5-admin@cluster5"
ALL=/var/work/tests/result/all
OK=/var/work/tests/result/ok
HOME_DIR=/home/ubuntu

# kubectl shortcuts for every cluster (the timeout keeps the checks fast if an API server is down)
k1() { kubectl --context $C1 --request-timeout=20s "$@"; }
k2() { kubectl --context $C2 --request-timeout=20s "$@"; }
k3() { kubectl --context $C3 --request-timeout=20s "$@"; }
k5() { kubectl --context $C5 --request-timeout=20s "$@"; }
# run a script (stdin) on a cluster node over ssh
rsh() {
  ssh -l ubuntu -i $HOME_DIR/.ssh/id_rsa -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR -o BatchMode=yes -o ConnectTimeout=10 "$1" bash -s
}
# print the versions from ssl_protocols in an nginx config (stdin), sorted, in one line
# comments, extra spaces, tabs, line breaks, quotes and the order of the versions do not matter, as in nginx itself
tls_versions() {
  sed 's/#.*//' | tr '\t\r\n' '   ' | tr -d "\"'" | grep -oE '(^|[;{} ])ssl_protocols +[^;]+;' \
    | grep -oE '(TLS|SSL)v[0-9.]+' | sort -u | paste -sd ' ' -
}
# check <points> <command...> : adds the points to the total and to the result if the command succeeds
check() {
  local pts=$1
  shift
  echo "$pts" >> $ALL
  if "$@"; then
    echo "$pts" >> $OK
    return 0
  fi
  return 1
}

@test "0 Init" {
  echo '' > $ALL
  echo '' > $OK
  [ "$?" -eq 0 ]
}

# ------------------------------------------------------------------ 1 (5 points)
@test "1.1 Deployment ping-gateway exposes containerPort 80 named http" {
  v=$(k1 get deploy ping-gateway -n edge-gw -o jsonpath='{.spec.template.spec.containers[0].ports[?(@.name=="http")].containerPort}' 2>/dev/null || true)
  p=$(k1 get deploy ping-gateway -n edge-gw -o jsonpath='{.spec.template.spec.containers[0].ports[?(@.name=="http")].protocol}' 2>/dev/null || true)
  echo "containerPort=$v protocol=$p"
  check 1 test "$v" = "80" -a "$p" = "TCP"
}
@test "1.2 Service ping-gateway-svc is NodePort 80 -> targetPort http" {
  t=$(k1 get svc ping-gateway-svc -n edge-gw -o jsonpath='{.spec.type}' 2>/dev/null || true)
  port=$(k1 get svc ping-gateway-svc -n edge-gw -o jsonpath='{.spec.ports[0].port}' 2>/dev/null || true)
  tp=$(k1 get svc ping-gateway-svc -n edge-gw -o jsonpath='{.spec.ports[0].targetPort}' 2>/dev/null || true)
  echo "type=$t port=$port targetPort=$tp"
  check 1 test "$t" = "NodePort" -a "$port" = "80" -a "$tp" = "http"
}
@test "1.3 Service ping-gateway-svc has endpoints" {
  e=$(k1 get endpoints ping-gateway-svc -n edge-gw -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null | wc -w || true)
  echo "endpoints=$e"
  check 1 test "$e" -ge 1
}
@test "1.4 Service ping-gateway-svc uses nodePort 31999" {
  np=$(k1 get svc ping-gateway-svc -n edge-gw -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || true)
  echo "nodePort=$np"
  check 1 test "$np" = "31999"
}
@test "1.5 curl cluster1:31999 returns Server Name: ping-gateway" {
  r=$(curl -s --max-time 10 http://cluster1:31999/ 2>/dev/null | grep -m1 '^Server Name:' | tr -d '\r' || true)
  echo "response=$r"
  check 1 test "$r" = "Server Name: ping-gateway"
}

# ------------------------------------------------------------------ 2 (6 points)
@test "2.1 native sidecar: image, command and restartPolicy Always" {
  img=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq -r '.spec.template.spec.initContainers[]?|select(.name=="sidecar")|.image' || true)
  cmd=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq -r '.spec.template.spec.initContainers[]?|select(.name=="sidecar")|((.command//[])+(.args//[]))|join(" ")' || true)
  rp=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq -r '.spec.template.spec.initContainers[]?|select(.name=="sidecar")|.restartPolicy' || true)
  echo "image=$img restartPolicy=$rp command=$cmd"
  check 2 test "$img" = "viktoruj/ping_pong:alpine" -a "$rp" = "Always" -a "$cmd" = "/bin/sh -c tail -n+1 -f /var/log/pong-processor.log"
}
@test "2.2 shared emptyDir volume is mounted at /var/log in both containers" {
  r=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq -r '
    . as $d | .spec.template.spec as $s
    | ([$s.initContainers[]? | select(.name=="sidecar") | .volumeMounts[]? | select(.mountPath=="/var/log") | .name] | first) as $a
    | ([$s.containers[] | select(.name=="pong-processor") | .volumeMounts[]? | select(.mountPath=="/var/log") | .name] | first) as $b
    | if ($a != null and $a == $b and ([$s.volumes[]? | select(.name==$a and .emptyDir != null)] | length) == 1) then "yes" else "no" end' || true)
  echo "shared=$r"
  check 2 test "$r" = "yes"
}
@test "2.3 sidecar is added, primary container pong-processor is not modified" {
  cmd=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq -r '.spec.template.spec.containers[]|select(.name=="pong-processor")|.command|join(" ")' || true)
  img=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq -r '.spec.template.spec.containers[]|select(.name=="pong-processor")|.image' || true)
  n=$(k1 get deploy pong-processor -n log-stream -o jsonpath='{.spec.template.spec.containers[*].name}' 2>/dev/null | wc -w || true)
  sc=$(k1 get deploy pong-processor -n log-stream -o json 2>/dev/null | jq '[.spec.template.spec.initContainers[]?|select(.name=="sidecar")]|length' || true)
  echo "sidecar=$sc containers=$n image=$img command=$cmd"
  check 1 test "$sc" = "1" -a "$n" = "1" -a "$img" = "viktoruj/ping_pong:alpine" -a "$cmd" = '/bin/sh -c while true; do echo "$(date) pong processed" >> /var/log/pong-processor.log; sleep 2; done'
}
@test "2.4 sidecar streams the log of the primary container" {
  ready=$(k1 get deploy pong-processor -n log-stream -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)
  logs=$(k1 logs deploy/pong-processor -c sidecar -n log-stream --tail=5 2>/dev/null | grep -c "pong processed" || true)
  echo "ready=$ready log_lines=$logs"
  check 1 test "$ready" = "1" -a "$logs" -ge 1
}

# ------------------------------------------------------------------ 3 (6 points)
@test "3.1 package cri-dockerd is installed" {
  r=$(rsh cluster4 <<'EOF' || true
dpkg -s cri-dockerd 2>/dev/null | grep -q '^Status: install ok installed' && echo yes || echo no
EOF
)
  echo "installed=$r"
  check 2 test "$r" = "yes"
}
@test "3.2 cri-docker service and socket are enabled" {
  r=$(rsh cluster4 <<'EOF' || true
a=$(systemctl is-enabled cri-docker.service 2>/dev/null)
b=$(systemctl is-enabled cri-docker.socket 2>/dev/null)
[ "$a" = "enabled" ] && [ "$b" = "enabled" ] && echo yes || echo "no service=$a socket=$b"
EOF
)
  echo "$r"
  check 1 test "$r" = "yes"
}
@test "3.3 cri-docker service and socket are active" {
  r=$(rsh cluster4 <<'EOF' || true
a=$(systemctl is-active cri-docker.service 2>/dev/null)
b=$(systemctl is-active cri-docker.socket 2>/dev/null)
[ "$a" = "active" ] && [ "$b" = "active" ] && echo yes || echo "no service=$a socket=$b"
EOF
)
  echo "$r"
  check 1 test "$r" = "yes"
}
@test "3.4 sysctl parameters are persisted" {
  r=$(rsh cluster4 <<'EOF' || true
n=0
for key in 'net\.bridge\.bridge-nf-call-iptables' 'net\.ipv6\.conf\.all\.forwarding' 'net\.ipv4\.ip_forward'; do
  if cat /etc/sysctl.conf /etc/sysctl.d/*.conf 2>/dev/null | grep -qE "^[[:space:]]*${key}[[:space:]]*=[[:space:]]*1[[:space:]]*$"; then n=$((n+1)); fi
done
echo $n
EOF
)
  echo "persisted_keys=$r"
  check 1 test "$r" = "3"
}
@test "3.5 sysctl parameters are applied" {
  r=$(rsh cluster4 <<'EOF' || true
a=$(sysctl -n net.bridge.bridge-nf-call-iptables 2>/dev/null)
b=$(sysctl -n net.ipv6.conf.all.forwarding 2>/dev/null)
c=$(sysctl -n net.ipv4.ip_forward 2>/dev/null)
[ "$a" = "1" ] && [ "$b" = "1" ] && [ "$c" = "1" ] && echo yes || echo "no bridge=$a ipv6=$b ipv4=$c"
EOF
)
  echo "$r"
  check 1 test "$r" = "yes"
}

# ------------------------------------------------------------------ 4 (7 points)
@test "4.1 both nodes of cluster2 are Ready" {
  total=$(k2 get nodes --no-headers 2>/dev/null | wc -l || true)
  ready=$(k2 get nodes --no-headers 2>/dev/null | grep -cw Ready || true)
  echo "nodes=$total ready=$ready"
  check 2 test "$total" = "2" -a "$ready" = "2"
}
@test "4.2 coredns Pods are Running" {
  total=$(k2 get pods -n kube-system -l k8s-app=kube-dns --no-headers 2>/dev/null | wc -l || true)
  running=$(k2 get pods -n kube-system -l k8s-app=kube-dns --no-headers 2>/dev/null | grep -c ' Running' || true)
  echo "coredns=$total running=$running"
  check 1 test "$total" -ge 1 -a "$total" = "$running"
}
@test "4.3 Calico (NetworkPolicy capable CNI) is running on every node" {
  nodes=$(k2 get nodes --no-headers 2>/dev/null | wc -l || true)
  ready=$(k2 get pods -n kube-system -l k8s-app=calico-node -o json 2>/dev/null | jq '[.items[]|select(.status.phase=="Running" and ([.status.containerStatuses[]?.ready]|all))]|length' || true)
  echo "nodes=$nodes calico-node ready=$ready"
  check 2 test "$nodes" -ge 1 -a "$nodes" = "$ready"
}
@test "4.4 Calico IPPool CIDR equals the cluster Pod CIDR 10.244.0.0/16" {
  pool=$(k2 get ippools.crd.projectcalico.org -o jsonpath='{.items[*].spec.cidr}' 2>/dev/null || true)
  echo "ippool=$pool"
  check 2 test "$pool" = "10.244.0.0/16"
}

# ------------------------------------------------------------------ 5 (4 points)
@test "5.1 cm-resources.yaml contains the cert-manager CRDs in the default kubectl format" {
  f=$HOME_DIR/cm-resources.yaml
  expected=$(k1 get crd --no-headers 2>/dev/null | grep -c 'cert-manager.io' || true)
  got=$(grep -c 'cert-manager.io' $f 2>/dev/null || true)
  yaml=$(grep -cE '^(apiVersion|kind):' $f 2>/dev/null || true)
  echo "expected=$expected got=$got yaml_lines=$yaml"
  check 2 test "$expected" -ge 1 -a "$expected" = "$got" -a "$yaml" = "0"
}
@test "5.2 cm-subject.yaml contains the documentation of Certificate spec.subject" {
  f=$HOME_DIR/cm-subject.yaml
  kind=$(grep -cE 'KIND:[[:space:]]+Certificate$' $f 2>/dev/null || true)
  field=$(grep -cE 'FIELD:[[:space:]]+subject' $f 2>/dev/null || true)
  echo "kind=$kind field=$field"
  check 2 test "$kind" -ge 1 -a "$field" -ge 1
}

# ------------------------------------------------------------------ 6 (8 points)
@test "6.1 Gateway pong-gateway uses GatewayClass nginx" {
  gc=$(k1 get gateway pong-gateway -n gw-migrate -o jsonpath='{.spec.gatewayClassName}' 2>/dev/null || true)
  echo "gatewayClassName=$gc"
  check 1 test "$gc" = "nginx"
}
@test "6.2 Gateway has an HTTPS listener for gw.pong.k8s.local with the TLS secret of the Ingress" {
  r=$(k1 get gateway pong-gateway -n gw-migrate -o json 2>/dev/null | jq -r '[.spec.listeners[]|select(.protocol=="HTTPS" and .hostname=="gw.pong.k8s.local")|.tls.certificateRefs[0].name]|first' || true)
  echo "tls secret=$r"
  check 1 test "$r" = "pong-tls"
}
@test "6.3 HTTPRoute pong-route is attached to pong-gateway for gw.pong.k8s.local" {
  p=$(k1 get httproute pong-route -n gw-migrate -o jsonpath='{.spec.parentRefs[*].name}' 2>/dev/null || true)
  h=$(k1 get httproute pong-route -n gw-migrate -o jsonpath='{.spec.hostnames[*]}' 2>/dev/null || true)
  echo "parent=$p hostnames=$h"
  check 1 test "$p" = "pong-gateway" -a "$h" = "gw.pong.k8s.local"
}
@test "6.4 HTTPRoute rules match the Ingress rules" {
  r=$(k1 get httproute pong-route -n gw-migrate -o json 2>/dev/null | jq -r '[.spec.rules[]|"\(.matches[0].path.value // "/")=\(.backendRefs[0].name):\(.backendRefs[0].port)"]|sort|join(",")' || true)
  echo "rules=$r"
  check 1 test "$r" = "/=pong-web:80,/api=pong-api:8080"
}
@test "6.5 Gateway is Programmed" {
  s=$(k1 get gateway pong-gateway -n gw-migrate -o json 2>/dev/null | jq -r '.status.conditions[]?|select(.type=="Programmed")|.status' || true)
  echo "programmed=$s"
  check 1 test "$s" = "True"
}
@test "6.6 Ingress pong-ing is deleted" {
  c=$(k1 get ingress -n gw-migrate --no-headers 2>/dev/null | grep -c '^pong-ing' || true)
  echo "ingress count=$c"
  check 1 test "$c" = "0"
}
@test "6.7 curl https://gw.pong.k8s.local reaches pong-web and pong-api" {
  port=$(k1 get svc pong-gateway-nginx -n gw-migrate -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || true)
  web=$(curl -sk --max-time 10 https://gw.pong.k8s.local:$port/ 2>/dev/null | grep -m1 '^Server Name:' | tr -d '\r' || true)
  api=$(curl -sk --max-time 10 https://gw.pong.k8s.local:$port/api 2>/dev/null | grep -m1 '^Server Name:' | tr -d '\r' || true)
  echo "port=$port /=$web /api=$api"
  check 2 test "$web" = "Server Name: pong-web" -a "$api" = "Server Name: pong-api"
}

# ------------------------------------------------------------------ 7 (5 points)
@test "7.1 HPA pong-api targets Deployment pong-api" {
  r=$(k1 get hpa.v2.autoscaling pong-api -n autoscale -o jsonpath='{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}' 2>/dev/null || true)
  echo "target=$r"
  check 1 test "$r" = "Deployment/pong-api"
}
@test "7.2 HPA replicas range is 1-4" {
  r=$(k1 get hpa.v2.autoscaling pong-api -n autoscale -o jsonpath='{.spec.minReplicas}-{.spec.maxReplicas}' 2>/dev/null || true)
  echo "range=$r"
  check 1 test "$r" = "1-4"
}
@test "7.3 HPA metric is CPU averageUtilization 50" {
  r=$(k1 get hpa.v2.autoscaling pong-api -n autoscale -o json 2>/dev/null | jq -r '.spec.metrics[]?|select(.type=="Resource" and .resource.name=="cpu")|"\(.resource.target.type)=\(.resource.target.averageUtilization)"' || true)
  echo "metric=$r"
  check 2 test "$r" = "Utilization=50"
}
@test "7.4 HPA scaleDown stabilizationWindowSeconds is 30" {
  r=$(k1 get hpa.v2.autoscaling pong-api -n autoscale -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}' 2>/dev/null || true)
  echo "window=$r"
  check 1 test "$r" = "30"
}

# ------------------------------------------------------------------ 8 (5 points)
@test "8.1 PriorityClass high-user-prio has value max-1 of the user-defined classes" {
  max=$(k1 get priorityclass -o json 2>/dev/null | jq '[.items[]|select(.metadata.name|startswith("system-")|not)|select(.metadata.name!="high-user-prio")|.value]|max' || true)
  v=$(k1 get priorityclass high-user-prio -o jsonpath='{.value}' 2>/dev/null || true)
  echo "max=$max high-user-prio=$v"
  check 2 test -n "$max" -a -n "$v" -a "$v" = "$((max - 1))"
}
@test "8.2 Deployment pong-logger uses high-user-prio" {
  r=$(k1 get deploy pong-logger -n prio-work -o jsonpath='{.spec.template.spec.priorityClassName}' 2>/dev/null || true)
  echo "priorityClassName=$r"
  check 1 test "$r" = "high-user-prio"
}
@test "8.3 rollout of pong-logger is complete" {
  r=$(k1 get deploy pong-logger -n prio-work -o jsonpath='{.spec.template.spec.priorityClassName}/{.spec.replicas}/{.status.replicas}/{.status.updatedReplicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "priorityClassName/spec/status/updated/ready=$r"
  check 2 test "$r" = "high-user-prio/2/2/2/2"
}

# ------------------------------------------------------------------ 9 (5 points)
@test "9.1 Helm repo argo is added" {
  u=$(HELM_REPOSITORY_CONFIG=$HOME_DIR/.config/helm/repositories.yaml helm repo list -o json 2>/dev/null | jq -r '.[]|select(.name=="argo")|.url' || true)
  echo "url=$u"
  check 1 test "${u%/}" = "https://argoproj.github.io/argo-helm"
}
@test "9.2 rendered file is chart argo-cd 7.7.3" {
  c=$(grep -c 'helm.sh/chart: argo-cd-7.7.3' $HOME_DIR/argo-rendered.yaml 2>/dev/null || true)
  echo "chart label lines=$c"
  check 2 test "$c" -ge 1
}
@test "9.3 manifests are rendered for namespace argocd" {
  c=$(grep -c 'namespace: argocd' $HOME_DIR/argo-rendered.yaml 2>/dev/null || true)
  echo "namespace lines=$c"
  check 1 test "$c" -ge 1
}
@test "9.4 CRDs are not rendered" {
  size=$(wc -c < $HOME_DIR/argo-rendered.yaml 2>/dev/null || echo 0)
  crd=$(grep -c '^kind: CustomResourceDefinition' $HOME_DIR/argo-rendered.yaml 2>/dev/null || true)
  echo "size=$size crd=$crd"
  check 1 test "$size" -gt 1000 -a "$crd" = "0"
}

# ------------------------------------------------------------------ 10 (6 points)
@test "10.1 PVC pong-pvc is Bound to the existing PV (ReadWriteOnce, 250Mi)" {
  r=$(k1 get pvc pong-pvc -n db-recover -o jsonpath='{.status.phase}/{.spec.volumeName}/{.spec.accessModes[*]}/{.spec.resources.requests.storage}' 2>/dev/null || true)
  echo "pvc=$r"
  check 3 test "$r" = "Bound/pong-recovered-pv/ReadWriteOnce/250Mi"
}
@test "10.2 PVC uses the dedicated storageClassName manual" {
  r=$(k1 get pvc pong-pvc -n db-recover -o jsonpath='{.spec.storageClassName}' 2>/dev/null || true)
  echo "storageClassName=$r"
  check 1 test "$r" = "manual"
}
@test "10.3 Deployment pong-store mounts pong-pvc" {
  r=$(k1 get deploy pong-store -n db-recover -o jsonpath='{.spec.template.spec.volumes[*].persistentVolumeClaim.claimName}' 2>/dev/null || true)
  echo "claims=$r"
  check 1 test "$r" = "pong-pvc"
}
@test "10.4 Deployment pong-store is Running and Ready" {
  r=$(k1 get deploy pong-store -n db-recover -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r"
  check 1 test "$r" = "1/1"
}

# ------------------------------------------------------------------ 11 (4 points)
@test "11.1 StorageClass local-fast" {
  r=$(k1 get sc local-fast -o jsonpath='{.provisioner}/{.volumeBindingMode}' 2>/dev/null || true)
  echo "sc=$r"
  check 2 test "$r" = "rancher.io/local-path/WaitForFirstConsumer"
}
@test "11.2 local-fast is the only default StorageClass" {
  defaults=$(k1 get sc -o json 2>/dev/null | jq -r '[.items[]|select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true")|.metadata.name]|join(",")' || true)
  echo "defaults=$defaults"
  check 1 test "$defaults" = "local-fast"
}
@test "11.3 existing PVC and Deployment in sc-keep are not altered" {
  sc=$(k1 get pvc keep-data -n sc-keep -o jsonpath='{.spec.storageClassName}' 2>/dev/null || true)
  gen=$(k1 get deploy keep-app -n sc-keep -o jsonpath='{.metadata.generation}' 2>/dev/null || true)
  new=$(k1 get sc local-fast -o jsonpath='{.metadata.name}' 2>/dev/null || true)
  echo "pvc storageClassName=$sc deployment generation=$gen local-fast=$new"
  check 1 test "$new" = "local-fast" -a "$sc" = "local-path" -a "$gen" = "1"
}

# ------------------------------------------------------------------ 12 (5 points)
@test "12.1 Ingress echo-ing routes pong.example.org/echo to pong-echo-svc:8080" {
  r=$(k1 get ingress echo-ing -n rewrite-ns -o json 2>/dev/null | jq -r '"\(.spec.ingressClassName)|\(.spec.rules[0].host)|\(.spec.rules[0].http.paths[0].path)|\(.spec.rules[0].http.paths[0].pathType)|\(.spec.rules[0].http.paths[0].backend.service.name):\(.spec.rules[0].http.paths[0].backend.service.port.number)"' || true)
  echo "ingress=$r"
  check 2 test "$r" = "nginx|pong.example.org|/echo|Prefix|pong-echo-svc:8080"
}
@test "12.2 Ingress has the rewrite-target annotation" {
  r=$(k1 get ingress echo-ing -n rewrite-ns -o json 2>/dev/null | jq -r '.metadata.annotations["nginx.ingress.kubernetes.io/rewrite-target"]' || true)
  echo "rewrite-target=$r"
  check 1 test "$r" = "/"
}
@test "12.3 curl http://pong.example.org:30080/echo returns 200" {
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 http://pong.example.org:30080/echo || true)
  echo "http_code=$code"
  check 2 test "$code" = "200"
}

# ------------------------------------------------------------------ 13 (5 points)
@test "13.1 only one NetworkPolicy exists in back-tier" {
  n=$(k1 get netpol -n back-tier --no-headers 2>/dev/null | wc -l || true)
  echo "policies=$n"
  check 1 test "$n" = "1"
}
@test "13.2 the applied NetworkPolicy is the least permissive candidate" {
  r=$(k1 get netpol -n back-tier -o json 2>/dev/null | jq -r '
    .items | map(select(.metadata.name=="allow-ping-front-only"
      and .spec.podSelector.matchLabels.app=="pong-back"
      and ((.spec.policyTypes // ["Ingress"]) | index("Ingress") != null)
      and (.spec.ingress | length) == 1
      and (.spec.ingress[0].from | length) == 1
      and .spec.ingress[0].from[0].namespaceSelector.matchLabels["kubernetes.io/metadata.name"]=="front-tier"
      and .spec.ingress[0].from[0].podSelector.matchLabels.app=="ping-front"
      and (.spec.ingress[0].ports | length) == 1
      and .spec.ingress[0].ports[0].port==8080
      and (.spec.ingress[0].ports[0].protocol // "TCP")=="TCP")) | length' || true)
  echo "matching policies=$r"
  check 3 test "$r" = "1"
}
@test "13.3 files in netpol-candidates are not modified" {
  r=$(cd $HOME_DIR/netpol-candidates 2>/dev/null && sha256sum -c /var/work/tests/netpol-candidates.sha256 >/dev/null 2>&1 && echo yes || echo no)
  n=$(k1 get netpol -n back-tier --no-headers 2>/dev/null | wc -l || true)
  echo "unchanged=$r policies=$n"
  check 1 test "$r" = "yes" -a "$n" -ge 1
}

# ------------------------------------------------------------------ 14 (7 points)
@test "14.1 all 3 Pods of pong-portal are Running and Ready" {
  r=$(k3 get deploy pong-portal -n tight-node -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r"
  check 2 test "$r" = "3/3"
}
@test "14.2 initContainer and container have identical new requests" {
  r=$(k3 get deploy pong-portal -n tight-node -o json 2>/dev/null | jq -r '.spec.template.spec as $s | if ($s.initContainers[0].resources.requests == $s.containers[0].resources.requests and $s.containers[0].resources.requests.cpu != null and $s.containers[0].resources.requests.cpu != "800m" and $s.containers[0].resources.requests.memory != null) then "yes" else "no" end' || true)
  echo "identical=$r"
  check 2 test "$r" = "yes"
}
@test "14.3 requests split the free node resources evenly across 3 Pods" {
  r=$(python3 - <<'PY' || true
import json, subprocess

def kc(*a):
    return json.loads(subprocess.check_output(
        ["kubectl", "--context", "cluster3-admin@cluster3", "--request-timeout=20s"] + list(a) + ["-o", "json"]))

def cpu(v):
    v = str(v)
    return float(v[:-1]) if v.endswith("m") else float(v) * 1000

UNITS = [("Ki", 1 / 1024), ("Mi", 1), ("Gi", 1024), ("Ti", 1024 * 1024), ("k", 1000 / 1048576), ("M", 1e6 / 1048576), ("G", 1e9 / 1048576)]

def mem(v):
    v = str(v)
    for u, m in UNITS:
        if v.endswith(u):
            return float(v[:-len(u)]) * m
    return float(v) / 1048576

node = kc("get", "node")["items"][0]
alloc = node["status"]["allocatable"]
ac, am = cpu(alloc["cpu"]), mem(alloc["memory"])
oc = om = 0.0
for p in kc("get", "pods", "-A")["items"]:
    if p["metadata"]["namespace"] == "tight-node":
        continue
    if p["status"].get("phase") in ("Succeeded", "Failed"):
        continue
    if p["spec"].get("nodeName") != node["metadata"]["name"]:
        continue
    for c in p["spec"]["containers"]:
        r = c.get("resources", {}).get("requests", {})
        oc += cpu(r.get("cpu", 0))
        om += mem(r.get("memory", 0))
fc, fm = ac - oc, am - om
d = kc("get", "deploy", "pong-portal", "-n", "tight-node")
r = d["spec"]["template"]["spec"]["containers"][0]["resources"]["requests"]
rc, rm = cpu(r["cpu"]), mem(r["memory"])
ok = fc * 0.5 <= 3 * rc <= fc and fm * 0.5 <= 3 * rm <= fm
print("ok" if ok else "bad free=%.0fm/%.0fMi request=%.0fm/%.0fMi" % (fc, fm, rc, rm))
PY
)
  echo "$r"
  check 2 test "$r" = "ok"
}
@test "14.4 Pods have the QoS class Guaranteed (limits equal to requests)" {
  r=$(k3 get deploy pong-portal -n tight-node -o json 2>/dev/null | jq -r '.spec.template.spec as $s | [$s.initContainers[0], $s.containers[0]] | if all(.resources.requests != null and .resources.requests == .resources.limits and .resources.requests.cpu != "800m" and .resources.requests.memory != null) then "yes" else "no" end' || true)
  q=$(k3 get pods -n tight-node -o jsonpath='{.items[*].status.qosClass}' 2>/dev/null || true)
  echo "requests==limits=$r qos=$q"
  check 1 test "$r" = "yes" -a "$q" = "Guaranteed Guaranteed Guaranteed"
}

# ------------------------------------------------------------------ 15 (9 points)
@test "15.1 kubectl works again (API server is reachable)" {
  n=$(k5 get nodes --no-headers 2>/dev/null | grep -cw Ready || true)
  echo "ready nodes=$n"
  check 2 test "$n" -ge 1
}
@test "15.2 kube-apiserver uses the correct etcd endpoint and is Ready" {
  r=$(k5 get pods -n kube-system -l component=kube-apiserver -o json 2>/dev/null | jq -r '.items[0] | "\([.spec.containers[0].command[]|select(startswith("--etcd-servers="))]|first)|\(.status.containerStatuses[0].ready)"' || true)
  echo "apiserver=$r"
  check 3 test "$r" = "--etcd-servers=https://127.0.0.1:2379|true"
}
@test "15.3 kube-scheduler is Running and Ready" {
  r=$(k5 get pods -n kube-system -l component=kube-scheduler -o jsonpath='{.items[0].status.phase}/{.items[0].status.containerStatuses[0].ready}' 2>/dev/null || true)
  echo "scheduler=$r"
  check 2 test "$r" = "Running/true"
}
@test "15.4 kube-scheduler CPU request is reasonable" {
  v=$(k5 get pods -n kube-system -l component=kube-scheduler -o jsonpath='{.items[0].spec.containers[0].resources.requests.cpu}' 2>/dev/null || true)
  m=$(case "$v" in *m) echo "${v%m}";; "") echo 999999;; *) echo "$((v * 1000))";; esac)
  echo "cpu request=$v"
  check 1 test "$m" -le 500
}
@test "15.5 all kube-system Pods are Running" {
  bad=$(k5 get pods -n kube-system --no-headers 2>/dev/null | grep -vc ' Running' || true)
  total=$(k5 get pods -n kube-system --no-headers 2>/dev/null | wc -l || true)
  echo "total=$total not_running=$bad"
  check 1 test "$total" -ge 1 -a "$bad" = "0"
}

# ------------------------------------------------------------------ 16 (5 points)
@test "16.1 ClusterRole controller-creator-role allows only create on deployments, statefulsets, daemonsets" {
  r=$(k1 get clusterrole controller-creator-role -o json 2>/dev/null | jq -r '(.rules|length|tostring) + "|" + ([.rules[].verbs[]]|unique|join(",")) + "|" + ([.rules[].resources[]]|unique|join(",")) + "|" + ([.rules[].apiGroups[]]|unique|join(","))' || true)
  echo "role=$r"
  check 2 test "$r" = "1|create|daemonsets,deployments,statefulsets|apps"
}
@test "16.2 ServiceAccount automation-token exists in rbac-team" {
  r=$(k1 get sa automation-token -n rbac-team -o jsonpath='{.metadata.name}' 2>/dev/null || true)
  echo "sa=$r"
  check 1 test "$r" = "automation-token"
}
@test "16.3 RoleBinding binds the ClusterRole to the ServiceAccount only in rbac-team" {
  rb=$(k1 get rolebinding -n rbac-team -o json 2>/dev/null | jq -r '[.items[]|select(.roleRef.kind=="ClusterRole" and .roleRef.name=="controller-creator-role" and ([.subjects[]?|select(.kind=="ServiceAccount" and .name=="automation-token" and (.namespace // "rbac-team")=="rbac-team")]|length)==1)]|length' || true)
  crb=$(k1 get clusterrolebinding -o json 2>/dev/null | jq -r '[.items[]|select(.roleRef.name=="controller-creator-role")]|length' || true)
  echo "rolebindings=$rb clusterrolebindings=$crb"
  check 1 test "$rb" = "1" -a "$crb" = "0"
}
@test "16.4 effective permissions of the ServiceAccount" {
  sa="system:serviceaccount:rbac-team:automation-token"
  a=$(k1 auth can-i create deployments.apps -n rbac-team --as=$sa 2>/dev/null || true)
  b=$(k1 auth can-i create statefulsets.apps -n rbac-team --as=$sa 2>/dev/null || true)
  c=$(k1 auth can-i create daemonsets.apps -n rbac-team --as=$sa 2>/dev/null || true)
  d=$(k1 auth can-i delete deployments.apps -n rbac-team --as=$sa 2>/dev/null || true)
  e=$(k1 auth can-i create deployments.apps -n default --as=$sa 2>/dev/null || true)
  echo "create deploy=$a sts=$b ds=$c delete=$d create in default=$e"
  check 1 test "$a" = "yes" -a "$b" = "yes" -a "$c" = "yes" -a "$d" = "no" -a "$e" = "no"
}

# ------------------------------------------------------------------ 17 (8 points)
@test "17.1 ConfigMap nginx-tls-cm allows TLSv1.2 and TLSv1.3" {
  r=$(k1 get cm nginx-tls-cm -n pong-tls-static -o jsonpath='{.data.nginx\.conf}' 2>/dev/null | tls_versions || true)
  echo "tls versions=$r"
  check 2 test "$r" = "TLSv1.2 TLSv1.3"
}
@test "17.2 ConfigMap nginx-tls-cm is immutable" {
  r=$(k1 get cm nginx-tls-cm -n pong-tls-static -o jsonpath='{.immutable}' 2>/dev/null || true)
  echo "immutable=$r"
  check 1 test "$r" = "true"
}
@test "17.3 static.pong.local resolves to the Service IP in /etc/hosts" {
  ip=$(k1 get svc pong-tls-svc -n pong-tls-static -o jsonpath='{.spec.clusterIP}' 2>/dev/null || true)
  node=$(rsh cluster1 <<'EOF' || true
getent hosts static.pong.local | awk '{print $1}' | head -n1
EOF
)
  local_ip=$(getent hosts static.pong.local | awk '{print $1}' | head -n1 || true)
  match=no
  if [ -n "$ip" ] && { [ "$ip" = "$node" ] || [ "$ip" = "$local_ip" ]; }; then match=yes; fi
  echo "service ip=$ip node hosts=$node workstation hosts=$local_ip"
  check 2 test "$match" = "yes"
}
@test "17.4 pong-tls-proxy runs with the updated configuration" {
  ready=$(k1 get deploy pong-tls-proxy -n pong-tls-static -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)
  conf=$(k1 exec deploy/pong-tls-proxy -n pong-tls-static -- cat /etc/nginx/nginx.conf 2>/dev/null | tls_versions || true)
  echo "ready=$ready running config=$conf"
  check 1 test "$ready" = "1" -a "$conf" = "TLSv1.2 TLSv1.3"
}
@test "17.5 TLSv1.2 handshake to the proxy works (curl --tls-max 1.2 from the node)" {
  ip=$(k1 get svc pong-tls-svc -n pong-tls-static -o jsonpath='{.spec.clusterIP}' 2>/dev/null || true)
  r=$(rsh cluster1 <<EOF || true
curl -sk --tls-max 1.2 --max-time 10 --resolve static.pong.local:443:$ip -o /dev/null -w '%{http_code}' https://static.pong.local
EOF
)
  echo "http_code=$r"
  check 2 test "$r" = "200"
}
