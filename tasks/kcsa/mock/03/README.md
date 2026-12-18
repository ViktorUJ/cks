# KCSA Mock Exam 03

## How to take this mock exam

This is a Markdown multiple-choice exam. Open this file in GitHub or a Markdown viewer; no AWS account, Terraform deployment, or `make` command is needed.

1. Use the time limit and closed-book instructions stated below.
2. Answer the questions without expanding the **Answer** sections.
3. When finished, reveal the answers, count your correct responses, and review the explanations where provided.

Use the [KCSA course](../../course/README.md) to revisit topics you missed.

---


> **Training simulation.** An original 60-question KCSA practice exam, not an official Linux Foundation exam.

Allow **90 minutes**. Work **closed-book**: do not use documentation, search, notes, tools, or external websites. Choose one best answer. Distribution: Overview 8, Cluster Component Security 13, Security Fundamentals 13, Threat Model 10, Platform Security 10, Compliance and Security Frameworks 6.

Mock 03 checks core terms and controls with short, direct questions. It does not repeat the scenarios of Mocks 01 and 02, although some topics overlap.

## Overview of Cloud Native Security - questions 1-8

### 1. **In the 4Cs of Cloud Native Security model, which layer forms the outermost foundation upon which all other layers depend?**

- A. Code
- B. Container
- C. Cloud (or the corporate data center / co-located servers)
- D. Cluster

<details><summary>Answer</summary>

**Correct answer:** C

The 4Cs model is layered from outside in: Cloud -> Cluster -> Container -> Code. A weakness in the outer Cloud/Infrastructure layer cannot be fully mitigated by inner layers alone. See [chapter 03](../../course/03/README.md).

Documentation: [Overview of Cloud Native Security (Kubernetes v1.28 docs source)](https://github.com/kubernetes/website/blob/release-1.28/content/en/docs/concepts/security/overview.md).
</details>

### 2. **Which statement best describes the "Shift Left" approach in cloud-native security?**

- A. Moving security controls exclusively to runtime monitoring tools
- B. Shifting all security responsibility to the cloud provider
- C. Integrating security checks (SAST, IaC scanning, image scanning) early in the development and CI/CD lifecycle
- D. Replacing RBAC with perimeter firewalls

<details><summary>Answer</summary>

**Correct answer:** C

Shift-left security catches vulnerabilities, secrets, and misconfigurations during coding and build stages before artifacts reach production clusters. See [chapter 06](../../course/06/README.md).

Documentation: [OWASP DevSecOps Guideline](https://owasp.org/projects/devsecops-guideline).
</details>

### 3. **In a managed Kubernetes service (e.g., EKS, GKE, AKS) under the Shared Responsibility Model, which task typically remains the customer's responsibility?**

- A. Physical security of the data center
- B. Patching the underlying virtualization hypervisor
- C. Maintaining redundant power supplies for control-plane hardware
- D. Configuring Kubernetes RBAC, NetworkPolicies, and securing container images

<details><summary>Answer</summary>

**Correct answer:** D

Cloud providers secure the physical infrastructure and managed control plane, while customers remain responsible for workload configuration, RBAC, network policies, and application code. See [chapter 04](../../course/04/README.md).

Documentation: [Shared responsibility for Amazon EKS](https://docs.aws.amazon.com/eks/latest/userguide/security.html).
</details>

### 4. **Why are minimal or "distroless" base images recommended for production containers?**

- A. They automatically encrypt all network traffic
- B. They reduce the attack surface by removing unnecessary shells, package managers, and libraries
- C. They bypass the need for Kubernetes NetworkPolicies
- D. They grant containers root privileges safely

<details><summary>Answer</summary>

**Correct answer:** B

Fewer installed binaries and libraries mean fewer CVEs and fewer "living off the land" tools available to an attacker if a container is compromised. See [chapter 06](../../course/06/README.md).

Documentation: [Distroless container images](https://github.com/GoogleContainerTools/distroless).
</details>

### 5. **What is the primary goal of Defense in Depth in a Kubernetes environment?**

- A. Relying on a single strong firewall at the cluster ingress
- B. Disabling all logging to prevent information disclosure
- C. Running all workloads in a single namespace for easier monitoring
- D. Applying multiple overlapping security controls across infrastructure, cluster, workload, and code layers

<details><summary>Answer</summary>

**Correct answer:** D

Defense in depth ensures that if one control fails (e.g., an application vulnerability), other layers (non-root container, NetworkPolicy, RBAC) contain the blast radius. See [chapter 02](../../course/02/README.md).

Documentation: [NIST Glossary: defense-in-depth](https://csrc.nist.gov/glossary/term/defense_in_depth).
</details>

### 6. **Which phase of the Cloud Native Security Lifecycle focuses on runtime anomaly detection, syscall monitoring, and incident response?**

- A. Runtime
- B. Develop
- C. Distribute
- D. Deploy

<details><summary>Answer</summary>

**Correct answer:** A

The CNCF Cloud Native Security Whitepaper divides the lifecycle into Develop, Distribute, Deploy, and Runtime. Runtime focuses on active threat detection and containment. See [chapter 14](../../course/14/README.md).

Documentation: [Cloud Native Security and Kubernetes](https://kubernetes.io/docs/concepts/security/cloud-native-security/).
</details>

### 7. **How does hard multitenancy differ from soft multitenancy in Kubernetes?**

- A. Soft multitenancy uses separate physical clusters; hard multitenancy uses namespaces
- B. Soft multitenancy does not allow RBAC
- C. Hard multitenancy disables TLS between control-plane components
- D. Hard multitenancy assumes tenants may be hostile or untrusted and requires stronger isolation boundaries (e.g., separate clusters or VM-backed sandboxes)

<details><summary>Answer</summary>

**Correct answer:** D

Soft multitenancy is suitable for trusted internal teams sharing a cluster via namespaces and RBAC, whereas hard multitenancy requires stronger isolation against malicious tenants. See [chapter 05](../../course/05/README.md).

Documentation: [Multi-tenancy](https://kubernetes.io/docs/concepts/security/multi-tenancy/).
</details>

### 8. **Which Linux kernel feature is primarily responsible for isolating process IDs, network interfaces, and mount points between containers on the same host?**

- A. cgroups
- B. iptables
- C. systemd
- D. Linux Namespaces

<details><summary>Answer</summary>

**Correct answer:** D

Linux namespaces provide visibility isolation (PID, net, mnt, ipc, uts, user), while cgroups enforce resource limits (CPU, memory, I/O). See [chapter 09](../../course/09/README.md).

Documentation: [namespaces(7)](https://man7.org/linux/man-pages/man7/namespaces.7.html).
</details>

## Kubernetes Cluster Component Security - questions 9-21

### 9. **Which control-plane component is the entry point for cluster state changes and runs authentication, authorization, and admission control on them?**

- A. `kube-apiserver`
- B. `kube-scheduler`
- C. `kube-controller-manager`
- D. `kube-proxy`

<details><summary>Answer</summary>

**Correct answer:** A

All REST requests that read or modify cluster state pass through `kube-apiserver`. It authenticates the caller and checks authorization; requests that create, update, or delete objects also pass admission control before the result is persisted to `etcd`. Read requests (`get`, `list`, `watch`) are not processed by admission control. See [chapter 07](../../course/07/README.md).

Documentation: [Controlling Access to the Kubernetes API](https://kubernetes.io/docs/concepts/security/controlling-access/).
</details>

### 10. **Why should direct network access to `etcd` be strictly restricted to the `kube-apiserver`?**

- A. `etcd` only supports HTTP traffic
- B. `etcd` schedules Pods directly onto worker nodes
- C. Restricting `etcd` improves DNS resolution speed
- D. Anyone with direct read/write access to `etcd` can bypass Kubernetes RBAC and read or alter all cluster state, including Secrets

<details><summary>Answer</summary>

**Correct answer:** D

`etcd` is the backing key-value store for the entire cluster. Direct access bypasses API server authentication, authorization, and audit logging. See [chapter 07](../../course/07/README.md).

Documentation: [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#securing-etcd-clusters).
</details>

### 11. **What is the purpose of configuring `--anonymous-auth=false` on the `kubelet`?**

- A. To disable TLS on the API server
- B. To stop containers from pulling public images
- C. To prevent unauthenticated requests to the Kubelet API (port 10250)
- D. To disable `ServiceAccount` token creation

<details><summary>Answer</summary>

**Correct answer:** C

Disabling anonymous authentication on the `kubelet` ensures that unauthenticated callers cannot query or execute commands via the Kubelet API. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet authentication/authorization](https://kubernetes.io/docs/reference/access-authn-authz/kubelet-authn-authz/#kubelet-authentication).
</details>

### 12. **Which `kubelet` authorization mode should be used in production instead of `AlwaysAllow`?**

- A. `None`
- B. `ABAC`
- C. `Anonymous`
- D. `Webhook`

<details><summary>Answer</summary>

**Correct answer:** D

`--authorization-mode=Webhook` delegates Kubelet API authorization decisions to `kube-apiserver` via SubjectAccessReview, preventing unauthorized node-level actions. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet authentication/authorization](https://kubernetes.io/docs/reference/access-authn-authz/kubelet-authn-authz/#kubelet-authorization).
</details>

### 13. **Why is the `Node` authorizer combined with the `NodeRestriction` admission plugin on `kube-apiserver`?**

- A. To allow worker nodes to read Secrets from any namespace
- B. To restrict each `kubelet` so it can only modify its own Node object and Pods bound to that node
- C. To disable scheduling on control-plane nodes
- D. To automatically upgrade `kubelet` binaries

<details><summary>Answer</summary>

**Correct answer:** B

Together, `Node` authorization and `NodeRestriction` prevent a compromised worker node from tampering with other nodes or reading arbitrary Secrets across the cluster. See [chapter 10](../../course/10/README.md).

Documentation: [Using Node Authorization](https://kubernetes.io/docs/reference/access-authn-authz/node/).
</details>

### 14. **What is the security benefit of enabling Kubelet client certificate rotation (`rotateCertificates: true`)?**

- A. It encrypts `etcd` snapshots automatically
- B. It replaces RBAC with mTLS
- C. It automatically requests a new kubelet client certificate as expiration approaches, so certificates do not have to be long-lived or renewed by hand
- D. It prevents Pods from using `hostNetwork`

<details><summary>Answer</summary>

**Correct answer:** C

With rotation enabled, the kubelet requests a new client certificate through the `certificates.k8s.io` API before the current one expires. This makes shorter certificate lifetimes practical and reduces the risk from expired or stolen node credentials. Rotation does not shorten the lifetime by itself: the signer sets it, and the `kube-controller-manager` default is one year. See [chapter 18](../../course/18/README.md).

Documentation: [Configure Certificate Rotation for the Kubelet](https://kubernetes.io/docs/tasks/tls/certificate-rotation/).
</details>

### 15. **How does `kube-apiserver` encrypt Kubernetes `Secret` objects at rest in `etcd`?**

- A. By enabling `base64` encoding on Secrets
- B. By passing an `EncryptionConfiguration` file via `--encryption-provider-config`
- C. By enabling `NetworkPolicy` in `kube-system`
- D. By setting `readOnlyRootFilesystem: true` on `etcd`

<details><summary>Answer</summary>

**Correct answer:** B

`--encryption-provider-config` configures encryption providers (such as `kms` or `secretbox`) so `kube-apiserver` encrypts specified resources before storing them in `etcd`. See [chapter 12](../../course/12/README.md).

Documentation: [Encrypting Confidential Data at Rest](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/).
</details>

### 16. **Why should `kube-controller-manager` and `kube-scheduler` listen on `127.0.0.1` (or a restricted interface) and require TLS and authentication for metrics, instead of being reachable on `0.0.0.0`?**

- A. To prevent unauthorized network clients from reading internal state or probing control-plane endpoints
- B. To prevent Pods from scheduling
- C. Because they do not support IPv4
- D. To disable `kube-proxy`

<details><summary>Answer</summary>

**Correct answer:** A

Current versions serve only HTTPS with authentication and authorization (ports 10257 and 10259), but the default `--bind-address` is still `0.0.0.0`, and the health paths are exempt from authorization by default. Binding to localhost or a restricted interface limits who can reach telemetry and operational endpoints. See [chapter 07](../../course/07/README.md).

Documentation: [kube-scheduler reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-scheduler/).
</details>

### 17. **What is the primary security risk of mounting the container runtime socket (e.g., `/run/containerd/containerd.sock` or `/var/run/docker.sock`) into a Pod?**

- A. The Pod cannot pull images from private registries
- B. The Pod gains effective root-level control over the host's container runtime, enabling trivial container breakout
- C. The Pod loses access to CoreDNS
- D. The Pod is automatically evicted by `kube-scheduler`

<details><summary>Answer</summary>

**Correct answer:** B

Access to the runtime socket allows a process inside the container to spawn privileged containers mounting the host filesystem (`/`), resulting in full node compromise. See [chapter 08](../../course/08/README.md).

Documentation: [Kubernetes API Server Bypass Risks](https://kubernetes.io/docs/concepts/security/api-server-bypass-risks/#runtime-socket).
</details>

### 18. **Which component is responsible for maintaining network rules on nodes so that Kubernetes `Service` IPs route to backing Pods?**

- A. `kube-proxy` (or a CNI replacement like Cilium)
- B. `kube-scheduler`
- C. `etcd`
- D. `cloud-controller-manager`

<details><summary>Answer</summary>

**Correct answer:** A

`kube-proxy` (or eBPF-based CNI dataplanes) implements Service virtual IPs and load balancing on each node. See [chapter 08](../../course/08/README.md).

Documentation: [kube-proxy reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-proxy/).
</details>

### 19. **In Kubernetes PKI, what is the role of the Cluster Certificate Authority (CA)?**

- A. To scan container images for CVEs
- B. To sign and validate TLS certificates used for mutual authentication between control-plane components, kubelets, and clients
- C. To enforce Pod Security Standards
- D. To manage container cgroups

<details><summary>Answer</summary>

**Correct answer:** B

Kubernetes relies on X.509 certificates signed by trusted CAs to authenticate components and encrypt control-plane communications. See [chapter 18](../../course/18/README.md).

Documentation: [PKI certificates and requirements](https://kubernetes.io/docs/setup/best-practices/certificates/).
</details>

### 20. **Why should the `kubelet` read-only port (`--read-only-port`, historically 10255) be disabled (`0`) in production?**

- A. It exposes unauthenticated information about Pods and node state to anyone who can reach the node
- B. It prevents `kubectl logs` from working
- C. It disables liveness probes
- D. It blocks `etcd` replication

<details><summary>Answer</summary>

**Correct answer:** A

The read-only port serves Pod specifications, node state, and metrics without authentication or authorization, so anyone who can reach the node can read them. In the kubelet configuration file `readOnlyPort` defaults to `0` (disabled); verify that it has not been enabled. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet Configuration (v1beta1)](https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/).
</details>

### 21. **Which Kubernetes object lets a cluster administrator run untrusted workloads in a stronger sandboxed runtime (such as gVisor or Kata Containers)?**

- A. `StorageClass`
- B. `PriorityClass`
- C. `RuntimeClass`
- D. `IngressClass`

<details><summary>Answer</summary>

**Correct answer:** C

`RuntimeClass` lets Pods select an alternative container runtime handler (e.g., `runsc` for gVisor or `kata`) for stronger kernel/VM isolation. See [chapter 05](../../course/05/README.md).

Documentation: [Runtime Class](https://kubernetes.io/docs/concepts/containers/runtime-class/).
</details>

## Kubernetes Security Fundamentals - questions 22-34

### 22. **What is the difference between Authentication and Authorization in Kubernetes?**

- A. Authentication verifies who the caller is; Authorization determines whether that identity is permitted to perform the requested action
- B. Authentication decides what actions are allowed; Authorization verifies identity
- C. Both are handled exclusively by `etcd`
- D. Authorization happens before Authentication

<details><summary>Answer</summary>

**Correct answer:** A

Every API request is first authenticated (identity established) and then authorized (e.g., via RBAC). Requests that create, update, or delete objects are then also evaluated by admission controllers; read requests are not. See [chapter 10](../../course/10/README.md).

Documentation: [Controlling Access to the Kubernetes API](https://kubernetes.io/docs/concepts/security/controlling-access/).
</details>

### 23. **Which RBAC object grants the permissions of a referenced `ClusterRole` only within a single namespace?**

- A. `ClusterRoleBinding`
- B. `RoleBinding`
- C. `ServiceAccount`
- D. `ResourceQuota`

<details><summary>Answer</summary>

**Correct answer:** B

A `RoleBinding` referencing a `ClusterRole` scopes those permissions strictly to the namespace where the `RoleBinding` resides. See [chapter 10](../../course/10/README.md).

Documentation: [Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding).
</details>

### 24. **A Pod does not need to communicate with the Kubernetes API server. Which setting prevents the default ServiceAccount token from being mounted into the Pod?**

- A. `readOnlyRootFilesystem: true`
- B. `runAsNonRoot: true`
- C. `allowPrivilegeEscalation: false`
- D. `automountServiceAccountToken: false`

<details><summary>Answer</summary>

**Correct answer:** D

Setting `automountServiceAccountToken: false` on the Pod or ServiceAccount reduces credential exposure if the container is compromised. See [chapter 10](../../course/10/README.md).

Documentation: [Configure Service Accounts for Pods](https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/#opt-out-of-api-credential-automounting).
</details>

### 25. **Why are projected, time-bound `ServiceAccount` tokens (TokenRequest API) more secure than legacy static Secret-based tokens?**

- A. They are stored in plaintext in `ConfigMap` objects
- B. They grant `cluster-admin` privileges automatically
- C. They are short-lived, audience-bound, and automatically rotated by the `kubelet`
- D. They do not require TLS

<details><summary>Answer</summary>

**Correct answer:** C

Bound, expiring tokens limit the blast radius and replay window if a token is exfiltrated from a compromised Pod. See [chapter 10](../../course/10/README.md).

Documentation: [Service Accounts](https://kubernetes.io/docs/concepts/security/service-accounts/).
</details>

### 26. **Which built-in Pod Security Standard profile enforces the strictest hardening (non-root, dropping `ALL` capabilities, a `RuntimeDefault` or `Localhost` seccomp profile, and no privilege escalation)?**

- A. `privileged`
- B. `baseline`
- C. `restricted`
- D. `minimal`

<details><summary>Answer</summary>

**Correct answer:** C

The `restricted` profile follows current Pod hardening best practices, whereas `baseline` prevents known privilege escalations and `privileged` is unrestricted. See [chapter 11](../../course/11/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#restricted).
</details>

### 27. **How does the built-in `PodSecurity` admission controller know which Pod Security Standard level to enforce in a namespace?**

- A. Via specific namespace labels (e.g., `pod-security.kubernetes.io/enforce=restricted`)
- B. Via a `ConfigMap` in `kube-system`
- C. Via annotations on `kube-proxy`
- D. Via `NetworkPolicy` selectors

<details><summary>Answer</summary>

**Correct answer:** A

Pod Security Admission uses namespace labels with modes `enforce`, `audit`, and `warn` to apply `privileged`, `baseline`, or `restricted` standards. See [chapter 11](../../course/11/README.md).

Documentation: [Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/#pod-security-admission-labels-for-namespaces).
</details>

### 28. **Why might a valid `NetworkPolicy` object fail to block any traffic in a cluster?**

- A. `NetworkPolicy` only works for `NodePort` services
- B. `kube-scheduler` is not running
- C. The cluster is using a CNI plugin that does not implement `NetworkPolicy` enforcement
- D. The Pods do not have `readOnlyRootFilesystem: true`

<details><summary>Answer</summary>

**Correct answer:** C

`NetworkPolicy` resources are enforced by the network plugin (CNI). If the CNI (e.g., Flannel without a policy engine) does not support them, policies have no effect. See [chapter 13](../../course/13/README.md).

Documentation: [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/#prerequisites).
</details>

### 29. **What does a `NetworkPolicy` with `podSelector: {}`, `policyTypes: ["Ingress"]`, and no `ingress` rules do in a namespace?**

- A. Allows all ingress traffic
- B. Denies all ingress traffic to all Pods in that namespace by default
- C. Denies all egress traffic from all Pods in that namespace
- D. Blocks DNS queries to `kube-dns`

<details><summary>Answer</summary>

**Correct answer:** B

Selecting all Pods (`{}`) with `Ingress` in `policyTypes` and an empty/omitted `ingress` list creates a default-deny ingress baseline for the namespace. See [chapter 13](../../course/13/README.md).

Documentation: [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/#default-deny-all-ingress-traffic).
</details>

### 30. **Which Kubernetes Audit Policy level records event metadata, the request body, and the response body?**

- A. `None`
- B. `RequestResponse`
- C. `Metadata`
- D. `Request`

<details><summary>Answer</summary>

**Correct answer:** B

`RequestResponse` is the most verbose audit level, logging metadata plus both request and response payloads (which also increases storage and memory overhead). See [chapter 14](../../course/14/README.md).

Documentation: [Auditing](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/#audit-policy).
</details>

### 31. **What is the effect of setting `readOnlyRootFilesystem: true` in a container's `securityContext`?**

- A. The container's root filesystem is mounted read-only, preventing attackers from writing malware or altering binaries on the root filesystem
- B. The container cannot mount any `emptyDir` volumes
- C. The container runs as UID 0
- D. The container cannot make outbound network connections

<details><summary>Answer</summary>

**Correct answer:** A

A read-only root filesystem prevents runtime tampering with application files; writable scratch space can still be provided explicitly via mounted volumes like `emptyDir`. See [chapter 09](../../course/09/README.md).

Documentation: [Configure a Security Context](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/).
</details>

### 32. **Why is base64 encoding in a Kubernetes `Secret` manifest not considered encryption?**

- A. Base64 requires a hardware security module (HSM)
- B. Base64 only works on binary files
- C. Base64 is a trivial, reversible encoding scheme that anyone can decode without a key
- D. Base64 is deprecated in Kubernetes 1.30+

<details><summary>Answer</summary>

**Correct answer:** C

Base64 only represents arbitrary bytes in ASCII. Protecting Secrets requires RBAC least privilege, encryption at rest in `etcd`, and ideally external secret managers. See [chapter 12](../../course/12/README.md).

Documentation: [Good practices for Kubernetes Secrets](https://kubernetes.io/docs/concepts/security/secrets-good-practices/).
</details>

### 33. **Which Linux security mechanism restricts the specific system calls (syscalls) a container process is allowed to invoke on the host kernel?**

- A. `kube-proxy`
- B. `LimitRange`
- C. `Ingress`
- D. `seccomp`

<details><summary>Answer</summary>

**Correct answer:** D

`seccomp` (Secure Computing Mode) filters syscalls, significantly reducing the kernel attack surface exposed to containerized processes. See [chapter 09](../../course/09/README.md).

Documentation: [Restrict a Container's Syscalls with seccomp](https://kubernetes.io/docs/tutorials/security/seccomp/).
</details>

### 34. **What is the primary purpose of `allowPrivilegeEscalation: false` in a container's `securityContext`?**

- A. To prevent the container from scaling horizontally
- B. To block `kubectl exec` into the container
- C. To disable `ResourceQuota`
- D. To ensure a process cannot gain more privileges than its parent process (e.g., via `setuid` binaries)

<details><summary>Answer</summary>

**Correct answer:** D

`allowPrivilegeEscalation: false` sets the `no_new_privs` flag on the container process, blocking `setuid`/`setgid` privilege escalation. See [chapter 09](../../course/09/README.md).

Documentation: [Configure a Security Context](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/).
</details>

## Kubernetes Threat Model - questions 35-44

### 35. **Under the STRIDE threat model, an attacker modifying a container image in transit or in a registry is an example of:**

- A. Tampering
- B. Spoofing
- C. Repudiation
- D. Denial of Service

<details><summary>Answer</summary>

**Correct answer:** A

Tampering involves unauthorized modification of data, code, or artifacts (such as container images or manifests). See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 36. **Which Pod setting poses the highest risk of node-wide packet sniffing and bypassing pod-level network isolation?**

- A. `restartPolicy: Always`
- B. `dnsPolicy: ClusterFirst`
- C. `hostNetwork: true`
- D. `terminationGracePeriodSeconds: 30`

<details><summary>Answer</summary>

**Correct answer:** C

`hostNetwork: true` places the Pod in the node's network namespace, exposing host interfaces, localhost services, and node traffic. See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline).
</details>

### 37. **Why is setting `hostPID: true` on a Pod dangerous in production?**

- A. It prevents the Pod from accessing `ConfigMap` objects
- B. It disables `livenessProbe`
- C. It forces the Pod to run on the control plane
- D. It allows the container to see all processes running on the host node, potentially leaking secrets from process arguments or enabling process injection

<details><summary>Answer</summary>

**Correct answer:** D

Sharing the host PID namespace breaks process isolation between the container and the host OS (and other containers on the node). See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline).
</details>

### 38. **How do `ResourceQuota` and `LimitRange` help mitigate Denial of Service (DoS) threats in a multi-tenant cluster?**

- A. By encrypting all pod-to-pod traffic
- B. By scanning container images for malware
- C. By capping CPU, memory, and object counts so a compromised or buggy workload cannot exhaust node or control-plane resources
- D. By rotating `etcd` certificates

<details><summary>Answer</summary>

**Correct answer:** C

Without resource bounds, one compromised or buggy Pod (for example, a memory leak) can starve co-located workloads and destabilize the node. `ResourceQuota` caps the total for a namespace, while `LimitRange` sets defaults and bounds for individual containers and Pods. A fork bomb is a different case: it is contained by the kubelet PID limit (`podPidsLimit`), not by these objects. See [chapter 16](../../course/16/README.md).

Documentation: [Resource Quotas](https://kubernetes.io/docs/concepts/policy/resource-quotas/).
</details>

### 39. **Which of the following is a classic persistence technique used by an attacker after gaining write access to a Kubernetes cluster?**

- A. Running `kubectl get nodes`
- B. Viewing Pod logs with `kubectl logs`
- C. Deploying a hidden `CronJob` or malicious `DaemonSet` that restarts backdoor Pods automatically
- D. Creating a `ConfigMap` with non-sensitive flags

<details><summary>Answer</summary>

**Correct answer:** C

Malicious `DaemonSet` objects, `CronJob` objects, or rogue `ServiceAccount` bindings ensure the attacker retains access even if individual Pods are deleted. See [chapter 16](../../course/16/README.md).

Documentation: [Threat Matrix for Kubernetes](https://microsoft.github.io/Threat-Matrix-for-Kubernetes/techniques/Kubernetes%20CronJob/).
</details>

### 40. **What is the main risk when application Pods on cloud worker nodes can freely query the Cloud Instance Metadata Service (IMDS, e.g., `169.254.169.254`)?**

- A. Pods will lose DNS resolution
- B. `kubelet` will stop reporting node status
- C. `etcd` snapshots will fail
- D. Pods may steal the node's cloud IAM role credentials and pivot into cloud resources outside the cluster

<details><summary>Answer</summary>

**Correct answer:** D

Unrestricted IMDS access allows a compromised container to obtain temporary cloud credentials attached to the worker VM. Mitigations include requiring IMDSv2 with a hop limit of 1 (AWS), workload identity instead of broad node roles, and an egress `NetworkPolicy`. A `hostNetwork` Pod can still bypass the hop limit and Pod network policies. See [chapter 04](../../course/04/README.md).

Documentation: [Identity and Access Management (Amazon EKS best practices)](https://docs.aws.amazon.com/eks/latest/best-practices/identity-and-access-management.html).
</details>

### 41. **What is a "container breakout" (or container escape)?**

- A. A process inside a container exploiting a misconfiguration or kernel flaw to gain unauthorized access to the underlying host OS
- B. A container crashing due to an Out-Of-Memory (OOM) kill
- C. A Pod being evicted during `kubectl drain`
- D. A container failing its readiness probe

<details><summary>Answer</summary>

**Correct answer:** A

Container breakout breaches the isolation boundary between the container and the host node, often via `privileged: true`, dangerous capabilities (`CAP_SYS_ADMIN`), `hostPath` mounts, or kernel CVEs. See [chapter 16](../../course/16/README.md).

Documentation: [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/).
</details>

### 42. **In the OWASP Kubernetes Top 10, granting a developer `cluster-admin` when they only need to debug Pods in one namespace illustrates which risk?**

- A. Insecure Workload Configurations
- B. Overly Permissive Authorization (RBAC) Configurations
- C. Missing Network Segmentation
- D. Inadequate Logging and Monitoring

<details><summary>Answer</summary>

**Correct answer:** B

Broad permissions violate least privilege and increase the blast radius of credential theft or human error. The OWASP Kubernetes Top 10 lists this risk as K03 "Overly Permissive RBAC Configurations" in the 2022 edition and as K02 "Overly Permissive Authorization Configurations" in the 2025 edition. See [chapter 05](../../course/05/README.md).

Documentation: [OWASP Kubernetes Top 10](https://kubernetes-top10.owasp.org/).
</details>

### 43. **Why is granting `CAP_SYS_ADMIN` to a container considered nearly equivalent to running it as `privileged: true`?**

- A. It grants a wide range of powerful kernel administrative operations (such as mounting filesystems) that can be abused for host escape
- B. It only allows binding to port 80
- C. It disables `seccomp` automatically
- D. It grants `cluster-admin` in Kubernetes RBAC

<details><summary>Answer</summary>

**Correct answer:** A

`CAP_SYS_ADMIN` is an overloaded Linux capability that permits many privileged kernel operations, which makes container escape significantly easier. It is still not identical to `privileged: true`, which also grants all capabilities and access to host devices. See [chapter 09](../../course/09/README.md).

Documentation: [capabilities(7)](https://man7.org/linux/man-pages/man7/capabilities.7.html).
</details>

### 44. **Which Kubernetes control directly helps detect unauthorized API calls and supports forensic investigation after a security incident?**

- A. `HorizontalPodAutoscaler`
- B. Kubernetes Audit Logging
- C. `ExternalName` Services
- D. `PodDisruptionBudget`

<details><summary>Answer</summary>

**Correct answer:** B

Audit logs provide a chronological record of who did what, when, and on which resource in the Kubernetes API server. See [chapter 14](../../course/14/README.md).

Documentation: [Auditing](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/).
</details>

## Platform Security - questions 45-54

### 45. **What does cryptographic container image signing (e.g., using Sigstore Cosign) primarily verify before a workload is deployed?**

- A. That the container has zero runtime memory leaks
- B. That the image was signed by an expected, trusted identity and has not been changed since signing
- C. That the cluster has `NetworkPolicy` enabled
- D. That `etcd` is encrypted at rest

<details><summary>Answer</summary>

**Correct answer:** B

Verifying a signature against a trusted key or identity proves artifact integrity and origin, which protects the supply chain from tampered or rogue images. It does not prove that the image is free of vulnerabilities. See [chapter 17](../../course/17/README.md).

Documentation: [Sigstore: Verifying Signatures](https://docs.sigstore.dev/cosign/verifying/verify/).
</details>

### 46. **Why is referencing container images by immutable digest (`image@sha256:...`) safer than using mutable tags like `:latest`?**

- A. Digests are smaller to download
- B. `:latest` tags are blocked by `kube-scheduler`
- C. Digests automatically enable mTLS
- D. A mutable tag can be overwritten in the registry with a different (potentially malicious) image, whereas a digest cryptographically pins the exact image content

<details><summary>Answer</summary>

**Correct answer:** D

Pinning images by SHA-256 digest ensures deterministic, tamper-evident deployments across environments. See [chapter 06](../../course/06/README.md).

Documentation: [Images](https://kubernetes.io/docs/concepts/containers/images/#image-names).
</details>

### 47. **Which Kubernetes extensibility mechanism allows policy engines such as Kyverno or OPA Gatekeeper to reject non-compliant objects (e.g., missing labels or images from unapproved registries) before they are stored in `etcd`?**

- A. `kube-proxy`
- B. Validating admission webhooks
- C. `EndpointSlice`
- D. `PersistentVolumeClaim`

<details><summary>Answer</summary>

**Correct answer:** B

Validating admission webhooks are called after authentication, authorization, and mutating admission, and they can reject objects that violate organizational policy. The built-in `ValidatingAdmissionPolicy` is an alternative for checks that can be written in CEL without an external webhook; it cannot verify image signatures, because it does not call a registry. See [chapter 17](../../course/17/README.md).

Documentation: [Dynamic Admission Control](https://kubernetes.io/docs/reference/access-authn-authz/extensible-admission-controllers/).
</details>

### 48. **How does a Service Mesh (such as Istio or Linkerd) enhance security for east-west (pod-to-pod) traffic?**

- A. By replacing the Linux kernel
- B. By scanning Dockerfiles during CI
- C. By encrypting `etcd` backups
- D. By providing automatic mutual TLS (mTLS), cryptographic workload identity, and L7 authorization policies

<details><summary>Answer</summary>

**Correct answer:** D

A service mesh encrypts traffic in transit between services and authenticates both client and server workloads using short-lived certificates (often via SPIFFE/SPIRE). See [chapter 18](../../course/18/README.md).

Documentation: [Istio security](https://istio.io/latest/docs/concepts/security/).
</details>

### 49. **What is the primary purpose of an SBOM (Software Bill of Materials) in cloud-native supply chain security?**

- A. To list all open TCP ports on a worker node
- B. To replace Kubernetes RBAC
- C. To provide a machine-readable inventory of all software components, libraries, and dependencies inside an artifact for rapid vulnerability tracking
- D. To store encrypted database passwords

<details><summary>Answer</summary>

**Correct answer:** C

An SBOM (e.g., SPDX or CycloneDX) enables teams to quickly identify whether a newly disclosed CVE affects any deployed container images. See [chapter 17](../../course/17/README.md).

Documentation: [SPDX](https://spdx.dev/).
</details>

### 50. **What does SLSA (Supply-chain Levels for Software Artifacts) primarily address?**

- A. Network load balancing between Ingress controllers
- B. Ensuring build integrity and verifiable provenance to prevent tampering across the software supply chain
- C. Automated horizontal Pod autoscaling
- D. Configuring Linux `sysctl` parameters

<details><summary>Answer</summary>

**Correct answer:** B

SLSA defines tracks with progressive levels and recommends provenance attestations that describe how, where, and from what source an artifact was built. SLSA does not state that the code itself is free of vulnerabilities. See [chapter 17](../../course/17/README.md).

Documentation: [SLSA specification](https://slsa.dev/spec/v1.2/).
</details>

### 51. **What is the primary role of a runtime threat-detection tool such as Falco in Kubernetes?**

- A. To monitor runtime behavior (syscalls, file access, network activity) and alert on suspicious activity on nodes and inside running containers
- B. To compile Go applications
- C. To manage DNS records for external domains
- D. To provision cloud VPCs

<details><summary>Answer</summary>

**Correct answer:** A

Runtime detection finds activity after deployment, such as an unexpected shell or reading `/etc/shadow`, that static scanning cannot see. Falco detects and alerts; blocking or response needs another component, for example a response engine that receives its alerts or a tool with in-kernel enforcement. See [chapter 18](../../course/18/README.md).

Documentation: [Falco documentation](https://falco.org/docs/).
</details>

### 52. **Why should private container registries enforce authentication and role-based access control (push vs. pull separation)?**

- A. To prevent unauthorized users or compromised CI jobs from pushing tampered images into production repositories
- B. To make image layers larger
- C. To bypass `imagePullSecrets`
- D. To disable vulnerability scanning

<details><summary>Answer</summary>

**Correct answer:** A

Separating pull-only cluster credentials from push-enabled CI credentials means that a compromised cluster cannot poison the central registry, and push rights stay limited to trusted pipelines. See [chapter 17](../../course/17/README.md).

Documentation: [Harbor: user permissions by role](https://goharbor.io/docs/main/administration/managing-users/).
</details>

### 53. **What is the security advantage of using an external secrets manager (e.g., HashiCorp Vault, AWS Secrets Manager) integrated with Kubernetes via the Secrets Store CSI Driver or External Secrets Operator?**

- A. It eliminates the need for TLS
- B. It allows Pods to run as root safely
- C. It disables RBAC checks on Secrets
- D. It centralizes secret lifecycle management, access policy, auditing, and rotation, so secret values do not have to be kept in Git

<details><summary>Answer</summary>

**Correct answer:** D

External secret managers provide central access policies, audit trails, dynamic credentials, and rotation. The integrations differ: the Secrets Store CSI Driver can mount values into a Pod without creating a Kubernetes `Secret`, while External Secrets Operator synchronizes values into native `Secret` objects. Those objects are stored in `etcd` and still need RBAC and encryption at rest. See [chapter 12](../../course/12/README.md).

Documentation: [Secrets Store CSI Driver](https://secrets-store-csi-driver.sigs.k8s.io/).
</details>

### 54. **In Kubernetes, what is the purpose of a `ValidatingAdmissionPolicy` (introduced as a native CEL-based feature)?**

- A. To enforce custom policy checks directly inside `kube-apiserver` using CEL expressions without deploying an external webhook server
- B. To encrypt `PersistentVolume` objects
- C. To replace `kube-scheduler`
- D. To perform container image builds

<details><summary>Answer</summary>

**Correct answer:** A

`ValidatingAdmissionPolicy` uses Common Expression Language (CEL) in-process within `kube-apiserver`, reducing operational complexity and latency compared to external webhooks. See [chapter 17](../../course/17/README.md).

Documentation: [Validating Admission Policy](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/).
</details>

## Compliance and Security Frameworks - questions 55-60

### 55. **Which industry benchmark provides prescriptive configuration checks for hardening `kube-apiserver`, `etcd`, `kubelet`, and worker nodes (often automated with tools like `kube-bench`)?**

- A. OWASP API Security Top 10
- B. CIS Kubernetes Benchmark
- C. GDPR
- D. ISO 9001

<details><summary>Answer</summary>

**Correct answer:** B

The Center for Internet Security (CIS) Kubernetes Benchmark is the standard configuration hardening baseline for Kubernetes clusters. See [chapter 05](../../course/05/README.md).

Documentation: [CIS Kubernetes Benchmark](https://www.cisecurity.org/benchmark/kubernetes).
</details>

### 56. **Which U.S. government joint publication provides actionable Kubernetes hardening guidance covering Pod security, network separation, authentication, logging, and upgrading?**

- A. HIPAA Privacy Rule
- B. PCI DSS v1
- C. SOC 1
- D. NSA and CISA Kubernetes Hardening Guidance

<details><summary>Answer</summary>

**Correct answer:** D

The NSA/CISA Kubernetes Hardening Guidance is a widely referenced framework for securing Kubernetes clusters and workloads. See [chapter 19](../../course/19/README.md).

Documentation: [Kubernetes blog: NSA/CISA Kubernetes Hardening Guidance](https://kubernetes.io/blog/2021/10/05/nsa-cisa-kubernetes-hardening-guidance/).
</details>

### 57. **How does Policy-as-Code (e.g., OPA/Rego or Kyverno policies stored in Git) support compliance audits?**

- A. It provides version-controlled, repeatable, and auditable enforcement of security and regulatory controls across clusters
- B. It eliminates the need for backups
- C. It replaces all human security reviews
- D. It disables Kubernetes audit logs

<details><summary>Answer</summary>

**Correct answer:** A

Storing policies as code enables automated compliance checks in CI/CD and admission control, along with clear audit evidence of what controls were active at any point in time. See [chapter 19](../../course/19/README.md).

Documentation: [OPA for Kubernetes](https://www.openpolicyagent.org/docs/kubernetes).
</details>

### 58. **Which compliance standard specifically governs organizations that store, process, or transmit payment cardholder data?**

- A. CIS Benchmark
- B. SLSA
- C. PCI DSS
- D. MITRE ATT&CK

<details><summary>Answer</summary>

**Correct answer:** C

The Payment Card Industry Data Security Standard (PCI DSS) sets requirements for network security controls, encryption, access control, and logging in cardholder data environments. Network segmentation is not itself a PCI DSS requirement, but it is recommended because it can reduce the scope of the assessment. See [chapter 19](../../course/19/README.md).

Documentation: [PCI Security Standards Council](https://www.pcisecuritystandards.org/standards/pci-dss/).
</details>

### 59. **Which framework provides a structured cybersecurity risk management approach organized around functions such as Govern, Identify, Protect, Detect, Respond, and Recover?**

- A. STRIDE
- B. NIST Cybersecurity Framework (CSF)
- C. SPDX
- D. CNI

<details><summary>Answer</summary>

**Correct answer:** B

The NIST Cybersecurity Framework (CSF 2.0) provides high-level organizational functions for managing and reducing cybersecurity risk. See [chapter 19](../../course/19/README.md).

Documentation: [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework).
</details>

### 60. **In vulnerability management, what is the role of CVE identifiers and the NVD (National Vulnerability Database)?**

- A. To issue TLS certificates for Kubernetes clusters
- B. To enforce `NetworkPolicy` rules
- C. To provide standard identifiers for publicly known vulnerabilities and additional data, such as severity scores (CVSS)
- D. To manage Kubernetes `ServiceAccount` tokens

<details><summary>Answer</summary>

**Correct answer:** C

The CVE Program assigns the identifiers; the NVD, run by NIST, adds data such as CVSS scores and affected products. Scanners and security teams use both to track and prioritize known flaws. Since April 2026 the NVD enriches only CVEs that meet its prioritization criteria, so a missing NVD score does not mean that a vulnerability is harmless. See [chapter 06](../../course/06/README.md).

Documentation: [NIST: NVD operations update](https://www.nist.gov/news-events/news/2026/04/nist-updates-nvd-operations-address-record-cve-growth).
</details>
