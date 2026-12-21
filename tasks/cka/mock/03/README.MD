# CKA Mock Exam 03

> **Note:** All scenarios in this set are original authorial lab exercises aligned with the CKA curriculum, using synthetic identifiers and [`viktoruj/ping_pong`](https://github.com/ViktorUJ/cks/tree/master/docker/ping_pong) (`viktoruj/ping_pong:latest` or `viktoruj/ping_pong:alpine`) for workload tasks.

## Cluster topology (5 clusters, 6 VMs total)

- **`cluster1` (`1 CP`, 1 VM):** main single-node control-plane cluster for API, workload, storage, and RBAC tasks (`#1`, `#2`, `#5`, `#6`, `#7`, `#8`, `#9`, `#10`, `#11`, `#12`, `#13`, `#16`, `#17`).
- **`cluster2` (`1 CP + 1 Worker`, 2 VM):** two-node cluster for CNI / Pod CIDR alignment (`#4`).
- **`cluster3` (`1 CP`, 1 VM):** resource-constrained single-node cluster for Pod and `initContainer` resource balancing (`#14`).
- **`cluster4` (`1 CP`, 1 VM):** single-node host for local `.deb` installation via `dpkg`, `cri-docker` service setup, and `sysctl` kernel tuning (`#3`).
- **`cluster5` (`1 CP`, 1 VM):** single-node cluster with a broken control plane for static Pod repair (`#15`).

## Deployment

Prepare AWS access, Terraform state storage, and the required tools using the [Docker quick start](../../../../docs/run_from_docker.MD). Run all `make` commands below from the **repository root on the controlling machine**. Check this mock's [env.hcl](env.hcl), including its region and instance settings, before deployment.

```bash
TASK=03 make run_cka_mock
```

To display the Terraform connection details again:

```bash
TASK=03 make output_cka_mock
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

Work from the workstation. Select the Kubernetes context named in each task; use `ssh <node_name>` from the workstation when a task requires access to a cluster node. Short aliases for the control-plane nodes are prepared: `ssh cluster1`, `ssh cluster2`, `ssh cluster3`, `ssh cluster4`, `ssh cluster5`. Check the remaining time with:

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
TASK=03 make delete_cka_mock
```

<details>
<summary>Independent environments for multiple users or attempts</summary>

Use the same identifiers for launch, output, and deletion:

```bash
USER_ID='user1' ENV_ID='01' TASK=03 make run_cka_mock
USER_ID='user1' ENV_ID='01' TASK=03 make output_cka_mock
USER_ID='user1' ENV_ID='01' TASK=03 make delete_cka_mock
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

|     **1**     | **Expose Deployment port and create NodePort Service**                                                                                                                                                                                                                                                                                                                                                                           |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                                      |
| Acceptance criteria | - ns `edge-gw`, Deployment `ping-gateway` (`viktoruj/ping_pong:alpine`, env `SRV_PORT=80`)<br/>- container exposes TCP port `80` with name `http`<br/>- create Service `ping-gateway-svc` of type `NodePort` in `edge-gw`<br/>- Service exposes port `80/tcp` and targets named port `http`<br/>- backing Pods are reachable via `NodePort 31999` on the nodes where they run<br/>- `curl cluster1:31999` returns `Server Name: ping-gateway` |

---

|     **2**     | **Add a sidecar container with shared log volume**                                                                                                                                                                                                                                                                                                                                                                                        |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                                               |
| Acceptance criteria | - ns `log-stream`, Deployment `pong-processor` (`viktoruj/ping_pong:alpine`, writes to `/var/log/pong-processor.log`)<br/>- add container `sidecar` with image `viktoruj/ping_pong:alpine`<br/>- `sidecar` runs `/bin/sh -c "tail -n+1 -f /var/log/pong-processor.log"`<br/>- shared volume is mounted at `/var/log` in both containers<br/>- `sidecar` has `restartPolicy: Always`<br/>- other settings of the primary container are not modified |

---

|     **3**     | **Install cri-dockerd and tune kernel parameters**                                                                                                                                                                                                                                                                                                                                          |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|        Host        | `ssh cluster4`                                                                                                                                                                                                                                                                                                                                                                                  |
| Acceptance criteria | - package `~/cri-dockerd_0.3.16.3-0.ubuntu-jammy_amd64.deb` is installed via `dpkg`<br/>- `cri-docker` service and socket units are enabled and started<br/>- `net.bridge.bridge-nf-call-iptables = 1`, `net.ipv6.conf.all.forwarding = 1`, `net.ipv4.ip_forward = 1` persist across reboots<br/>- modules `overlay` and `br_netfilter` are loaded if needed<br/>- the values are applied immediately |

---

|     **4**     | **Install a CNI plugin with NetworkPolicy support**                                                                                                                                                                                                                                                                    |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster2 (`kubectl config use-context cluster2-admin@cluster2`)                                                                                                                                                                                                                                                            |
| Acceptance criteria | - no CNI is installed yet: nodes are `NotReady`, `coredns` Pods are `Pending`<br/>- inspect the cluster's configured Pod CIDR<br/>- choose a CNI from `~/cni-options/` that enforces `NetworkPolicy` (Calico)<br/>- IPPool CIDR is aligned with the cluster's Pod CIDR<br/>- all nodes are `Ready`<br/>- `coredns` Pods are `Running` |

---

|     **5**     | **Inspect cert-manager CRDs and documentation**                                                                                                                                                                                                                                                                                          |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - `cert-manager` is installed (ns `cert-ops`)<br/>- list of all `cert-manager` CustomResourceDefinitions is saved to `~/cm-resources.yaml`<br/>- use `kubectl` default output format (do **not** specify an output format flag)<br/>- documentation of field `subject` inside `spec` of `Certificate` is saved to `~/cm-subject.yaml` |

---

|     **6**     | **Migrate from Ingress to Gateway API**                                                                                                                                                                                                                                                                                                                                                                        |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                    |
| Acceptance criteria | - ns `gw-migrate`, web workload `viktoruj/ping_pong:latest`, existing `Ingress` `pong-ing`<br/>- `GatewayClass` `nginx` is installed<br/>- create `Gateway` `pong-gateway` for hostname `gw.pong.k8s.local`, preserving TLS/listener settings from `pong-ing`<br/>- create `HTTPRoute` `pong-route` with routing rules matching `pong-ing`<br/>- check HTTPS access from the work PC (`gw.pong.k8s.local` is already in its `/etc/hosts`): `curl -k https://gw.pong.k8s.local:<nodeport>/` returns `Server Name: pong-web`, `curl -k https://gw.pong.k8s.local:<nodeport>/api` returns `Server Name: pong-api`; `<nodeport>` is the node port of Service `pong-gateway-nginx` (ns `gw-migrate`)<br/>- `Ingress` `pong-ing` is deleted |

---

|     **7**     | **Create HorizontalPodAutoscaler**                                                                                                                                                                                                                                                                                |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                       |
| Acceptance criteria | - ns `autoscale`, Deployment `pong-api` (`viktoruj/ping_pong:latest`)<br/>- create `autoscaling/v2` `HorizontalPodAutoscaler` `pong-api` targeting Deployment `pong-api`<br/>- target average CPU utilization is 50% of the Pods CPU `requests` (`averageUtilization: 50`)<br/>- `minReplicas: 1`, `maxReplicas: 4`<br/>- `behavior.scaleDown.stabilizationWindowSeconds: 30` |

---

|     **8**     | **Create PriorityClass and assign it to a Deployment**                                                                                                                                                                                                                                                                                                                                                     |
| :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                |
| Acceptance criteria | - find the highest value among existing **user-defined** `PriorityClass` objects (ignore built-in `system-*` classes)<br/>- create `PriorityClass` `high-user-prio` with value `max - 1`<br/>- ns `prio-work`, Deployment `pong-logger` (`viktoruj/ping_pong:alpine`) uses `priorityClassName: high-user-prio`<br/>- rollout is complete (eviction of lower-priority Pods in `prio-work` is expected) |

---

|     **9**     | **Render a Helm chart with helm template**                                                                                                                                                                                                                               |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                              |
| Acceptance criteria | - Helm repo `argo` (`https://argoproj.github.io/argo-helm`) is added<br/>- chart `argo/argo-cd` version `7.7.3` is rendered via `helm template`<br/>- namespace `argocd`<br/>- CRD installation is disabled (`crds.install=false`)<br/>- output is saved to `~/argo-rendered.yaml` |

---

|    **10**    | **Restore a Deployment using an existing PersistentVolume**                                                                                                                                                                                                                                                                                                                                                                                                              |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - ns `db-recover`: the Deployment was deleted, its data is kept in `PersistentVolume` `pong-recovered-pv` (status `Available`)<br/>- create `PersistentVolumeClaim` `pong-pvc` (`ReadWriteOnce`, `250Mi`) bound to `pong-recovered-pv`<br/>- set `storageClassName` of the PVC to the value shown for `pong-recovered-pv` in the `STORAGECLASS` column of `kubectl get pv`; do not create a `StorageClass` object<br/>- update `~/pong-store-deploy.yaml` (`viktoruj/ping_pong:alpine`) to mount `pong-pvc (/data)`  and apply it<br/>- Deployment is `Running` and `Ready` |

---

|    **11**    | **Configure the default StorageClass**                                                                                                                                                                                                                                                                                                                       |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                  |
| Acceptance criteria | - create `StorageClass` `local-fast` with provisioner `rancher.io/local-path` and `volumeBindingMode: WaitForFirstConsumer`<br/>- `local-fast` is the **only** default `StorageClass` (`storageclass.kubernetes.io/is-default-class: "true"`)<br/>- the previous default is removed or set to `"false"`<br/>- existing PVCs and Deployments are not altered |

---

|    **12**    | **Create an Ingress with rewrite-target**                                                                                                                                                                                                                                                                                                                                                                                              |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                                            |
| Acceptance criteria | - ns `rewrite-ns`, create `Ingress` `echo-ing` with `ingressClassName: nginx`<br/>- annotation `nginx.ingress.kubernetes.io/rewrite-target: /`<br/>- host `pong.example.org`, path `/echo`, `pathType: Prefix`<br/>- routes to Service `pong-echo-svc` on port `8080` (`viktoruj/ping_pong:latest`)<br/>- check from the work PC (`pong.example.org` is already in its `/etc/hosts`): `curl -o /dev/null -s -w "%{http_code}\n" http://pong.example.org:30080/echo` returns `200` (`30080` is the HTTP node port of the ingress controller) |

---

|    **13**    | **Choose the least-permissive NetworkPolicy**                                                                                                                                                                                                                                                                                                                                                                                                            |
| :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                                                              |
| Acceptance criteria | - there are two apps in ns `front-tier` (`ping-front`, `ping-other`) and one app in ns `back-tier` (`pong-back`, port `8080`)<br/>- the folder `~/netpol-candidates/` on the work PC has several `NetworkPolicy` files. Only one of them is correct<br/>- the correct policy allows traffic to `pong-back` **only** from `ping-front` (ns `front-tier`), **only** on TCP port `8080`. All other traffic to `pong-back` is blocked<br/>- read the files, find the correct one and apply it. Apply only this one file<br/>- do not change or delete the files in `~/netpol-candidates/`<br/>- check: a request from `ping-front` to `pong-back:8080` works, a request from `ping-other` does not |

---

|    **14**    | **Balance resource requests on a constrained node**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| :-----------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster3 (`kubectl config use-context cluster3-admin@cluster3`)                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| Acceptance criteria | - Deployment `pong-portal` (ns `tight-node`) needs `3` replicas, but not all Pods can start: their `requests` are too big for the node<br/>- each Pod has two containers: `init-pong` (`initContainer`) and `pong-app`. They do not run at the same time: `init-pong` finishes first, then `pong-app` starts<br/>- first scale the Deployment to `0` and check how much CPU and memory of the node is still free: `free = Allocatable - already requested`<br/>- keep about `10-15%` of the free resources unused. Divide the rest into `3` equal parts, one part for each Pod<br/>- set this part as `requests` (CPU and memory) for **both** containers. Each container gets the **full** part of the Pod, do not split it between them<br/>- the Pods must have the QoS class `Guaranteed`: set `limits` for both containers (CPU and memory) so that they are equal to `requests`<br/>- scale back to `3`. All `3` Pods must be `Running` and `Ready` |

---

|    **15**    | **Repair control-plane static Pods**                                                                                                                                                                                                                                                                                          |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster5 (`kubectl config use-context cluster5-admin@cluster5`)                                                                                                                                                                                                                                                                   |
|         Host        | `ssh cluster5` (control-plane node)                                                                                                                                                                                                                                                                                               |
| Acceptance criteria | - static Pod manifests in `/etc/kubernetes/manifests/` are misconfigured, causing `kubectl` or scheduling failures<br/>- examples: invalid `--etcd-servers` endpoint in `kube-apiserver.yaml`, excessive CPU `requests` in `kube-scheduler.yaml`<br/>- diagnose and repair the manifests<br/>- control plane and Pods operate normally |

---

|    **16**    | **RBAC: ClusterRole, ServiceAccount and RoleBinding**                                                                                                                                                                                                                                                                       |
| :-----------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                 |
| Acceptance criteria | - create `ClusterRole` `controller-creator-role` allowing **only** `create` on `deployments`, `statefulsets`, `daemonsets` (apiGroup `apps`)<br/>- create `ServiceAccount` `automation-token` in ns `rbac-team`<br/>- bind `controller-creator-role` to it with a `RoleBinding` strictly within `rbac-team` |

---

|    **17**    | **Update TLS protocols in an nginx ConfigMap**                                                                                                                                                                                                                                                                                                                                                              |
| :-----------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Cluster       | cluster1 (`kubectl config use-context cluster1-admin@cluster1`)                                                                                                                                                                                                                                                                                                                                                 |
| Acceptance criteria | - Deployment `pong-tls-proxy` (ns `pong-tls-static`) reads its nginx config from ConfigMap `nginx-tls-cm`. Now it accepts only `TLSv1.3`<br/>- change the ConfigMap so that nginx accepts both versions: `ssl_protocols TLSv1.2 TLSv1.3;`<br/>- make the ConfigMap `nginx-tls-cm` immutable (`immutable: true`)<br/>- restart Deployment `pong-tls-proxy` so that it uses the new config<br/>- find the ClusterIP of Service `pong-tls-svc`<br/>- connect to the cluster node (`ssh cluster1`) and add this line to the file `/etc/hosts` on that node: `<ClusterIP> static.pong.local`<br/>- on the same node, this command must work: `curl -k --tls-max 1.2 https://static.pong.local` |

---
