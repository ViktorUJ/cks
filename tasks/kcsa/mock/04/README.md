# KCSA Mock Exam 04

## How to take this mock exam

This is a Markdown multiple-choice exam. Open this file in GitHub or a Markdown viewer; no AWS account, Terraform deployment, or `make` command is needed.

1. Use the time limit and closed-book instructions stated below.
2. Answer the questions without expanding the **Answer** sections.
3. When finished, reveal the answers, count your correct responses, and review the explanations where provided.

Use the [KCSA course](../../course/README.md) to revisit topics you missed.

---


> **Training simulation.** An original 60-question KCSA practice exam, not an official Linux Foundation exam.

Allow **90 minutes**. Work **closed-book**: do not use documentation, search, notes, tools, or external websites. Choose one best answer. Distribution: Overview 8, Cluster Component Security 13, Security Fundamentals 13, Threat Model 10, Platform Security 10, Compliance and Security Frameworks 6.

Mock 04 checks core terms and controls with short, direct questions. It is a separate set from Mock 03, although some topics overlap with the other mocks.

## Overview of Cloud Native Security - questions 1-8

### 1. **Which security principle dictates that a user, service, or container should be granted only the minimum permissions necessary to perform its intended function?**

- A. Security through obscurity
- B. Principle of Least Privilege
- C. Fail-open design
- D. Implicit trust

<details><summary>Answer</summary>

**Correct answer:** B

Least privilege limits the potential damage from compromised credentials, misconfigurations, or software vulnerabilities. See [chapter 02](../../course/02/README.md).

Documentation: [RBAC Good Practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/#least-privilege).
</details>

### 2. **In cloud-native environments, what does Zero Trust architecture assume about network traffic inside the cluster?**

- A. No traffic is trusted because of its location: every request must be authenticated and authorized, and communication must be protected
- B. All internal pod-to-pod traffic is inherently trusted
- C. Only ingress traffic from the internet needs TLS
- D. Firewalls alone are sufficient for internal workloads

<details><summary>Answer</summary>

**Correct answer:** A

Zero Trust removes implicit trust based on the network perimeter and relies on strong workload identity, protected communication such as mTLS, and fine-grained policies. See [chapter 02](../../course/02/README.md).

Documentation: [NIST SP 800-207: Zero Trust Architecture](https://csrc.nist.gov/pubs/sp/800/207/final).
</details>

### 3. **Why is immutability of containers considered a security best practice?**

- A. It prevents containers from using environment variables
- B. It disables container logging
- C. Running containers are never patched in place; instead, updated images are rebuilt, scanned, and redeployed, making drift and tampering easier to detect
- D. It forces all containers to run as UID 0

<details><summary>Answer</summary>

**Correct answer:** C

Immutable infrastructure ensures that any unexpected modification inside a running container is treated as an anomaly or compromise. See [chapter 02](../../course/02/README.md).

Documentation: [Containers](https://kubernetes.io/docs/concepts/containers/).
</details>

### 4. **Which Linux kernel feature limits how much CPU, memory, and disk I/O a container can consume?**

- A. Linux Namespaces
- B. Control Groups (cgroups)
- C. SELinux
- D. AppArmor

<details><summary>Answer</summary>

**Correct answer:** B

`cgroups` enforce resource accounting and limits, preventing a single container from starving the host node. See [chapter 09](../../course/09/README.md).

Documentation: [cgroups(7)](https://man7.org/linux/man-pages/man7/cgroups.7.html).
</details>

### 5. **When evaluating Infrastructure as Code (IaC) security (e.g., Terraform or Kubernetes YAML manifests), when is the best time to scan for misconfigurations?**

- A. Only after a security breach occurs
- B. During pull requests and CI pipelines before changes are applied to the cluster
- C. Only during annual compliance audits
- D. Never, because Kubernetes validates all security best practices automatically

<details><summary>Answer</summary>

**Correct answer:** B

Scanning IaC in CI/CD catches overly permissive RBAC, privileged containers, or exposed storage before deployment. See [chapter 05](../../course/05/README.md).

Documentation: [Cloud Native Security Whitepaper](https://github.com/cncf/tag-security/blob/main/community/resources/security-whitepaper/v2/cloud-native-security-whitepaper.md).
</details>

### 6. **What is the primary security risk of running containers as the `root` user (UID 0) by default?**

- A. The container cannot bind to ports above 1024
- B. `kube-scheduler` refuses to schedule UID 0 containers
- C. After a container breakout, or through a mounted host path, the process may act as root on the host
- D. The container cannot read `ConfigMap` objects

<details><summary>Answer</summary>

**Correct answer:** C

Without user namespaces, UID 0 in a container is UID 0 on the host. Running as a non-root user (`runAsNonRoot: true`, non-zero UID) adds an important defense-in-depth barrier against host compromise. See [chapter 09](../../course/09/README.md).

Documentation: [User Namespaces](https://kubernetes.io/docs/concepts/workloads/pods/user-namespaces/).
</details>

### 7. **Which of the following best describes Attack Surface Reduction in a Kubernetes cluster?**

- A. Enabling all alpha feature gates
- B. Running all Pods with `hostNetwork: true`
- C. Granting `view` permissions to `system:unauthenticated`
- D. Disabling unused components, ports, and features, removing unnecessary packages from images, and restricting API exposure

<details><summary>Answer</summary>

**Correct answer:** D

Minimizing exposed interfaces, privileges, and software components reduces the number of potential entry points for attackers. See [chapter 02](../../course/02/README.md).

Documentation: [Securing a Cluster](https://kubernetes.io/docs/tasks/administer-cluster/securing-a-cluster/).
</details>

### 8. **In a multi-tenant cluster, why should user application Pods not be deployed into the `kube-system` namespace?**

- A. `kube-system` does not support Services
- B. `kube-system` Pods cannot mount volumes
- C. `kube-system` is deleted on node reboot
- D. `kube-system` hosts critical control-plane and system add-ons; mixing user workloads there complicates RBAC, NetworkPolicies, and Pod Security enforcement

<details><summary>Answer</summary>

**Correct answer:** D

Isolating system components in `kube-system` from user workloads prevents accidental or malicious interference with cluster infrastructure. See [chapter 13](../../course/13/README.md).

Documentation: [Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/#initial-namespaces).
</details>

## Kubernetes Cluster Component Security - questions 9-21

### 9. **How does a current `kube-apiserver` protect API traffic from plaintext access?**

- A. It accepts plaintext HTTP, and `--enable-admission-plugins` encrypts each request body
- B. It uses `--authorization-mode=AlwaysAllow` to reject unencrypted connections
- C. It serves the API only over HTTPS on `--secure-port` (default 6443); the legacy insecure HTTP port has been removed
- D. It relies on `--etcd-servers` to redirect HTTP clients to HTTPS

<details><summary>Answer</summary>

**Correct answer:** C

The API server listens only on the secure port, and that port cannot be switched off with `0`. The old `--insecure-port` flag no longer exists in current versions. TLS protects confidentiality and integrity in transit; it does not authenticate clients by itself, so authentication, authorization, and the `--anonymous-auth` setting still matter. See [chapter 07](../../course/07/README.md).

Documentation: [kube-apiserver reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-apiserver/).
</details>

### 10. **Why should `etcd` peer communication use mutual TLS (`--peer-client-cert-auth=true`)?**

- A. To compress `etcd` snapshots
- B. To speed up Pod scheduling
- C. To prevent unauthorized rogue nodes from joining the `etcd` cluster and replicating sensitive cluster data
- D. To allow `kubectl` to connect directly to `etcd`

<details><summary>Answer</summary>

**Correct answer:** C

Peer mTLS ensures that only authenticated `etcd` members with valid certificates can participate in Raft consensus and data replication. See [chapter 07](../../course/07/README.md).

Documentation: [etcd transport security model](https://etcd.io/docs/v3.6/op-guide/security/).
</details>

### 11. **What is the security purpose of encrypting `etcd` snapshots and setting strict filesystem permissions on `/var/lib/etcd`?**

- A. To prevent `kube-proxy` from reading `etcd`
- B. To protect sensitive cluster state and Secrets stored on disk or in backups from unauthorized local or off-cluster access
- C. To enable `HorizontalPodAutoscaler`
- D. To allow `kubelet` to write directly to `etcd`

<details><summary>Answer</summary>

**Correct answer:** B

The `etcd` data directory and snapshots contain the whole cluster state. The CIS Benchmark recommends permissions of `700` or stricter for the data directory. `etcdctl` does not encrypt a snapshot file, so protect backups with storage or file encryption and strict access control; API encryption at rest additionally protects the selected resources inside them. See [chapter 07](../../course/07/README.md).

Documentation: [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#backing-up-an-etcd-cluster).
</details>

### 12. **Which `kube-apiserver` authorization mode is recommended for fine-grained, dynamic, and auditable access control in modern Kubernetes clusters?**

- A. `AlwaysAllow`
- B. `RBAC` (combined with `Node`)
- C. `ABAC`
- D. `None`

<details><summary>Answer</summary>

**Correct answer:** B

`RBAC` allows dynamic, API-driven permission management without restarting `kube-apiserver`, and `Node` scopes kubelet permissions. See [chapter 10](../../course/10/README.md).

Documentation: [Authorization](https://kubernetes.io/docs/reference/access-authn-authz/authorization/).
</details>

### 13. **What does `protectKernelDefaults: true` change in the `kubelet` configuration?**

- A. It automatically installs a new Linux kernel
- B. It disables `seccomp`
- C. It allows Pods to modify arbitrary kernel parameters
- D. The `kubelet` fails with an error if kernel parameters differ from the values it expects, instead of changing them itself

<details><summary>Answer</summary>

**Correct answer:** D

By default (`false`), the kubelet tries to modify kernel flags to match its expectations. With `true` it reports an error instead, so the administrator controls kernel settings and unexpected values become visible. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet Configuration (v1beta1)](https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/).
</details>

### 14. **What is the risk of exposing a cluster web UI (such as Kubernetes Dashboard) through a public `NodePort` or `Ingress` with a `cluster-admin` ServiceAccount?**

- A. It slows down `CoreDNS`
- B. Attackers on the internet can discover the UI and gain full administrative control of the cluster
- C. It prevents `kube-scheduler` from placing Pods
- D. It disables `etcd` compaction

<details><summary>Answer</summary>

**Correct answer:** B

Publicly exposed dashboards with overly permissive credentials are a known real-world path to cryptojacking and full cluster takeover. The Kubernetes Dashboard project itself is archived and no longer maintained; the Kubernetes documentation suggests Headlamp for new installations. The same exposure risk applies to any cluster UI. See [chapter 07](../../course/07/README.md).

Documentation: [Deploy and Access the Kubernetes Dashboard](https://kubernetes.io/docs/tasks/access-application-cluster/web-ui-dashboard/).
</details>

### 15. **How does `kube-apiserver` verify the identity of a client presenting an X.509 client certificate?**

- A. By comparing the certificate to a `ConfigMap` in `default`
- B. By checking the certificate against the CA configured in `--client-ca-file` and reading the Common Name (`CN`) as username and Organization (`O`) as group
- C. By querying `CoreDNS`
- D. By asking `kube-proxy`

<details><summary>Answer</summary>

**Correct answer:** B

X.509 client certificate authentication validates the signature chain against `--client-ca-file` and maps `CN`/`O` fields to Kubernetes user/group identities. See [chapter 10](../../course/10/README.md).

Documentation: [Authenticating](https://kubernetes.io/docs/reference/access-authn-authz/authentication/#x509-client-certificates).
</details>

### 16. **What is the role of the `ServiceAccount` admission controller?**

- A. To schedule Pods onto worker nodes
- B. To route external HTTP traffic
- C. To assign a `ServiceAccount` (`default` if none is set) to new Pods and to add the projected API token volume when automounting is enabled
- D. To create `PersistentVolume` objects

<details><summary>Answer</summary>

**Correct answer:** C

The `ServiceAccount` admission plugin gives every Pod a defined identity and adds the token volume unless automounting is disabled. The token itself is issued through the TokenRequest API and refreshed by the kubelet. See [chapter 10](../../course/10/README.md).

Documentation: [Managing Service Accounts](https://kubernetes.io/docs/reference/access-authn-authz/service-accounts-admin/#serviceaccount-admission-controller).
</details>

### 17. **Why is keeping Kubernetes control-plane and worker node versions up to date a critical security practice?**

- A. Older versions cannot run `nginx`
- B. Upgrading automatically creates `NetworkPolicy` objects
- C. Timely upgrades deliver fixes for known CVEs and keep the cluster on a supported version
- D. Upgrading removes the need for RBAC

<details><summary>Answer</summary>

**Correct answer:** C

Each Kubernetes minor release is supported for about 14 months: 12 months of standard support and 2 months of maintenance. Unsupported versions do not receive security fixes. The container runtime and the node operating system have their own release cycles and must be updated separately. See [chapter 07](../../course/07/README.md).

Documentation: [Patch Releases](https://kubernetes.io/releases/patch-releases/#support-period).
</details>

### 18. **Which component watches for newly created Pods with no assigned node and selects a suitable node based on resources, taints, and affinity?**

- A. `kube-scheduler`
- B. `kube-apiserver`
- C. `kube-proxy`
- D. `etcd`

<details><summary>Answer</summary>

**Correct answer:** A

`kube-scheduler` makes placement decisions; securing its API access and configuration prevents unauthorized manipulation of workload placement. See [chapter 07](../../course/07/README.md).

Documentation: [Kubernetes Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/).
</details>

### 19. **Why should static Pod manifests under `/etc/kubernetes/manifests/` on control-plane nodes be owned by `root:root` and have permissions of `600` or stricter?**

- A. Because `kubelet` cannot read files owned by `root`
- B. To allow worker nodes to edit them over NFS
- C. To prevent unprivileged local users from modifying control-plane flags (e.g., disabling authentication or injecting backdoors)
- D. To enable `Ingress` TLS

<details><summary>Answer</summary>

**Correct answer:** C

The kubelet watches this directory and automatically applies changes to static Pods, so write access to it means immediate compromise of the control plane. The CIS Kubernetes Benchmark recommends `root:root` ownership and file permissions of `600` or more restrictive; `644` would let every local user read the flags. See [chapter 07](../../course/07/README.md).

Documentation: [Kubernetes API Server Bypass Risks](https://kubernetes.io/docs/concepts/security/api-server-bypass-risks/#static-pods).
</details>

### 20. **What is the security benefit of using `kube-apiserver` with an external OIDC (OpenID Connect) identity provider for human users?**

- A. It provides centralized identity management, MFA, short-lived tokens, and easy offboarding without managing long-lived static client certificates
- B. It stores user passwords in `etcd`
- C. It disables RBAC
- D. It allows anonymous access

<details><summary>Answer</summary>

**Correct answer:** A

OIDC delegates authentication of people to an identity provider, which can enforce MFA and stop issuing tokens to a disabled account. Kubernetes cannot revoke an ID token that has already been issued, so tokens must be short-lived. RBAC still decides what the user may do. See [chapter 10](../../course/10/README.md).

Documentation: [Authenticating](https://kubernetes.io/docs/reference/access-authn-authz/authentication/#openid-connect-tokens).
</details>

### 21. **What is the primary security risk of leaving `kube-apiserver` accessible on a public IP without IP allowlists or VPN/private endpoint restrictions?**

- A. Pods cannot resolve internal DNS names
- B. It increases exposure to use of stolen credentials, exploits of API server vulnerabilities, and denial-of-service attacks from the public internet
- C. `kubelet` cannot start containers
- D. `ConfigMap` objects become read-only

<details><summary>Answer</summary>

**Correct answer:** B

Restricting API server network reachability (private endpoints, bastion/VPN, or strict CIDR allowlists) reduces external attack surface. See [chapter 07](../../course/07/README.md).

Documentation: [Securing a Cluster](https://kubernetes.io/docs/tasks/administer-cluster/securing-a-cluster/).
</details>

## Kubernetes Security Fundamentals - questions 22-34

### 22. **What is the difference between a `Role` and a `ClusterRole` in Kubernetes RBAC?**

- A. A `Role` only applies to `ServiceAccount` objects; a `ClusterRole` only applies to human users
- B. A `ClusterRole` cannot be referenced by a `RoleBinding`
- C. A `Role` is namespace-scoped; a `ClusterRole` is cluster-scoped and can also grant access to cluster-scoped resources (such as `nodes` or `persistentvolumes`)
- D. A `Role` grants `cluster-admin` by default

<details><summary>Answer</summary>

**Correct answer:** C

`Role` defines permissions within a specific namespace, while `ClusterRole` defines cluster-wide permissions or reusable templates for namespace-scoped bindings. See [chapter 10](../../course/10/README.md).

Documentation: [Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#role-and-clusterrole).
</details>

### 23. **Why is granting the `escalate`, `bind`, or `impersonate` RBAC verbs to non-administrative users dangerous?**

- A. They allow users to delete `ConfigMap` objects
- B. They can be abused to grant themselves higher privileges (such as `cluster-admin`) or act as another privileged identity
- C. They disable `NetworkPolicy`
- D. They restart `kube-apiserver`

<details><summary>Answer</summary>

**Correct answer:** B

`impersonate` lets a caller act as another user/group, and `bind`/`escalate` can bypass Kubernetes' built-in privilege escalation prevention checks in RBAC. See [chapter 10](../../course/10/README.md).

Documentation: [RBAC Good Practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/#escalate-verb).
</details>

### 24. **In Kubernetes RBAC, why should wildcard (`"*"`) permissions in `verbs` or `resources` be avoided?**

- A. Wildcards automatically include sensitive resources (like `secrets`) and future CRDs, violating least privilege
- B. Wildcards cause YAML syntax errors
- C. Wildcards slow down `kube-scheduler`
- D. Wildcards only work in the `default` namespace

<details><summary>Answer</summary>

**Correct answer:** A

Explicit resource and verb lists prevent unintended access to secrets, pods/exec, or newly installed Custom Resource Definitions. See [chapter 10](../../course/10/README.md).

Documentation: [RBAC Good Practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/#least-privilege).
</details>

### 25. **What happens when a `PodSecurity` namespace label is set to `pod-security.kubernetes.io/warn=restricted` (without `enforce`)?**

- A. Non-compliant Pods are immediately rejected
- B. All existing Pods in the namespace are deleted
- C. The namespace is locked against all API calls
- D. Non-compliant Pods are allowed to run, but the API server returns a user-facing warning

<details><summary>Answer</summary>

**Correct answer:** D

`warn` and `audit` modes allow teams to test stricter Pod Security Standards safely before enabling `enforce`. See [chapter 11](../../course/11/README.md).

Documentation: [Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/#pod-security-admission-labels-for-namespaces).
</details>

### 26. **When creating a default-deny egress `NetworkPolicy` in a namespace, what common operational issue occurs if you do not explicitly allow DNS?**

- A. Pods cannot mount `emptyDir` volumes
- B. Pods cannot resolve Kubernetes Service names or external domains because UDP/TCP port 53 to `kube-dns` is blocked
- C. `kubelet` marks the node `NotReady`
- D. `etcd` stops accepting writes

<details><summary>Answer</summary>

**Correct answer:** B

A default-deny egress policy blocks all outbound traffic, including DNS queries to `kube-system/kube-dns` (UDP/TCP 53), unless an explicit egress rule permits it. See [chapter 13](../../course/13/README.md).

Documentation: [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/#default-deny-all-egress-traffic).
</details>

### 27. **Which Linux Mandatory Access Control (MAC) systems can be used on Kubernetes nodes to confine container file access and capabilities beyond standard DAC permissions?**

- A. `iptables` and `ipvs`
- B. `systemd` and `cron`
- C. `helm` and `kustomize`
- D. AppArmor and SELinux

<details><summary>Answer</summary>

**Correct answer:** D

AppArmor (common on Ubuntu and Debian) and SELinux (common on RHEL and Fedora) enforce mandatory access control policies on container processes. See [chapter 09](../../course/09/README.md).

Documentation: [Linux kernel security constraints for Pods and containers](https://kubernetes.io/docs/concepts/security/linux-kernel-security-constraints/).
</details>

### 28. **What is the difference between a Mutating admission webhook and a Validating admission webhook?**

- A. Mutating webhooks run first and can modify objects (e.g., injecting sidecars or defaults); Validating webhooks run afterward and only accept or reject objects
- B. Validating webhooks run before Authentication
- C. Mutating webhooks only apply to `Secret` objects
- D. Validating webhooks can modify Pod specs

<details><summary>Answer</summary>

**Correct answer:** A

Admission control runs in two phases: mutating admission first, then validating admission. Validating webhooks therefore see the object after all mutations and cannot change it. See [chapter 17](../../course/17/README.md).

Documentation: [Admission Control](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#admission-control-phases).
</details>

### 29. **Why is mounting a `Secret` as a volume often preferred over injecting it via environment variables?**

- A. Environment variables can be leaked more easily through crash dumps, debug logs, `/proc/<pid>/environ`, or child processes
- B. Mounted Secret volumes are automatically encrypted with AES-256 inside the container
- C. Environment variables cannot store strings longer than 16 characters
- D. Kubernetes does not support `secretKeyRef`

<details><summary>Answer</summary>

**Correct answer:** A

Secret volumes are backed by `tmpfs`, reduce accidental exposure in logs and child processes, and are updated when the `Secret` changes (except for `subPath` mounts). Environment variables keep the value from container start. Any process that can read the mounted file still gets the secret. See [chapter 12](../../course/12/README.md).

Documentation: [Secrets](https://kubernetes.io/docs/concepts/configuration/secret/).
</details>

### 30. **What does setting `immutable: true` on a `ConfigMap` or `Secret` accomplish?**

- A. It prevents the object from ever being deleted
- B. It prevents changes to the object's data and reduces the watch load on the API server
- C. It encrypts the `ConfigMap` in `etcd`
- D. It blocks Pods from mounting the object

<details><summary>Answer</summary>

**Correct answer:** B

The data of an immutable `ConfigMap` or `Secret` cannot be edited, and the flag cannot be reverted: the object must be deleted and recreated. This protects workloads from accidental changes. It is not an access control: a user with `delete` and `create` permissions can still replace the object. See [chapter 12](../../course/12/README.md).

Documentation: [Secrets](https://kubernetes.io/docs/concepts/configuration/secret/#secret-immutable).
</details>

### 31. **Which RBAC permission controls running commands or opening a shell in a running container (`kubectl exec`)?**

- A. `create` on `pods/exec`
- B. `get` on `pods`
- C. `list` on `deployments`
- D. `watch` on `events`

<details><summary>Answer</summary>

**Correct answer:** A

`pods/exec` is a subresource, and `create` on it lets a user run arbitrary commands inside containers, so it should be tightly restricted. `kubectl exec` also reads the Pod first, so the user normally needs `get` on `pods` as well. Before Kubernetes 1.35, `get` on `pods/exec` could be enough for a WebSocket connection, so do not grant it as if it were read-only. See [chapter 10](../../course/10/README.md).

Documentation: [Feature Gates](https://kubernetes.io/docs/reference/command-line-tools-reference/feature-gates/#AuthorizePodWebsocketUpgradeCreatePermission).
</details>

### 32. **Why should `seccompProfile.type: RuntimeDefault` be enabled on Pods?**

- A. It applies the container runtime's default syscall filter, blocking dozens of dangerous/unnecessary Linux syscalls
- B. It blocks all network traffic
- C. It grants `CAP_NET_ADMIN`
- D. It enables `hostIPC`

<details><summary>Answer</summary>

**Correct answer:** A

`RuntimeDefault` reduces the kernel attack surface with little compatibility impact for standard applications. Without a seccomp setting a container runs `Unconfined`, unless the kubelet has `seccompDefault` enabled. See [chapter 09](../../course/09/README.md).

Documentation: [Seccomp and Kubernetes](https://kubernetes.io/docs/reference/node/seccomp/).
</details>

### 33. **Which Kubernetes Audit stage represents the moment `kube-apiserver` has finished processing a request and sent the response to the client?**

- A. `RequestReceived`
- B. `ResponseStarted`
- C. `Panic`
- D. `ResponseComplete`

<details><summary>Answer</summary>

**Correct answer:** D

`ResponseComplete` is the final normal stage of an audit event, containing the response status code and outcome. See [chapter 14](../../course/14/README.md).

Documentation: [Auditing](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/).
</details>

### 34. **What is the effect of setting `capabilities.drop: ["ALL"]` on a container?**

- A. It drops all incoming network packets
- B. It deletes all volumes mounted in the Pod
- C. It removes the container from all Services
- D. It removes all Linux capabilities from the container process, requiring any needed capability (e.g., `NET_BIND_SERVICE`) to be explicitly added back

<details><summary>Answer</summary>

**Correct answer:** D

Dropping `ALL` capabilities and adding back only what is strictly required follows the principle of least privilege and is required by the `restricted` Pod Security Standard. See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#restricted).
</details>

## Kubernetes Threat Model - questions 35-44

### 35. **Under the STRIDE framework, an attacker using a stolen `ServiceAccount` token to impersonate a legitimate workload is an example of:**

- A. Denial of Service
- B. Spoofing
- C. Repudiation
- D. Tampering

<details><summary>Answer</summary>

**Correct answer:** B

Spoofing involves pretending to be another user, service, or system by using stolen or forged credentials. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 36. **Which STRIDE threat category is primarily mitigated by enabling tamper-evident Kubernetes Audit Logging sent to an external SIEM?**

- A. Repudiation
- B. Spoofing
- C. Denial of Service
- D. Elevation of Privilege

<details><summary>Answer</summary>

**Correct answer:** A

Repudiation occurs when an actor denies performing an action; immutable off-cluster audit logs provide non-repudiation and forensic accountability. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 37. **Why is mounting a `hostPath` volume that points to `/` or `/etc` into a Pod considered a severe security risk?**

- A. It allows the container to read or overwrite sensitive host files (such as `/etc/shadow`, SSH keys, or `/etc/kubernetes/manifests/`)
- B. It slows down image pulls
- C. It disables `CoreDNS`
- D. It prevents `livenessProbe` from running

<details><summary>Answer</summary>

**Correct answer:** A

`hostPath` mounts break filesystem isolation and can be directly exploited for privilege escalation and full node takeover. See [chapter 09](../../course/09/README.md).

Documentation: [Volume types: hostPath](https://kubernetes.io/docs/reference/storage/volume-types/#hostpath).
</details>

### 38. **In the Kubernetes Threat Model, what is a trust boundary?**

- A. The physical distance between two data centers
- B. The maximum number of Pods per node
- C. A boundary where the level of trust or privilege changes (e.g., between external internet and Ingress, between Pods in different namespaces, or between a container and the host kernel)
- D. A `PersistentVolume` capacity limit

<details><summary>Answer</summary>

**Correct answer:** C

Identifying trust boundaries helps architects place authentication, authorization, encryption, and isolation controls where privilege levels change. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 39. **What is lateral movement in the context of a compromised Kubernetes Pod?**

- A. Moving a Pod to another node during `kubectl drain`
- B. Scaling a Deployment from 2 to 4 replicas
- C. An attacker using a foothold in one compromised Pod to pivot to other Pods, namespaces, nodes, or cloud services
- D. Rolling back a failed Deployment

<details><summary>Answer</summary>

**Correct answer:** C

Without `NetworkPolicy`, least-privilege RBAC, and IMDS restrictions, a single compromised web container can often reach internal databases or other cluster services. See [chapter 15](../../course/15/README.md).

Documentation: [Threat Matrix for Kubernetes](https://microsoft.github.io/Threat-Matrix-for-Kubernetes/tactics/LateralMovement/).
</details>

### 40. **Why is Information Disclosure a concern when `kubectl` or application error messages expose stack traces, environment variables, or unauthenticated metrics endpoints?**

- A. They automatically delete `Secret` objects
- B. They cause `etcd` to lose quorum
- C. They disable TLS on Ingress
- D. They can reveal cluster versions, internal service names, tokens, or secrets that aid attacker reconnaissance

<details><summary>Answer</summary>

**Correct answer:** D

Reconnaissance data helps attackers tailor exploits to exact component versions and internal architecture. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 41. **Which attack vector specifically targets the software supply chain before code even runs in Kubernetes?**

- A. Compromising a third-party dependency, base image, or CI/CD pipeline to inject malicious code into built container images
- B. Running `kubectl delete pod`
- C. Exhausting node disk space with logs
- D. Misconfiguring a `NodePort` Service

<details><summary>Answer</summary>

**Correct answer:** A

Supply-chain attacks poison upstream dependencies or build pipelines so trusted-looking images carry backdoors into production. See [chapter 17](../../course/17/README.md).

Documentation: [SLSA: Supply chain threats](https://slsa.dev/spec/v1.2/threats-overview).
</details>

### 42. **What is the risk of allowing `hostIPC: true` on a Pod?**

- A. The Pod cannot use `ClusterIP` Services
- B. The Pod cannot be scheduled on worker nodes
- C. The container shares the host's Inter-Process Communication namespace, potentially allowing it to read or tamper with shared memory segments of host processes or other containers
- D. It disables `readOnlyRootFilesystem`

<details><summary>Answer</summary>

**Correct answer:** C

Sharing the host IPC namespace breaks memory isolation between processes using shared memory (`shm`). See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline).
</details>

### 43. **In the OWASP Kubernetes Top 10, what does "Missing Network Segmentation Controls" refer to?**

- A. Not using a Service Mesh for external DNS
- B. Using `ClusterIP` instead of `LoadBalancer`
- C. Having fewer than 3 worker nodes
- D. Allowing unrestricted flat pod-to-pod network communication across namespaces without `NetworkPolicy` enforcement

<details><summary>Answer</summary>

**Correct answer:** D

By default, all Pods in a cluster can communicate with each other, so missing segmentation makes lateral movement easy. The OWASP Kubernetes Top 10 lists this risk as K07 in the 2022 edition and as K05 in the 2025 edition. See [chapter 05](../../course/05/README.md).

Documentation: [OWASP Kubernetes Top 10](https://kubernetes-top10.owasp.org/).
</details>

### 44. **What is cryptojacking in a Kubernetes cluster?**

- A. Encrypting `etcd` at rest
- B. Rotating TLS certificates automatically
- C. Unauthorized deployment of cryptocurrency mining workloads (often via exposed APIs, dashboards, or compromised images) that hijack cluster compute resources
- D. Signing container images with Cosign

<details><summary>Answer</summary>

**Correct answer:** C

Cryptojacking is one of the most common financially motivated attacks against misconfigured Kubernetes clusters. See [chapter 16](../../course/16/README.md).

Documentation: [Threat Matrix for Kubernetes](https://microsoft.github.io/Threat-Matrix-for-Kubernetes/techniques/Resource%20hijacking/).
</details>

## Platform Security - questions 45-54

### 45. **What is the role of SPIFFE / SPIRE in cloud-native platform security?**

- A. Scanning YAML files for syntax errors
- B. Managing `PersistentVolume` snapshots
- C. Replacing `kube-scheduler`
- D. Providing standardized, cryptographically verifiable workload identities (SVIDs) for services across clusters and clouds

<details><summary>Answer</summary>

**Correct answer:** D

SPIFFE defines a universal identity standard for workloads, and SPIRE is its reference implementation for issuing short-lived X.509/JWT identities. See [chapter 18](../../course/18/README.md).

Documentation: [SPIFFE overview](https://spiffe.io/docs/latest/spiffe-about/overview/).
</details>

### 46. **How does TLS termination at an `Ingress` or `Gateway` differ from end-to-end TLS (or TLS passthrough / mTLS)?**

- A. TLS termination encrypts `etcd`
- B. End-to-end TLS does not use certificates
- C. They are identical in all cases
- D. TLS termination decrypts traffic at the edge proxy and may forward plaintext internally unless backend TLS/mTLS is also configured; end-to-end TLS keeps traffic encrypted all the way to the backend Pod

<details><summary>Answer</summary>

**Correct answer:** D

After termination at the edge, traffic to the backend may be plaintext. For sensitive workloads, combine edge TLS with backend TLS or internal mTLS so that traffic on the cluster network also stays encrypted. See [chapter 18](../../course/18/README.md).

Documentation: [Ingress: TLS](https://kubernetes.io/docs/concepts/services-networking/ingress/#tls).
</details>

### 47. **Why should CI/CD pipelines run container image vulnerability scanning (e.g., Trivy, Grype) and fail builds on critical CVEs?**

- A. To prevent known exploitable OS packages and application libraries from ever reaching the container registry or production cluster
- B. To automatically patch the host Linux kernel
- C. To replace Kubernetes RBAC
- D. To compress container images

<details><summary>Answer</summary>

**Correct answer:** A

Automated vulnerability gating in CI/CD prevents vulnerable artifacts from being promoted to production. See [chapter 17](../../course/17/README.md).

Documentation: [Trivy: vulnerability scanning](https://trivy.dev/docs/latest/scanner/vulnerability/).
</details>

### 48. **Why is continuous vulnerability scanning in a container registry needed even after an image has been pushed?**

- A. Images randomly change their SHA-256 digest
- B. The registry deletes unscanned `ConfigMap` objects
- C. New CVEs are disclosed daily for components in previously "clean" images that are already stored or deployed
- D. The `kubelet` must be restarted after each push

<details><summary>Answer</summary>

**Correct answer:** C

An image that passed CI scanning last month may become vulnerable today when a new CVE is disclosed; continuous registry scanning catches this drift. See [chapter 17](../../course/17/README.md).

Documentation: [Trivy: vulnerability scanning](https://trivy.dev/docs/latest/scanner/vulnerability/).
</details>

### 49. **In Kubernetes, what is the role of cert-manager?**

- A. Automating the issuance, renewal, and lifecycle management of TLS certificates from CAs (like Let's Encrypt, Vault, or internal PKI)
- B. Replacing `etcd`
- C. Enforcing `NetworkPolicy`
- D. Monitoring container syscalls

<details><summary>Answer</summary>

**Correct answer:** A

`cert-manager` reduces outage and security risks from expired or manually managed certificates by automating issuance and rotation. See [chapter 18](../../course/18/README.md).

Documentation: [cert-manager documentation](https://cert-manager.io/docs/).
</details>

### 50. **Why is eBPF increasingly used in modern cloud-native security tools (such as Cilium, Tetragon, and Falco)?**

- A. It replaces YAML with JSON
- B. It disables Linux namespaces
- C. It is a container image registry
- D. It allows safe, high-performance, in-kernel observability and enforcement of network policies and syscall security without modifying kernel source code

<details><summary>Answer</summary>

**Correct answer:** D

eBPF programs run in a verified sandbox inside the Linux kernel, providing deep visibility and low-overhead enforcement for networking and runtime security. See [chapter 13](../../course/13/README.md).

Documentation: [What is eBPF?](https://ebpf.io/what-is-ebpf/).
</details>

### 51. **What is the security benefit of GitOps (e.g., Argo CD or Flux) for deploying to Kubernetes clusters?**

- A. Developers need `cluster-admin` `kubectl` access to production
- B. GitOps encrypts all container images
- C. GitOps disables admission controllers
- D. Cluster changes come from a version-controlled, reviewed Git repository, which reduces the need for direct write access to the production API and makes configuration drift visible

<details><summary>Answer</summary>

**Correct answer:** D

GitOps provides an auditable change trail, pull-based deployment (fewer cluster credentials in CI), and automated drift reconciliation. The Git repository and the GitOps controller become critical assets, because write access to them can change the cluster. See [chapter 02](../../course/02/README.md).

Documentation: [OpenGitOps principles](https://opengitops.dev/).
</details>

### 52. **What is a Kubernetes Operator, and what security consideration applies when installing third-party Operators?**

- A. An Operator is a human cluster administrator
- B. An Operator is a custom controller that automates complex application lifecycles; because Operators often request broad RBAC permissions, their RBAC scope and image provenance must be carefully audited
- C. Operators cannot create Custom Resource Definitions
- D. Operators only run outside Kubernetes

<details><summary>Answer</summary>

**Correct answer:** B

Third-party Operators frequently ask for cluster-wide RBAC permissions; auditing their manifests and restricting them to least privilege is essential. See [chapter 10](../../course/10/README.md).

Documentation: [Operator pattern](https://kubernetes.io/docs/concepts/extend-kubernetes/operator/).
</details>

### 53. **Why should static credentials (such as long-lived cloud access keys or API tokens) never be committed to Git repositories?**

- A. Secrets in Git history are easily leaked, cloned, and harvested by automated scanners; secret scanning and external secret managers should be used instead
- B. Git cannot store text files
- C. Kubernetes rejects manifests stored in Git
- D. Git automatically encrypts all files with KMS

<details><summary>Answer</summary>

**Correct answer:** A

A secret deleted in a later commit still remains in Git history. Revoke or rotate it first; cleaning the history alone is not enough, because the value may already have been copied. See [chapter 06](../../course/06/README.md).

Documentation: [GitHub: Removing sensitive data from a repository](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).
</details>

### 54. **In platform observability, how do the three pillars (Logs, Metrics, and Traces) contribute to security?**

- A. They replace `NetworkPolicy`
- B. They encrypt `etcd`
- C. They prevent container breakouts directly
- D. They provide visibility into anomalous traffic spikes, failed auth attempts, unauthorized API calls, and cross-service attack paths

<details><summary>Answer</summary>

**Correct answer:** D

Strong observability enables timely detection, triage, and root-cause analysis of security incidents across distributed microservices. See [chapter 18](../../course/18/README.md).

Documentation: [Observability](https://kubernetes.io/docs/concepts/cluster-administration/observability/).
</details>

## Compliance and Security Frameworks - questions 55-60

### 55. **What is the primary focus of the MITRE ATT&CK framework and its Containers matrix?**

- A. A Linux kernel firewall
- B. A container image format specification
- C. A knowledge base of real-world adversary tactics, techniques, and procedures (TTPs) used to model threats and build detections
- D. A cloud billing standard

<details><summary>Answer</summary>

**Correct answer:** C

MITRE ATT&CK groups techniques by tactic (Initial Access, Execution, Persistence, Privilege Escalation, and others) to help defenders prioritize controls and detections. The Threat Matrix for Kubernetes is a separate Microsoft project that uses a similar structure. See [chapter 15](../../course/15/README.md).

Documentation: [MITRE ATT&CK Containers matrix](https://attack.mitre.org/matrices/enterprise/containers/).
</details>

### 56. **Which U.S. regulation governs the privacy and security of Protected Health Information (PHI) in healthcare workloads?**

- A. HIPAA
- B. PCI DSS
- C. CIS Benchmark
- D. SLSA

<details><summary>Answer</summary>

**Correct answer:** A

The Health Insurance Portability and Accountability Act (HIPAA) Security Rule requires safeguards for electronic PHI, including access control, audit controls, integrity protection, and transmission security. See [chapter 19](../../course/19/README.md).

Documentation: [45 CFR 164.312: Technical safeguards](https://www.ecfr.gov/current/title-45/subtitle-A/subchapter-C/part-164/subpart-C/section-164.312).
</details>

### 57. **Which European Union regulation governs personal data protection, privacy rights, and breach notification for individuals in the EU?**

- A. SOC 2
- B. FedRAMP
- C. NIST SP 800-190
- D. GDPR

<details><summary>Answer</summary>

**Correct answer:** D

The General Data Protection Regulation (GDPR) sets requirements for personal data handling, minimization, security, and breach notification. It protects people who are in the EU regardless of citizenship or residence, and it can also apply to organizations outside the EU. See [chapter 19](../../course/19/README.md).

Documentation: [European Commission: legal framework of EU data protection](https://commission.europa.eu/law/law-topic/data-protection/legal-framework-eu-data-protection_en).
</details>

### 58. **Which NIST publication specifically provides an Application Container Security Guide covering image, registry, orchestrator, container, and host OS security?**

- A. NIST SP 800-53
- B. ISO 27001
- C. NIST SP 800-190
- D. PCI DSS

<details><summary>Answer</summary>

**Correct answer:** C

NIST Special Publication 800-190 is the foundational NIST guide dedicated specifically to container and orchestrator security risks and countermeasures. See [chapter 19](../../course/19/README.md).

Documentation: [NIST SP 800-190](https://csrc.nist.gov/pubs/sp/800/190/final).
</details>

### 59. **What is the purpose of automated compliance checks (such as `kube-bench` or Trivy Kubernetes compliance scans) in a CI/CD or operational workflow?**

- A. To replace `kube-apiserver`
- B. To regularly verify that cluster configuration stays aligned with standards such as the CIS Benchmark or NSA/CISA guidance and to detect drift
- C. To build Docker images faster
- D. To disable audit logging

<details><summary>Answer</summary>

**Correct answer:** B

Repeated scans find configuration drift earlier than a point-in-time manual audit. A passed scan is evidence for the checked items only, not proof of full compliance. See [chapter 19](../../course/19/README.md).

Documentation: [kube-bench](https://github.com/aquasecurity/kube-bench).
</details>

### 60. **Which SOC 2 Trust Services Criteria are most directly supported by Kubernetes RBAC, encryption in transit and at rest, audit logging, and high availability?**

- A. Processing Integrity only
- B. Security, Availability, and Confidentiality
- C. Privacy only
- D. Availability only

<details><summary>Answer</summary>

**Correct answer:** B

SOC 2 reports evaluate controls against Security, Availability, Processing Integrity, Confidentiality, and Privacy. RBAC, encryption, and audit logging support Security and Confidentiality, and high availability supports Availability. The controls support the criteria but do not replace the independent SOC 2 examination. See [chapter 19](../../course/19/README.md).

Documentation: [AICPA: SOC suite of services](https://www.aicpa-cima.com/resources/landing/system-and-organization-controls-soc-suite-of-services).
</details>
