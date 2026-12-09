# CKA Mock Exam 04

> **Note:** All scenarios in this set are original authorial lab exercises mapped to CKA domains, using synthetic identifiers and [`viktoruj/ping_pong`](https://github.com/ViktorUJ/cks/tree/master/docker/ping_pong) (`viktoruj/ping_pong:latest` and `viktoruj/ping_pong:alpine`) for workload tasks.

## Cluster topology (4 clusters, 6 VMs total)

- **`cluster1` (`1 CP`, 1 VM):** main single-node control-plane cluster for Kustomize, `HTTPRoute` traffic splitting, storage, `kubectl top`, Service/NetworkPolicy fixes, Helm upgrades, Pod probes, `ResourceQuota`/PVC expansion, and rollouts (`#3`, `#4`, `#8`, `#9`, `#12`, `#13`, `#14`, `#15`, `#17`).
- **`cluster2` (`1 CP + 2 Workers`, 3 VM, Kubernetes `v1.36.8`):** three-node cluster with the nodes `cp-main-01`, `worker-special-01` and `worker-maint-02` for control-plane `kubeadm upgrade` (`#1`), Pod Security Admission `restricted` (`#6`), node `NoSchedule` taints and tolerations (`#7`), and node draining / `Ready` un-tainted node counting (`#10`).
- **`cluster3` (`1 CP`, 1 VM):** single-node control-plane cluster for `etcd` snapshot save/restore (`#2`) and strict `TLSv1.3`-only ConfigMap enforcement (`#16`).
- **`cluster4` (`1 CP`, 1 VM):** single-node cluster for `kubelet` / `containerd` troubleshooting (`#5`) and `CoreDNS` / `kube-dns` endpoints repair (`#11`).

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

Work from the workstation. Select the Kubernetes context named in each task; use `ssh <node_name>` from the workstation when a task requires access to a cluster node. Short aliases for the control-plane nodes are prepared: `ssh cluster1`, `ssh cluster3`, `ssh cluster4` and `ssh cp-main-01` (the control plane of cluster2). Check the remaining time with:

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
| Acceptance criteria | - cluster runs `v1.36.8`<br/>- upgrade **only** the control-plane node `cp-main-01` to `v1.37.4` using `kubeadm` with `--etcd-upgrade=false`<br/>- upgrade `kubelet` and `kubectl` on `cp-main-01` to `1.37.4-1.1`<br/>- drain and uncordon `cp-main-01`<br/>- `cp-main-01` is `Ready` at `v1.37.4`<br/>- the worker node is left untouched |
---

|        **2**        | **etcd snapshot save and restore**                                                                                                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|       Cluster       | cluster3 (`kubectl config use-context cluster3-admin@cluster3`)                                                                                                                                                                                                                                               |
| Acceptance criteria | - live `etcd` snapshot is saved to `/srv/snapshots/etcd-current.db`<br/>- `/srv/snapshots/etcd-golden.db` is restored into `/var/lib/etcd-from-golden`<br/>- `/etc/kubernetes/manifests/etcd.yaml` uses `/var/lib/etcd-from-golden`<br/>- restored `viktoruj/ping_pong` Pods in ns `golden-state` come online |
---

|        **3**        | **Configure a Kustomize overlay**                                                                                                                                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - update `~/kustomize-app/overlays/production/kustomization.yaml` (references `../../base`)<br/>- set `namespace: pong-prod-kustom`<br/>- rewrite `viktoruj/ping_pong` image tag to `latest`<br/>- scale `pong-svc-app` to `3` replicas<br/>- render to `~/rendered-kustom.yaml` via `kubectl kustomize`<br/>- apply with `kubectl apply -k` |
---

|        **4**        | **HTTPRoute traffic splitting**                                                                                                                                                                                                                                                                                      |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                      |
| Acceptance criteria | - ns `gw-split`, create `HTTPRoute` `pong-split-route` attached to `Gateway` `edge-gw`<br/>- hostname `split.pong.k8s.local`<br/>- path `/` with header `X-Canary: always` routes `100%` to `pong-canary-svc:8080`<br/>- default path `/` routes `80%` to `pong-stable-svc:8080` and `20%` to `pong-canary-svc:8080` |
---

|        **5**        | **Troubleshoot a NotReady node (kubelet / containerd)**                                                                                                                                                                                                                                             |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster4 (`kubectl config use-context cluster4-admin@cluster4`)                                                                                                                                                                                                                                     |
| Acceptance criteria | - diagnose why the node is `NotReady` (`systemctl status kubelet`, `journalctl -u kubelet`, `/var/lib/kubelet/config.yaml`, `/etc/kubernetes/kubelet.conf`, `containerd` status)<br/>- fix the configuration or service issue<br/>- `kubelet` is enabled and started<br/>- the node reaches `Ready` |
---

|        **6**        | **Pod Security Admission: restricted**                                                                                                                                                                                                                                                                                                                                                       |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - label ns `pss-locked` with `pod-security.kubernetes.io/enforce=restricted`<br/>- update `~/pong-unhardened.yaml` (`viktoruj/ping_pong:alpine`) with a compliant `securityContext`: `runAsNonRoot: true`, `runAsUser: 1000`, `seccompProfile.type: RuntimeDefault`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`<br/>- apply it into ns `pss-locked`; the Deployment `pong-unhardened` runs its Pod |
---

|        **7**        | **Node taint and Pod toleration**                                                                                                                                                                                                                                                    |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                                                                      |
| Acceptance criteria | - node `worker-special-01` is tainted with `ACCESS_LEVEL=approved:NoSchedule`<br/>- create Pod `approved-pong` (`viktoruj/ping_pong:alpine`) in ns `restricted-sched`<br/>- the Pod has a matching `toleration`<br/>- the Pod is scheduled onto `worker-special-01` and is `Running` |
---

|        **8**        | **StorageClass with Retain policy, PVC and Pod**                                                                                                                                                                                                                                                                                                                                                                       |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                        |
| Acceptance criteria | - create `StorageClass` `retain-local-sc` (`provisioner: rancher.io/local-path`, `volumeBindingMode: WaitForFirstConsumer`, `reclaimPolicy: Retain`)<br/>- ns `durable-logs`, create PVC `claims-data` (`ReadWriteOnce`, `500Mi`, `retain-local-sc`)<br/>- create Pod `pong-writer` (`viktoruj/ping_pong:alpine`) mounting the PVC at `/mnt/records`; the PVC is `Bound`<br/>- file `/mnt/records/verified.txt` exists |
---

|        **9**        | **Find the Pod with the highest CPU usage**                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                        |
| Acceptance criteria | - ns `cpu-audit`, Pods with label `tier=compute-heavy`<br/>- find the Pod with the highest CPU usage via `kubectl top pod --sort-by=cpu`<br/>- write **only** its Pod name (no headers or extra whitespace) to `~/highest-cpu-pod.txt` |
---

|        **10**       | **Drain a node and count Ready schedulable nodes**                                                                                                                                                                                |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                   |
| Acceptance criteria | - node `worker-maint-02` is drained (`--ignore-daemonsets --delete-emptydir-data`)<br/>- count nodes that are currently `Ready` **and** have **no** `NoSchedule` taint<br/>- write that integer alone to `~/ready-node-count.txt` |
---

|        **11**       | **Repair DNS resolution (CoreDNS / kube-dns)**                                                                                                                                                                                                                                                                                                                               |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster4 (`kubectl config use-context cluster4-admin@cluster4`)                                                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - ns `dns-lab`, Pod `ping-probe` (`viktoruj/ping_pong:alpine`) cannot resolve `pong-target-svc.dns-lab.svc.cluster.local:8080`<br/>- inspect and repair Service `kube-dns` selector/endpoints and ConfigMap `coredns` in ns `kube-system`<br/>- restart `coredns` if needed<br/>- DNS resolution from `ping-probe` to `pong-target-svc.dns-lab.svc.cluster.local:8080` works |
---

|        **12**       | **Fix Service selector and NetworkPolicy**                                                                                                                                                                                                                                                                      |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                 |
| Acceptance criteria | - ns `order-flow`, Service `pong-orders-svc` (`port: 80`)<br/>- fix label selector / `targetPort` (`8080`) so Endpoints include all `3` `pong-orders` Pods (`viktoruj/ping_pong:latest`)<br/>- update `NetworkPolicy` `allow-order-ingress` to allow TCP port `8080`<br/>- do not widen Pod/namespace selectors |
---

|        **13**       | **Upgrade a Helm release**                                                                                                                                                                                                                                       |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                  |
| Acceptance criteria | - upgrade existing release `pong-prod` in ns `helm-apps` from local chart `~/charts/pong-service/` with `--reuse-values`<br/>- set `replicaCount=3`, `image.tag=latest`, `env.SERVER_NAME=helm-v2`<br/>- revision `2` is `deployed`<br/>- `3` Pods are `Running` |
---

|        **14**       | **Two-container Pod with probes**                                                                                                                                                                                                                                                                                                                     |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                       |
| Acceptance criteria | - ns `health-check`, create Pod `dual-pong` with two containers<br/>- `pong-primary` (`viktoruj/ping_pong:latest`, `SRV_PORT=8080`, `METRIC_PORT=9091`, `SERVER_NAME=primary`) has HTTP `readinessProbe` and `livenessProbe` on `/` port `8080`<br/>- `pong-aux` (`viktoruj/ping_pong:alpine`, `SRV_PORT=9090`, `METRIC_PORT=9092`, `SERVER_NAME=aux`)<br/>- both containers share the network namespace of the Pod, so every port must be unique<br/>- the Pod is `Running` and `Ready` |
---

|        **15**       | **Expand a PVC and comply with ResourceQuota**                                                                                                                                                                                                                           |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                          |
| Acceptance criteria | - ns `quota-zone`, PVC `pong-disk-pvc` is expanded live to `300Mi` without recreating it<br/>- inspect the `ResourceQuota`<br/>- add compliant `requests` and `limits` to `~/pong-worker.yaml` (`viktoruj/ping_pong:alpine`)<br/>- apply it; the Deployment runs cleanly |
---

|        **16**       | **Enforce TLSv1.3 only**                                                                                                                                                                                                       |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster3 (`kubectl config use-context cluster3-admin@cluster3`)                                                                                                                                                                |
| Acceptance criteria | - ns `public-edge`, ConfigMap `shield-nginx-conf` allows **only** `TLSv1.3` (`ssl_protocols TLSv1.3;`)<br/>- Deployment `shield-proxy` is restarted<br/>- against the proxy Service IP, `TLSv1.2` fails and `TLSv1.3` succeeds |
---

|        **17**       | **Roll back a broken Deployment**                                                                                                                                                                                                                           |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                             |
| Acceptance criteria | - ns `rollout-ops`, Deployment `pong-api-v2` is broken by image `viktoruj/ping_pong:nonexistent-v99`<br/>- inspect the rollout history<br/>- roll back to the previous revision via `kubectl rollout undo`<br/>- all `3` replicas are `Running` and `Ready` |
---
