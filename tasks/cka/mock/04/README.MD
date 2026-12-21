# CKA Mock Exam 04

> **Note:** All scenarios in this set are original authorial lab exercises mapped to CKA domains, using synthetic identifiers and [`viktoruj/ping_pong`](https://github.com/ViktorUJ/cks/tree/master/docker/ping_pong) (`viktoruj/ping_pong:latest` and `viktoruj/ping_pong:alpine`) for workload tasks.

## Cluster topology (5 clusters, 7 VMs total)

- **`cluster1` (`1 CP`, 1 VM):** main single-node control-plane cluster for Kustomize, `HTTPRoute` traffic splitting, storage, `kubectl top`, Service/NetworkPolicy fixes, Helm upgrades, Pod probes, `ResourceQuota`/PVC expansion, strict `TLSv1.3`-only ConfigMap enforcement, and rollouts (`#3`, `#4`, `#8`, `#9`, `#12`, `#13`, `#14`, `#15`, `#16`, `#17`).
- **`cluster2` (`1 CP + 2 Workers`, 3 VM, Kubernetes `v1.36.8`):** three-node cluster with the nodes `cp-main-01`, `worker-special-01` and `worker-maint-02` for control-plane `kubeadm upgrade` (`#1`), Pod Security Admission `restricted` (`#6`), node `NoSchedule` taints and tolerations (`#7`), and node draining / `Ready` un-tainted node counting (`#10`).
- **`cluster3` (`1 CP`, 1 VM):** single-node control-plane cluster only for `etcd` snapshot save/restore (`#2`): the restore rolls back the whole cluster state, so no other question runs here.
- **`cluster4` (`1 CP`, 1 VM):** single-node cluster only for `CoreDNS` / `kube-dns` endpoints repair (`#11`).
- **`cluster5` (`1 CP`, 1 VM):** single-node cluster only for `kubelet` / `containerd` troubleshooting (`#5`): the only node is `NotReady`, so no other question runs here.

## Deployment

Prepare AWS access, Terraform state storage, and the required tools using the [Docker quick start](../../../../docs/run_from_docker.MD). Run all `make` commands below from the **repository root on the controlling machine**. Check this mock's [env.hcl](env.hcl), including its region and instance settings, before deployment.

```bash
TASK=04 make run_cka_mock
```

To display the Terraform connection details again:

```bash
TASK=04 make output_cka_mock
```

## Connect and start working

Use the `worker_pc_ssh` value from the **worker** module, the workstation prepared for this mock exam. A password-enabled environment prints a value in this form:

```text
worker_pc_ssh = "ssh ubuntu@<IP> password=<PASSWORD>"
```

Use only the address in the SSH command:

```bash
ssh ubuntu@<IP>
```

Enter the printed password when prompted; `password=...` is output metadata, not part of the SSH command. If password authentication is disabled, use the SSH key configured for the environment, for example `ssh ubuntu@<IP> -i <key_path>`.

After connecting, wait for initialization to finish and reload the shell settings:

```bash
sudo cloud-init status --wait
source ~/.bashrc
```

Work from the workstation. Select the Kubernetes context named in each task; use `ssh <node_name>` from the workstation when a task requires access to a cluster node. Short aliases for the control-plane nodes are prepared: `ssh cluster1`, `ssh cluster3`, `ssh cluster4`, `ssh cluster5` and `ssh cp-main-01` (the control plane of cluster2). Check the remaining time with:

```bash
time_left
```

Follow the questions below. If initialization reports an error, inspect `/var/log/cloud-init-output.log` before starting the tasks.

## Check the result

Run on the workstation:

```bash
check_result
```

After your attempt, review the [reference solutions](worker/files/solutions) and [automated checks](worker/files/tests.bats). The maximum score is 100 points.

## Delete the environment

AWS resources are billed to your account. After practice, return to the **controlling machine and repository root**, then run:

```bash
TASK=04 make delete_cka_mock
```

<details>
<summary>Independent environments for multiple users or attempts</summary>

Use the same identifiers for launch, output, and deletion:

```bash
USER_ID='user1' ENV_ID='01' TASK=04 make run_cka_mock
USER_ID='user1' ENV_ID='01' TASK=04 make output_cka_mock
USER_ID='user1' ENV_ID='01' TASK=04 make delete_cka_mock
```

[More about independent environments and CMDB](../../../../docs/environments.md).

</details>

---

## Allowed resources

**Kubernetes Documentation:**

https://kubernetes.io/docs/ and their subdomains

https://kubernetes.io/blog/ and their subdomains

This includes all available language translations of these pages (e.g. https://kubernetes.io/zh/docs/)

**Tools:** `kubectl`, `helm`, `kustomize`, `crictl`, `etcdctl`, and standard Linux CLI utilities are permitted.

- run ``time_left`` on work pc to **check time**
- run ``check_result`` on work pc to **check result**

# Questions

---

|        **1**        | **Upgrade the control-plane node with kubeadm**                                                                                                                                                                                                                                                                                             |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                                                                                                                             |
| Acceptance criteria | - the cluster runs Kubernetes `v1.36.8`. Upgrade only the control-plane node `cp-main-01` to `v1.37.4`. Do not touch the worker nodes<br/>- use `kubeadm` with the option `--etcd-upgrade=false` (do not upgrade `etcd`)<br/>- also upgrade `kubelet` and `kubectl` on `cp-main-01` to the package version `1.37.4-1.1`<br/>- drain `cp-main-01` before the upgrade and uncordon it after the upgrade<br/>- at the end `cp-main-01` is `Ready` and shows `v1.37.4` in `kubectl get nodes` |
---

|        **2**        | **etcd snapshot save and restore**                                                                                                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|       Cluster       | cluster3 (`kubectl config use-context cluster3-admin@cluster3`)                                                                                                                                                                                                                                               |
|         Host        | `ssh cluster3` (the only node of this cluster, it is the control-plane node)                                                                                                                                                                                                                                                                                      |
| Acceptance criteria | - take a snapshot of the running `etcd` and save it to the file `/srv/snapshots/etcd-current.db` **on this control-plane node**<br/>- restore the old snapshot `/srv/snapshots/etcd-golden.db` (it is on the same node) into the new data directory `/var/lib/etcd-from-golden`<br/>- change `/etc/kubernetes/manifests/etcd.yaml` so that `etcd` uses `/var/lib/etcd-from-golden`<br/>- after the restore, the Pods of the Deployment in ns `golden-state` (`viktoruj/ping_pong`) are back and `Running` |
---

|        **3**        | **Configure a Kustomize overlay**                                                                                                                                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - the folder `~/kustomize-app/` has the `base` and the overlay `overlays/production`<br/>- edit `~/kustomize-app/overlays/production/kustomization.yaml` (it already uses `../../base`). Set the namespace `pong-prod-kustom`, change the image tag of `viktoruj/ping_pong` to `latest`, and set `3` replicas for the Deployment `pong-svc-app`<br/>- run `kubectl kustomize` in the overlay folder and save its output (the YAML it prints) to the file `~/rendered-kustom.yaml`. The file must contain the rendered Deployment and Service.<br/>- apply the overlay to the cluster with `kubectl apply --kustomize` |
---

|        **4**        | **HTTPRoute traffic splitting**                                                                                                                                                                                                                                                                                      |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                      |
| Acceptance criteria | - ns `gw-split` has Gateway `edge-gw` and two apps with Services `pong-stable-svc` and `pong-canary-svc` (both on port `8080`)<br/>- create HTTPRoute `pong-split-route` in ns `gw-split`. It is attached to Gateway `edge-gw` and uses the hostname `split.pong.k8s.local`<br/>- rule 1: requests with the header `X-Canary: always` go `100%` to `pong-canary-svc:8080`<br/>- rule 2: all other requests (path `/`) go `80%` to `pong-stable-svc:8080` and `20%` to `pong-canary-svc:8080`<br/>- check from the work PC (`split.pong.k8s.local` is already in its `/etc/hosts`): `curl -H "X-Canary: always" http://split.pong.k8s.local:<nodeport>/` always returns `Server Name: pong-canary`; `<nodeport>` is the node port of the Service that was created for Gateway `edge-gw` (`kubectl -n gw-split get svc`) |
---

|        **5**        | **Troubleshoot a NotReady node (kubelet / containerd)**                                                                                                                                                                                                                                             |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster5 (`kubectl config use-context cluster5-admin@cluster5`)                                                                                                                                                                                                                                     |
|         Host        | `ssh cluster5`                                                                                                                                                                                                                                                                                      |
| Acceptance criteria | - the only node of this cluster is `NotReady`<br/>- find the reason on the node (`systemctl status kubelet`, `journalctl -u kubelet`, `/var/lib/kubelet/config.yaml`, `containerd` status) and fix it<br/>- `kubelet` is enabled and running<br/>- the node becomes `Ready`                         |
---

|        **6**        | **Pod Security Admission: restricted**                                                                                                                                                                                                                                                                                                                                                       |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - label ns `pss-locked` with `pod-security.kubernetes.io/enforce=restricted`. From now on the ns rejects Pods that are not secure enough<br/>- the file `~/pong-unhardened.yaml` (Deployment `pong-unhardened`, `viktoruj/ping_pong:alpine`) is not secure enough. Add this `securityContext` to its container: `runAsNonRoot: true`, `runAsUser: 1000`, `seccompProfile.type: RuntimeDefault`, `allowPrivilegeEscalation: false`, and drop all capabilities (`capabilities.drop: ALL`)<br/>- apply the file to ns `pss-locked`. The Pod is `Running` |
---

|        **7**        | **Node taint and Pod toleration**                                                                                                                                                                                                                                                    |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                                                                      |
| Acceptance criteria | - add the taint `ACCESS_LEVEL=approved:NoSchedule` to the node `worker-special-01`<br/>- create Pod `approved-pong` (`viktoruj/ping_pong:alpine`) in ns `restricted-sched`<br/>- the Pod tolerates this taint (`toleration`)<br/>- the Pod runs on `worker-special-01`. A toleration only allows the Pod to run there, it does not send it there. Make sure it goes to this node, for example with `nodeSelector`<br/>- the Pod is `Running` |
---

|        **8**        | **StorageClass with Retain policy, PVC and Pod**                                                                                                                                                                                                                                                                                                                                                                       |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                        |
| Acceptance criteria | - create `StorageClass` `retain-local-sc` (`provisioner: rancher.io/local-path`, `volumeBindingMode: WaitForFirstConsumer`, `reclaimPolicy: Retain`)<br/>- ns `durable-logs`: create PVC `claims-data` (`ReadWriteOnce`, `500Mi`, `storageClassName: retain-local-sc`)<br/>- create Pod `pong-writer` (`viktoruj/ping_pong:alpine`) in the same ns. It mounts the PVC at `/mnt/records`. The PVC is `Bound`<br/>- inside the running Pod, create the empty file `/mnt/records/verified.txt` (for example with `kubectl exec`) |
---

|        **9**        | **Find the Pod with the highest CPU usage**                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                        |
| Acceptance criteria | - ns `cpu-audit` has several Pods. Look only at the Pods with the label `tier=compute-heavy`<br/>- find the Pod that uses the most CPU (use `kubectl top pod --sort-by=cpu`)<br/>- write only the name of this Pod to the file `~/highest-cpu-pod.txt`: no headers and no extra spaces |
---

|        **10**       | **Drain a node and count Ready nodes**                                                                                                                                                                                |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                   |
| Acceptance criteria | - drain the node `worker-maint-02` (`--ignore-daemonsets --delete-emptydir-data`)<br/>- after the drain, count the nodes that are `Ready` **and** not `SchedulingDisabled` (look at `kubectl get nodes`)<br/>- write only this number to the file `~/ready-node-count.txt` |
---

|        **11**       | **Repair DNS resolution (CoreDNS / kube-dns)**                                                                                                                                                                                                                                                                                                                               |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster4 (`kubectl config use-context cluster4-admin@cluster4`)                                                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - ns `dns-lab`: the Pod `ping-probe` (`viktoruj/ping_pong:alpine`) cannot resolve the name `pong-target-svc.dns-lab.svc.cluster.local` (the app listens on port `8080`)<br/>- find and fix the DNS faults in ns `kube-system`: the Service `kube-dns` has no endpoints, and the ConfigMap `coredns` has a mistake<br/>- restart `coredns` so that it uses the fixed config<br/>- from `ping-probe`, the address `pong-target-svc.dns-lab.svc.cluster.local:8080` works |
---

|        **12**       | **Fix Service selector and NetworkPolicy**                                                                                                                                                                                                                                                                      |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                 |
| Acceptance criteria | - ns `order-flow`: the Service `pong-orders-svc` (port `80`) has no endpoints. The Deployment `pong-orders` (`3` Pods, `viktoruj/ping_pong:latest`) listens on port `8080`<br/>- fix the Service: the selector must match the labels of the Pods and `targetPort` must be `8080`. All `3` Pods are in the Endpoints<br/>- fix the NetworkPolicy `allow-order-ingress`: it must allow TCP port `8080` instead of `80`<br/>- the NetworkPolicy `default-deny-ingress` already blocks all other traffic in the ns. Do not change or delete it, and do not change the Pod and namespace selectors of `allow-order-ingress` (do not allow more clients)<br/>- check with `curl` from the Pods in ns `order-clients`: the Pod `client` (label `role=client`) gets the answer from `pong-orders-svc.order-flow`, the Pod `intruder` (label `role=intruder`) does not |
---

|        **13**       | **Upgrade a Helm release**                                                                                                                                                                                                                                       |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                  |
| Acceptance criteria | - ns `helm-apps` has the Helm release `pong-prod` (revision `1`). The chart is in the local folder `~/charts/pong-service/`<br/>- upgrade the release from this local chart. Keep the old values (`--reuse-values`) and set: `replicaCount=3`, `image.tag=latest`, `env.SERVER_NAME=helm-v2`<br/>- the release is in revision `2` with the status `deployed`<br/>- `3` Pods are `Running` |
---

|        **14**       | **Two-container Pod with probes**                                                                                                                                                                                                                                                                                                                     |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                       |
| Acceptance criteria | - create the Pod `dual-pong` in ns `health-check` with two containers<br/>- container `pong-primary`: image `viktoruj/ping_pong:latest`, env `SRV_PORT=8080`, `METRIC_PORT=9091`, `SERVER_NAME=primary`. Add a `readinessProbe` and a `livenessProbe` (HTTP GET, path `/`, port `8080`)<br/>- container `pong-aux`: image `viktoruj/ping_pong:alpine`, env `SRV_PORT=9090`, `METRIC_PORT=9092`, `SERVER_NAME=aux`<br/>- the containers of one Pod share the network, so two containers cannot use the same port<br/>- the Pod is `Running` and both containers are `Ready` |
---

|        **15**       | **Create a PVC and comply with ResourceQuota**                                                                                                                                                                                                                           |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                          |
| Acceptance criteria | - ns `quota-zone` has a `ResourceQuota`. Read it (`kubectl describe quota`). Do not change the quota<br/>- create the PVC `pong-data-pvc` in ns `quota-zone`: `300Mi`, `ReadWriteOnce`, StorageClass `expandable` (the PV `pong-data-pv` is ready). The ns storage quota is full, so the PVC is rejected. Make room: delete only the PVC that no Pod uses. Do not touch the PVC that a running Pod uses<br/>- the Deployment in `~/pong-worker.yaml` (`viktoruj/ping_pong:alpine`) has `2` replicas. The quota is for the whole ns, so both Pods together must fit into it. Add `requests` and `limits` (CPU and memory) to the container. Set the CPU request to exactly `100m`: the node has little free CPU, and with a bigger request a Pod can stay `Pending` (`Insufficient cpu`) even if it fits into the quota<br/>- apply the file. The Deployment runs with all Pods `Running` |
---

|        **16**       | **Enforce TLSv1.3 only**                                                                                                                                                                                                       |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                |
| Acceptance criteria | - ns `public-edge`: Deployment `shield-proxy` reads its nginx config from the ConfigMap `shield-nginx-conf`. Now it allows `TLSv1.2` and `TLSv1.3`<br/>- change the ConfigMap so that nginx allows **only** `TLSv1.3` (`ssl_protocols TLSv1.3;`)<br/>- restart Deployment `shield-proxy` so that it uses the new config<br/>- check on the cluster node (`ssh cluster1`) with the ClusterIP of Service `shield-svc`: `curl -k --tls-max 1.2 https://<ClusterIP>` fails and `curl -k --tlsv1.3 https://<ClusterIP>` works |
---

|        **17**       | **Roll back a broken Deployment**                                                                                                                                                                                                                           |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                             |
| Acceptance criteria | - ns `rollout-ops`: the Deployment `pong-api-v2` (`3` replicas) is broken. It uses the image `viktoruj/ping_pong:nonexistent-v99`, which does not exist<br/>- look at the rollout history<br/>- go back to the previous revision with `kubectl rollout undo`<br/>- all `3` replicas are `Running` and `Ready` |
---
