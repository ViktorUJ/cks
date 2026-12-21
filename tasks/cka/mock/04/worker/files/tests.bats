#!/usr/bin/env bats
# CKA mock exam 04: automatic checks. The maximum score is 100 points.
export KUBECONFIG=/home/ubuntu/.kube/_config
C1="cluster1-admin@cluster1"
C2="cluster2-admin@cluster2"
C3="cluster3-admin@cluster3"
C4="cluster4-admin@cluster4"
C5="cluster5-admin@cluster5"
ALL=/var/work/tests/result/all
OK=/var/work/tests/result/ok
HOME_DIR=/home/ubuntu

# kubectl shortcuts for every cluster
k1() { kubectl --context $C1 --request-timeout=20s "$@"; }
k2() { kubectl --context $C2 --request-timeout=20s "$@"; }
k3() { kubectl --context $C3 --request-timeout=20s "$@"; }
k4() { kubectl --context $C4 --request-timeout=20s "$@"; }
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

# ------------------------------------------------------------------ 1 (8 points)
@test "1.1 control-plane node cp-main-01 is Ready and runs kubelet v1.37.4" {
  v=$(k2 get node cp-main-01 -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null || true)
  r=$(k2 get node cp-main-01 -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null || true)
  echo "version=$v ready=$r"
  check 3 test "$v" = "v1.37.4" -a "$r" = "True"
}
@test "1.2 control-plane components run v1.37.4" {
  n=$(k2 get pods -n kube-system -l tier=control-plane -o json 2>/dev/null | jq '[.items[]|select(.metadata.name|test("^kube-(apiserver|controller-manager|scheduler)"))|select(.spec.containers[0].image|endswith(":v1.37.4"))]|length' || true)
  echo "components on v1.37.4=$n"
  check 2 test "$n" = "3"
}
@test "1.3 cp-main-01 is uncordoned" {
  v=$(k2 get node cp-main-01 -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null || true)
  u=$(k2 get node cp-main-01 -o jsonpath='{.spec.unschedulable}' 2>/dev/null || true)
  echo "version=$v unschedulable=$u"
  check 1 test "$v" = "v1.37.4" -a -z "$u"
}
@test "1.4 worker nodes are untouched (v1.36.8)" {
  v=$(k2 get node cp-main-01 -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null || true)
  w=$(k2 get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[*].status.nodeInfo.kubeletVersion}' 2>/dev/null || true)
  echo "cp=$v workers=$w"
  check 1 test "$v" = "v1.37.4" -a "$w" = "v1.36.8 v1.36.8"
}
@test "1.5 kubeadm, kubelet and kubectl packages are 1.37.4-1.1 on cp-main-01" {
  r=$(rsh cp-main-01 <<'EOF' || true
dpkg-query -W -f='${Package}=${Version}\n' kubeadm kubelet kubectl | sort | tr '\n' ' '
EOF
)
  echo "$r"
  check 1 test "$r" = "kubeadm=1.37.4-1.1 kubectl=1.37.4-1.1 kubelet=1.37.4-1.1 "
}

# ------------------------------------------------------------------ 2 (8 points)
@test "2.1 snapshot /srv/snapshots/etcd-current.db is a valid etcd snapshot" {
  r=$(rsh cluster3 <<'EOF' || true
sudo etcdutl snapshot status /srv/snapshots/etcd-current.db -w json 2>/dev/null | jq -r '.revision' 2>/dev/null
EOF
)
  echo "revision=$r"
  check 2 test -n "$r" -a "$r" != "null"
}
@test "2.2 golden snapshot is restored into /var/lib/etcd-from-golden" {
  r=$(rsh cluster3 <<'EOF' || true
sudo test -d /var/lib/etcd-from-golden/member && echo yes || echo no
EOF
)
  echo "member dir=$r"
  check 1 test "$r" = "yes"
}
@test "2.3 etcd static Pod uses /var/lib/etcd-from-golden" {
  r=$(rsh cluster3 <<'EOF' || true
sudo grep -c 'path: /var/lib/etcd-from-golden' /etc/kubernetes/manifests/etcd.yaml
EOF
)
  echo "hostPath lines=$r"
  check 2 test "$r" -ge 1
}
@test "2.4 Deployment golden-app is back and its Pods are Running" {
  r=$(k3 get deploy golden-app -n golden-state -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r"
  check 2 test "$r" = "2/2"
}
@test "2.5 cluster3 is healthy after the restore" {
  r=$(rsh cluster3 <<'EOF' || true
sudo grep -c 'path: /var/lib/etcd-from-golden' /etc/kubernetes/manifests/etcd.yaml
EOF
)
  n=$(k3 get nodes --no-headers 2>/dev/null | grep -cw Ready || true)
  e=$(k3 get pods -n kube-system -l component=etcd -o jsonpath='{.items[0].status.phase}' 2>/dev/null || true)
  echo "restored=$r ready nodes=$n etcd=$e"
  check 1 test "$r" -ge 1 -a "$n" = "1" -a "$e" = "Running"
}

# ------------------------------------------------------------------ 3 (5 points)
@test "3.1 production overlay sets namespace, image tag and replicas" {
  out=$(kubectl kustomize $HOME_DIR/kustomize-app/overlays/production 2>/dev/null || true)
  ns=$(echo "$out" | grep -c 'namespace: pong-prod-kustom' || true)
  rep=$(echo "$out" | grep -c 'replicas: 3' || true)
  img=$(echo "$out" | grep -c 'image: viktoruj/ping_pong:latest' || true)
  echo "namespace=$ns replicas=$rep image=$img"
  check 2 test "$ns" -ge 1 -a "$rep" = "1" -a "$img" = "1"
}
@test "3.2 rendered-kustom.yaml is the rendered overlay" {
  j=$(kubectl apply --dry-run=client -f $HOME_DIR/rendered-kustom.yaml -o json 2>/dev/null | jq -c '[.. | objects | select(.kind? == "Deployment" and .metadata.name? == "pong-svc-app")] | map({ns: .metadata.namespace, r: .spec.replicas, i: .spec.template.spec.containers[0].image}) | .[0]' 2>/dev/null || true)
  svc=$(kubectl apply --dry-run=client -f $HOME_DIR/rendered-kustom.yaml -o json 2>/dev/null | jq '[.. | objects | select(.kind? == "Service" and .metadata.name? == "pong-svc-app" and .metadata.namespace? == "pong-prod-kustom")] | length' 2>/dev/null || true)
  echo "deployment=$j service_in_namespace=$svc"
  check 1 test "$j" = '{"ns":"pong-prod-kustom","r":3,"i":"viktoruj/ping_pong:latest"}' -a "$svc" = "1"
}
@test "3.3 Deployment pong-svc-app runs 3 replicas with the latest tag" {
  r=$(k1 get deploy pong-svc-app -n pong-prod-kustom -o jsonpath='{.status.readyReplicas}/{.spec.template.spec.containers[0].image}' 2>/dev/null || true)
  echo "ready/image=$r"
  check 2 test "$r" = "3/viktoruj/ping_pong:latest"
}

# ------------------------------------------------------------------ 4 (7 points)
@test "4.1 HTTPRoute pong-split-route is attached to edge-gw for split.pong.k8s.local" {
  p=$(k1 get httproute pong-split-route -n gw-split -o jsonpath='{.spec.parentRefs[*].name}' 2>/dev/null || true)
  h=$(k1 get httproute pong-split-route -n gw-split -o jsonpath='{.spec.hostnames[*]}' 2>/dev/null || true)
  echo "parent=$p hostnames=$h"
  check 1 test "$p" = "edge-gw" -a "$h" = "split.pong.k8s.local"
}
@test "4.2 header X-Canary: always goes to pong-canary-svc:8080 only" {
  r=$(k1 get httproute pong-split-route -n gw-split -o json 2>/dev/null | jq -r '[.spec.rules[]|select(any(.matches[]?; any(.headers[]?; (.name|ascii_downcase)=="x-canary" and .value=="always")))|[.backendRefs[]|"\(.name):\(.port)"]|join(",")]|join(";")' || true)
  echo "canary rule=$r"
  check 2 test "$r" = "pong-canary-svc:8080"
}
@test "4.3 default rule splits traffic 80 percent stable and 20 percent canary" {
  r=$(k1 get httproute pong-split-route -n gw-split -o json 2>/dev/null | jq -r '
    [.spec.rules[]|select(any(.matches[]?; any(.headers[]?; true))|not)|.backendRefs] | first // []
    | (map(select(.name=="pong-stable-svc" and .port==8080))|first|.weight // 1) as $s
    | (map(select(.name=="pong-canary-svc" and .port==8080))|first|.weight // 1) as $c
    | if (length==2 and ($s*20)==($c*80)) then "80/20" else "no" end' || true)
  echo "default rule ratio=$r"
  check 2 test "$r" = "80/20"
}
@test "4.4 requests with the header X-Canary: always reach the canary" {
  np=$(k1 get svc -n gw-split -o jsonpath='{.items[?(@.spec.type=="NodePort")].spec.ports[0].nodePort}' 2>/dev/null || true)
  n=0
  for i in 1 2 3 4 5; do
    if curl -s --max-time 5 -H 'X-Canary: always' http://split.pong.k8s.local:$np/ 2>/dev/null | grep -q 'Server Name: pong-canary'; then n=$((n+1)); fi
  done
  echo "nodePort=$np canary answers=$n/5"
  check 2 test "$n" = "5"
}

# ------------------------------------------------------------------ 5 (8 points)
@test "5.1 node of cluster5 is Ready" {
  r=$(k5 get nodes --no-headers 2>/dev/null | grep -cw Ready || true)
  echo "ready nodes=$r"
  check 5 test "$r" = "1"
}
@test "5.2 kubelet is active and enabled" {
  r=$(rsh cluster5 <<'EOF' || true
a=$(systemctl is-active kubelet 2>/dev/null)
b=$(systemctl is-enabled kubelet 2>/dev/null)
echo "$a/$b"
EOF
)
  echo "kubelet=$r"
  check 2 test "$r" = "active/enabled"
}
@test "5.3 clientCAFile in the kubelet config points to an existing file" {
  r=$(rsh cluster5 <<'EOF' || true
f=$(sudo grep clientCAFile /var/lib/kubelet/config.yaml | awk '{print $2}')
test -f "$f" && echo yes || echo "no $f"
EOF
)
  echo "$r"
  check 1 test "$r" = "yes"
}

# ------------------------------------------------------------------ 6 (6 points)
@test "6.1 namespace pss-locked enforces the restricted Pod Security Standard" {
  r=$(k2 get ns pss-locked -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null || true)
  echo "enforce=$r"
  check 2 test "$r" = "restricted"
}
@test "6.2 Deployment pong-unhardened is Running in pss-locked" {
  r=$(k2 get deploy pong-unhardened -n pss-locked -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r"
  check 2 test "$r" = "1/1"
}
@test "6.3 Pod has the restricted securityContext" {
  r=$(k2 get pods -n pss-locked -l app=pong-unhardened -o json 2>/dev/null | jq -r '
    .items[0] as $p | $p.spec.containers[0] as $c
    | [ (($c.securityContext.runAsNonRoot // $p.spec.securityContext.runAsNonRoot) == true),
        (($c.securityContext.runAsUser // $p.spec.securityContext.runAsUser) == 1000),
        (($c.securityContext.seccompProfile.type // $p.spec.securityContext.seccompProfile.type) == "RuntimeDefault"),
        ($c.securityContext.allowPrivilegeEscalation == false),
        (($c.securityContext.capabilities.drop // []) | index("ALL") != null) ] | all' || true)
  echo "compliant=$r"
  check 2 test "$r" = "true"
}

# ------------------------------------------------------------------ 7 (4 points)
@test "7.1 node worker-special-01 has the taint ACCESS_LEVEL=approved:NoSchedule" {
  n=$(k2 get node worker-special-01 -o json 2>/dev/null | jq '[.spec.taints[]?|select(.key=="ACCESS_LEVEL" and .value=="approved" and .effect=="NoSchedule")]|length' || true)
  echo "taints=$n"
  check 1 test "$n" = "1"
}
@test "7.2 Pod approved-pong tolerates the taint" {
  n=$(k2 get pod approved-pong -n restricted-sched -o json 2>/dev/null | jq '[.spec.tolerations[]?|select(.key=="ACCESS_LEVEL" and ((.operator // "Equal")=="Equal" and .value=="approved" or .operator=="Exists") and ((.effect // "NoSchedule")=="NoSchedule"))]|length' || true)
  echo "tolerations=$n"
  check 1 test "$n" -ge 1
}
@test "7.3 Pod approved-pong runs on worker-special-01" {
  r=$(k2 get pod approved-pong -n restricted-sched -o jsonpath='{.status.phase}/{.spec.nodeName}' 2>/dev/null || true)
  echo "phase/node=$r"
  check 2 test "$r" = "Running/worker-special-01"
}

# ------------------------------------------------------------------ 8 (6 points)
@test "8.1 StorageClass retain-local-sc" {
  r=$(k1 get sc retain-local-sc -o jsonpath='{.provisioner}/{.volumeBindingMode}/{.reclaimPolicy}' 2>/dev/null || true)
  echo "sc=$r"
  check 2 test "$r" = "rancher.io/local-path/WaitForFirstConsumer/Retain"
}
@test "8.2 PVC claims-data is Bound (ReadWriteOnce, 500Mi, retain-local-sc)" {
  r=$(k1 get pvc claims-data -n durable-logs -o jsonpath='{.status.phase}/{.spec.storageClassName}/{.spec.accessModes[*]}/{.spec.resources.requests.storage}' 2>/dev/null || true)
  echo "pvc=$r"
  check 2 test "$r" = "Bound/retain-local-sc/ReadWriteOnce/500Mi"
}
@test "8.3 Pod pong-writer is Running and mounts the claim at /mnt/records" {
  r=$(k1 get pod pong-writer -n durable-logs -o json 2>/dev/null | jq -r '. as $p | ([$p.spec.containers[0].volumeMounts[]?|select(.mountPath=="/mnt/records")|.name]|first) as $v | if ($p.status.phase=="Running" and $v != null and ([$p.spec.volumes[]?|select(.name==$v and .persistentVolumeClaim.claimName=="claims-data")]|length)==1) then "yes" else "no" end' || true)
  echo "pod mounts claims-data at /mnt/records and Running=$r"
  check 1 test "$r" = "yes"
}
@test "8.4 file /mnt/records/verified.txt exists" {
  r=$(k1 exec pong-writer -n durable-logs -- test -f /mnt/records/verified.txt 2>/dev/null && echo yes || echo no)
  echo "exists=$r"
  check 1 test "$r" = "yes"
}

# ------------------------------------------------------------------ 9 (4 points)
@test "9.1 highest-cpu-pod.txt contains only a Pod name" {
  f=$HOME_DIR/highest-cpu-pod.txt
  ws=$(tr -d '\n' < $f 2>/dev/null | grep -c '[[:space:]]' || true)
  lines=$(wc -l < $f 2>/dev/null || echo 9)
  c=$(tr -d '\n' < $f 2>/dev/null || true)
  echo "content=$c whitespace_lines=$ws lines=$lines"
  check 1 test -n "$c" -a "$ws" = "0" -a "$lines" -le 1
}
@test "9.2 the Pod with label tier=compute-heavy and the highest CPU usage is written" {
  expected=$(k1 top pod -n cpu-audit -l tier=compute-heavy --sort-by=cpu --no-headers 2>/dev/null | head -n1 | awk '{print $1}' || true)
  c=$(tr -d '[:space:]' < $HOME_DIR/highest-cpu-pod.txt 2>/dev/null || true)
  echo "expected=$expected file=$c"
  check 3 test -n "$expected" -a "$expected" = "$c"
}

# ------------------------------------------------------------------ 10 (4 points)
@test "10.1 node worker-maint-02 is drained (unschedulable)" {
  u=$(k2 get node worker-maint-02 -o jsonpath='{.spec.unschedulable}' 2>/dev/null || true)
  echo "unschedulable=$u"
  check 1 test "$u" = "true"
}
@test "10.2 no workload Pods are left on worker-maint-02" {
  u=$(k2 get node worker-maint-02 -o jsonpath='{.spec.unschedulable}' 2>/dev/null || true)
  n=$(k2 get pods -A --field-selector spec.nodeName=worker-maint-02 -o json 2>/dev/null | jq '[.items[]|select((.metadata.ownerReferences[0].kind // "")!="DaemonSet")]|length' || echo 99)
  echo "unschedulable=$u workload pods=$n"
  check 1 test "$u" = "true" -a "$n" = "0"
}
@test "10.3 ready-node-count.txt contains the number of Ready nodes that are not cordoned" {
  u=$(k2 get node worker-maint-02 -o jsonpath='{.spec.unschedulable}' 2>/dev/null || true)
  live=$(k2 get nodes -o json 2>/dev/null | jq '[.items[]|select(any(.status.conditions[]; .type=="Ready" and .status=="True"))|select(.spec.unschedulable!=true)]|length' || true)
  c=$(tr -d '[:space:]' < $HOME_DIR/ready-node-count.txt 2>/dev/null || true)
  echo "unschedulable=$u live=$live file=$c"
  check 2 test "$u" = "true" -a "$live" = "2" -a "$c" = "2"
}

# ------------------------------------------------------------------ 11 (7 points)
@test "11.1 Service kube-dns has endpoints" {
  e=$(k4 get endpoints kube-dns -n kube-system -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null | wc -w || true)
  echo "endpoints=$e"
  check 2 test "$e" -ge 1
}
@test "11.2 Corefile serves the zone cluster.local" {
  r=$(k4 get cm coredns -n kube-system -o jsonpath='{.data.Corefile}' 2>/dev/null | grep -cE 'kubernetes cluster\.local( |$)' || true)
  echo "good lines=$r"
  check 2 test "$r" -ge 1
}
@test "11.3 coredns Pods are ready" {
  e=$(k4 get endpoints kube-dns -n kube-system -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null | wc -w || true)
  r=$(k4 get deploy coredns -n kube-system -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r endpoints=$e"
  check 1 test "$e" -ge 1 -a "$r" = "2/2"
}
@test "11.4 ping-probe resolves and reaches pong-target-svc" {
  r=$(k4 exec -n dns-lab ping-probe -- wget -qO- -T10 http://pong-target-svc.dns-lab.svc.cluster.local:8080 2>/dev/null | grep -m1 '^Server Name:' | tr -d '\r' || true)
  echo "answer=$r"
  check 2 test "$r" = "Server Name: pong-target"
}

# ------------------------------------------------------------------ 12 (6 points)
@test "12.1 Service pong-orders-svc has all 3 Pods as endpoints" {
  e=$(k1 get endpoints pong-orders-svc -n order-flow -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null | wc -w || true)
  echo "endpoints=$e"
  check 2 test "$e" = "3"
}
@test "12.2 Service pong-orders-svc port 80 -> targetPort 8080" {
  r=$(k1 get svc pong-orders-svc -n order-flow -o jsonpath='{.spec.ports[0].port}/{.spec.ports[0].targetPort}' 2>/dev/null || true)
  echo "port/targetPort=$r"
  check 1 test "$r" = "80/8080"
}
@test "12.3 NetworkPolicy allow-order-ingress allows only TCP 8080" {
  r=$(k1 get netpol allow-order-ingress -n order-flow -o json 2>/dev/null | jq -r '[.spec.ingress[].ports[]|"\(.protocol // "TCP"):\(.port)"]|join(",")' || true)
  echo "ports=$r"
  check 1 test "$r" = "TCP:8080"
}
@test "12.4 selectors of the NetworkPolicy are not widened" {
  r=$(k1 get netpol allow-order-ingress -n order-flow -o json 2>/dev/null | jq -r '
    if (.spec.podSelector.matchLabels.app=="pong-orders"
      and (.spec.ingress|length)==1 and (.spec.ingress[0].from|length)==1
      and .spec.ingress[0].from[0].namespaceSelector.matchLabels["kubernetes.io/metadata.name"]=="order-clients"
      and .spec.ingress[0].from[0].podSelector.matchLabels.role=="client"
      and .spec.ingress[0].ports[0].port==8080) then "yes" else "no" end' || true)
  d=$(k1 get netpol default-deny-ingress -n order-flow -o json 2>/dev/null | jq -r 'if (.spec.podSelector=={} and .spec.policyTypes==["Ingress"] and (.spec.ingress|length)==0) then "yes" else "no" end' || true)
  echo "unchanged selectors and port 8080=$r, default-deny intact=$d"
  [ "$d" = "yes" ] || r=no
  check 1 test "$r" = "yes"
}
@test "12.5 client reaches the Service, intruder is blocked by the policy" {
  c=$(k1 -n order-clients exec client -- curl --silent --max-time 5 pong-orders-svc.order-flow 2>/dev/null | grep -c "Server Name: pong-orders" || true)
  i=$(k1 -n order-clients exec intruder -- curl --silent --max-time 5 pong-orders-svc.order-flow 2>/dev/null | grep -c "Server Name" || true)
  echo "client ok=$c, intruder answers=$i"
  check 1 test "$c" = "1" -a "$i" = "0"
}

# ------------------------------------------------------------------ 13 (5 points)
@test "13.1 Helm release pong-prod is deployed in revision 2" {
  r=$(helm status pong-prod -n helm-apps --kube-context $C1 -o json 2>/dev/null | jq -r '"\(.info.status)/\(.version)"' || true)
  echo "status/revision=$r"
  check 2 test "$r" = "deployed/2"
}
@test "13.2 release values are replicaCount=3, image.tag=latest, env.SERVER_NAME=helm-v2" {
  r=$(helm get values pong-prod -n helm-apps --kube-context $C1 --all -o json 2>/dev/null | jq -r '"\(.replicaCount)/\(.image.tag)/\(.env.SERVER_NAME)"' || true)
  echo "values=$r"
  check 2 test "$r" = "3/latest/helm-v2"
}
@test "13.3 3 Pods of pong-prod are Running" {
  r=$(k1 get deploy pong-prod -n helm-apps -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r"
  check 1 test "$r" = "3/3"
}

# ------------------------------------------------------------------ 14 (5 points)
@test "14.1 Pod dual-pong has the containers pong-primary and pong-aux" {
  r=$(k1 get pod dual-pong -n health-check -o jsonpath='{.spec.containers[*].name}' 2>/dev/null || true)
  echo "containers=$r"
  check 1 test "$r" = "pong-primary pong-aux"
}
@test "14.2 pong-primary: image, environment and HTTP probes" {
  r=$(k1 get pod dual-pong -n health-check -o json 2>/dev/null | jq -r '.spec.containers[]|select(.name=="pong-primary")|
    if (.image=="viktoruj/ping_pong:latest"
      and ([.env[]|select(.name=="SRV_PORT" and .value=="8080")]|length)==1
      and ([.env[]|select(.name=="METRIC_PORT" and .value=="9091")]|length)==1
      and ([.env[]|select(.name=="SERVER_NAME" and .value=="primary")]|length)==1
      and .readinessProbe.httpGet.path=="/" and (.readinessProbe.httpGet.port|tostring)=="8080"
      and .livenessProbe.httpGet.path=="/" and (.livenessProbe.httpGet.port|tostring)=="8080") then "yes" else "no" end' || true)
  echo "pong-primary=$r"
  check 2 test "$r" = "yes"
}
@test "14.3 pong-aux: image and environment" {
  r=$(k1 get pod dual-pong -n health-check -o json 2>/dev/null | jq -r '.spec.containers[]|select(.name=="pong-aux")|
    if (.image=="viktoruj/ping_pong:alpine"
      and ([.env[]|select(.name=="SRV_PORT" and .value=="9090")]|length)==1
      and ([.env[]|select(.name=="METRIC_PORT" and .value=="9092")]|length)==1
      and ([.env[]|select(.name=="SERVER_NAME" and .value=="aux")]|length)==1) then "yes" else "no" end' || true)
  echo "pong-aux=$r"
  check 1 test "$r" = "yes"
}
@test "14.4 Pod dual-pong is Running and both containers are Ready" {
  r=$(k1 get pod dual-pong -n health-check -o jsonpath='{.status.phase}/{.status.containerStatuses[*].ready}' 2>/dev/null || true)
  echo "phase/ready=$r"
  check 1 test "$r" = "Running/true true"
}

# ------------------------------------------------------------------ 15 (5 points)
@test "15.1 PVC pong-data-pvc requests 300Mi and is Bound" {
  r=$(k1 get pvc pong-data-pvc -n quota-zone -o jsonpath='{.spec.resources.requests.storage}/{.status.phase}' 2>/dev/null || true)
  q=$(k1 get quota zone-quota -n quota-zone -o jsonpath='{.spec.hard.requests\.storage}' 2>/dev/null || true)
  echo "request/phase=$r quota=$q"
  check 2 test "$r" = "300Mi/Bound" -a "$q" = "400Mi"
}
@test "15.2 the PVC in use and the quota are not changed, the unused PVC is deleted" {
  uid=$(k1 get pvc pong-disk-pvc -n quota-zone -o jsonpath='{.metadata.uid}' 2>/dev/null || true)
  orig=$(k1 get pvc pong-disk-pvc -n quota-zone -o jsonpath='{.metadata.annotations.cka\.mock/original-uid}' 2>/dev/null || true)
  q=$(k1 get quota zone-quota -n quota-zone -o jsonpath='{.spec.hard.requests\.storage}' 2>/dev/null || true)
  old=$(k1 get pvc old-report-pvc -n quota-zone --no-headers 2>/dev/null | wc -l || true)
  d=$(k1 get pvc pong-data-pvc -n quota-zone --no-headers 2>/dev/null | wc -l || true)
  echo "pong-disk uid same=$([ -n "$uid" ] && [ "$uid" = "$orig" ] && echo yes || echo no) quota=$q old-report-pvc=$old pong-data-pvc=$d"
  check 1 test -n "$uid" -a "$uid" = "$orig" -a "$q" = "400Mi" -a "$old" = "0" -a "$d" = "1"
}
@test "15.3 pong-worker has requests and limits for CPU and memory" {
  r=$(k1 get deploy pong-worker -n quota-zone -o json 2>/dev/null | jq -r '[.spec.template.spec.containers[]|(.resources.requests.cpu and .resources.requests.memory and .resources.limits.cpu and .resources.limits.memory)]|all' || true)
  echo "resources set=$r"
  check 1 test "$r" = "true"
}
@test "15.4 Deployment pong-worker is running" {
  r=$(k1 get deploy pong-worker -n quota-zone -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null || true)
  echo "replicas/ready=$r"
  check 1 test "$r" = "2/2"
}

# ------------------------------------------------------------------ 16 (6 points)
@test "16.1 ConfigMap shield-nginx-conf allows only TLSv1.3" {
  r=$(k1 get cm shield-nginx-conf -n public-edge -o jsonpath='{.data.nginx\.conf}' 2>/dev/null | tls_versions || true)
  echo "tls versions=$r"
  check 2 test "$r" = "TLSv1.3"
}
@test "16.2 shield-proxy runs with the updated configuration" {
  ready=$(k1 get deploy shield-proxy -n public-edge -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)
  conf=$(k1 exec deploy/shield-proxy -n public-edge -- cat /etc/nginx/nginx.conf 2>/dev/null | tls_versions || true)
  echo "ready=$ready running config=$conf"
  check 1 test "$ready" = "1" -a "$conf" = "TLSv1.3"
}
@test "16.3 TLSv1.2 handshake to the Service fails" {
  ip=$(k1 get svc shield-svc -n public-edge -o jsonpath='{.spec.clusterIP}' 2>/dev/null || true)
  r=$(rsh cluster1 <<EOF || true
curl -sk --tls-max 1.2 --max-time 10 -o /dev/null -w '%{http_code}' https://$ip
EOF
)
  conf=$(k1 get cm shield-nginx-conf -n public-edge -o jsonpath='{.data.nginx\.conf}' 2>/dev/null | tls_versions || true)
  echo "http_code=$r config=$conf"
  check 1 test "$r" = "000" -a "$conf" = "TLSv1.3"
}
@test "16.4 TLSv1.3 handshake to the Service works" {
  ip=$(k1 get svc shield-svc -n public-edge -o jsonpath='{.spec.clusterIP}' 2>/dev/null || true)
  r=$(rsh cluster1 <<EOF || true
curl -sk --tlsv1.3 --max-time 10 -o /dev/null -w '%{http_code}' https://$ip
EOF
)
  conf=$(k1 get cm shield-nginx-conf -n public-edge -o jsonpath='{.data.nginx\.conf}' 2>/dev/null | tls_versions || true)
  echo "http_code=$r config=$conf"
  check 2 test "$r" = "200" -a "$conf" = "TLSv1.3"
}

# ------------------------------------------------------------------ 17 (6 points)
@test "17.1 Deployment pong-api-v2 uses the good image again" {
  r=$(k1 get deploy pong-api-v2 -n rollout-ops -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null || true)
  echo "image=$r"
  check 2 test "$r" = "viktoruj/ping_pong:latest"
}
@test "17.2 all 3 replicas are Running and Ready" {
  r=$(k1 get deploy pong-api-v2 -n rollout-ops -o jsonpath='{.spec.replicas}/{.status.readyReplicas}/{.status.updatedReplicas}' 2>/dev/null || true)
  echo "replicas/ready/updated=$r"
  check 2 test "$r" = "3/3/3"
}
@test "17.3 the rollback is a new revision of the same Deployment" {
  rev=$(k1 get deploy pong-api-v2 -n rollout-ops -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null || true)
  echo "revision=$rev"
  check 1 test -n "$rev" -a "$rev" -ge 3
}
@test "17.4 there are no Pods with image pull errors" {
  r=$(k1 get pods -n rollout-ops --no-headers 2>/dev/null | grep -cE 'ImagePull|ErrImage' || true)
  total=$(k1 get pods -n rollout-ops --no-headers 2>/dev/null | wc -l || true)
  echo "failing=$r total=$total"
  check 1 test "$total" -ge 3 -a "$r" = "0"
}
