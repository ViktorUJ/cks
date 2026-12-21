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

In Mock 03 many questions describe a short work situation, and the wrong answers are close to the correct one. Read every option before you choose. Some topics overlap with Mocks 01 and 02, but the questions are different.

## Overview of Cloud Native Security - questions 1-8

### 1. **A company runs a cluster on its own virtual machines. An attacker gets administrator access to the virtualization platform and can read the disks of every node. Which statement describes this situation best in the 4Cs model?**

- A. The Cluster layer is compromised, but strict RBAC rules still protect the node disks
- B. The Cloud layer is compromised, and the inner layers cannot fully make up for it
- C. The Container layer is compromised, and only new container images can fix the problem
- D. The Code layer is compromised, because the application stores its data on the node disks

<details><summary>Answer</summary>

**Correct answer:** B

In the 4Cs model the Cloud layer also means a company data center or its own servers. It is the base for Cluster, Container, and Code. Good settings in the inner layers still help, but they cannot replace the security of the base. RBAC controls API requests; it does not protect a disk that is read from outside the cluster. See [chapter 03](../../course/03/README.md).

Documentation: [Overview of Cloud Native Security (Kubernetes v1.28 docs source)](https://github.com/kubernetes/website/blob/release-1.28/content/en/docs/concepts/security/overview.md).
</details>

### 2. **A team finds most security problems only after a release, when fixes are slow and expensive. Which change shows the "shift left" approach best?**

- A. Run more runtime detection rules in production and alert the on-call team
- B. Run a penetration test of the production cluster before each yearly audit
- C. Run code, dependency, and manifest checks on every pull request
- D. Run a nightly scan of all images that are already stored in the registry

<details><summary>Answer</summary>

**Correct answer:** C

Shift left means that security checks run early, while the code is being written, reviewed, and built. A registry scan, runtime detection, and a penetration test are also useful, but they find problems later in the lifecycle. See [chapter 06](../../course/06/README.md).

Documentation: [OWASP DevSecOps Guideline](https://owasp.org/projects/devsecops-guideline).
</details>

### 3. **A company moves from a self-managed cluster to a managed Kubernetes service. The security lead asks which of the current tasks still belongs to the company after the move. Which task is it?**

- A. Updating the hypervisor that runs the control-plane machines
- B. Replacing failed disks of the control-plane `etcd` servers
- C. Writing RBAC roles and network policies for its own workloads
- D. Patching the operating system of the control-plane machines

<details><summary>Answer</summary>

**Correct answer:** C

The provider operates the managed control plane and the hardware below it. The customer still configures access, network policies, images, and workloads. Who patches the worker nodes depends on the service and on the node type, so always check the provider's documentation. See [chapter 04](../../course/04/README.md).

Documentation: [Shared responsibility for Amazon EKS](https://docs.aws.amazon.com/eks/latest/userguide/security.html).
</details>

### 4. **An attacker exploited a web application and then used the shell, `curl`, and the package manager inside the container to download more tools. The application is one static binary. Which change limits this step best?**

- A. Build the binary in one stage and copy only the binary into a distroless image
- B. Keep the same base image, but reference it by digest and sign every release
- C. Keep the same base image, but scan it in the registry every night
- D. Keep the same base image, but upgrade all of its packages every week

<details><summary>Answer</summary>

**Correct answer:** A

A distroless image contains the application and its runtime dependencies, but no shell and no package manager, so an attacker has fewer ready tools. Signing, upgrades, and scans are good practices, but they leave these tools in the image. Distroless does not fix the flaw in the application itself. See [chapter 06](../../course/06/README.md).

Documentation: [Distroless container images](https://github.com/GoogleContainerTools/distroless).
</details>

### 5. **A payment service already runs behind a web application firewall. The architect still asks for non-root containers, a default-deny NetworkPolicy, and narrow RBAC roles for the same service. Which statement explains this request best?**

- A. Any control can fail, so independent layers limit the damage of one failure
- B. The four controls perform the same check, so fewer attacks are reported twice
- C. The firewall is no longer needed when the other three controls are in place
- D. Compliance rules count the number of controls, not how well each one works

<details><summary>Answer</summary>

**Correct answer:** A

This is defense in depth: several independent controls at different layers. If an attacker gets past the firewall, the other controls still limit what the process can do, where it can connect, and what it can change in the API. The controls check different things, so one does not replace another. See [chapter 02](../../course/02/README.md).

Documentation: [NIST Glossary: defense-in-depth](https://csrc.nist.gov/glossary/term/defense_in_depth).
</details>

### 6. **A release team signs its container images, stores them in a private registry, and limits who can pull them. The cluster does not check the signatures yet. To which lifecycle phase in the Kubernetes documentation do these measures belong?**

- A. Deploy
- B. Runtime
- C. Develop
- D. Distribute

<details><summary>Answer</summary>

**Correct answer:** D

The Kubernetes documentation uses the phases Develop, Distribute, Deploy, and Runtime. Protecting artifacts and access to the registry belongs to Distribute. The closest wrong answer is Deploy: that is the phase in which the cluster would verify the signature before it runs the image. See [chapter 17](../../course/17/README.md).

Documentation: [Cloud Native Security and Kubernetes](https://kubernetes.io/docs/concepts/security/cloud-native-security/).
</details>

### 7. **A provider wants to run containers uploaded by unknown customers on shared infrastructure. The customers must be treated as possible attackers. Which design fits this requirement best?**

- A. A separate node label and `nodeSelector` for each customer
- B. A separate cluster or a VM-based sandbox for each customer
- C. A separate namespace with its own RBAC roles for each customer
- D. A separate ResourceQuota and LimitRange for each customer

<details><summary>Answer</summary>

**Correct answer:** B

Tenants who do not trust each other need hard multi-tenancy, which means a stronger boundary than a namespace. Namespaces with RBAC are the usual choice for soft multi-tenancy, for example for teams of one company, but their containers still share the kernel of the node and one control plane. See [chapter 05](../../course/05/README.md).

Documentation: [Multi-tenancy](https://kubernetes.io/docs/concepts/security/multi-tenancy/).
</details>

### 8. **Two containers from different Pods run on the same node. Each of them sees only its own processes, network interfaces, and mount points. Which Linux kernel feature creates this separate view?**

- A. Capabilities
- B. Control groups
- C. Namespaces
- D. Seccomp filters

<details><summary>Answer</summary>

**Correct answer:** C

Linux namespaces (PID, network, mount, and others) control what a process can see. Control groups limit how much CPU, memory, and I/O it can use. Capabilities and seccomp limit which privileged operations and system calls it can use. Linux namespaces are not the same thing as Kubernetes namespaces. See [chapter 09](../../course/09/README.md).

Documentation: [namespaces(7)](https://man7.org/linux/man-pages/man7/namespaces.7.html).
</details>

## Kubernetes Cluster Component Security - questions 9-21

### 9. **A user has permission to read Secrets in one namespace. The security team wants to block some of these `kubectl get secret` requests with a validating admission webhook. Why will this plan not work?**

- A. Read requests pass authentication and authorization, but not admission control
- B. Webhooks run before authorization, so the identity of the user is still unknown
- C. `kubectl` reads Secrets directly from `etcd`, so the API server does not see them
- D. Read requests reach webhooks only when their `failurePolicy` is set to `Fail`

<details><summary>Answer</summary>

**Correct answer:** A

Admission controllers act on requests that create, modify, or delete objects, or connect to them. They do not act on requests that only read objects. To limit reading, change the RBAC rules. All of these requests go through `kube-apiserver`; `kubectl` never talks to `etcd`. See [chapter 07](../../course/07/README.md).

Documentation: [Controlling Access to the Kubernetes API](https://kubernetes.io/docs/concepts/security/controlling-access/).
</details>

### 10. **An attacker gets a valid `etcd` client certificate and can reach port 2379 on a control-plane node. The cluster has strict RBAC rules and API audit logging. What can the attacker do?**

- A. Read and change cluster data without RBAC checks or API audit events
- B. Read cluster data, while RBAC still blocks changes to protected objects
- C. Read the names of objects only, because their values are stored in `base64`
- D. Read and change cluster data, but every action appears in the API audit log

<details><summary>Answer</summary>

**Correct answer:** A

Direct access to `etcd` goes around the API server, so authentication, RBAC, admission, and API audit logging do not apply. If encryption at rest is enabled, the encrypted values stay unreadable without the key, but the attacker can still delete or replace data. `base64` is not a protection. See [chapter 07](../../course/07/README.md).

Documentation: [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#securing-etcd-clusters).
</details>

### 11. **A scan shows that the kubelet on port 10250 accepts requests without any credentials. Which kubelet setting makes it answer such requests with `401 Unauthorized`?**

- A. `--read-only-port=0`
- B. `--authorization-mode=Webhook`
- C. `--rotate-certificates=true`
- D. `--anonymous-auth=false`

<details><summary>Answer</summary>

**Correct answer:** D

With anonymous authentication disabled, the kubelet rejects a request without credentials with `401 Unauthorized`. `Webhook` authorization is also needed, but it decides what an identity may do: with anonymous access enabled, such a request gets the identity `system:anonymous` first. `--read-only-port` controls another port. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet authentication/authorization](https://kubernetes.io/docs/reference/access-authn-authz/kubelet-authn-authz/#kubelet-authentication).
</details>

### 12. **A kubelet accepts only callers with a valid client certificate. However, each of these callers can run commands in any Pod on the node. Which change lets the API server decide what each caller may do?**

- A. Enable `NodeRestriction` on the API server
- B. Set the kubelet authorization mode to `Webhook`
- C. Set the kubelet authorization mode to `Node`
- D. Set the kubelet option `anonymous-auth` to `false`

<details><summary>Answer</summary>

**Correct answer:** B

In `Webhook` mode the kubelet sends a SubjectAccessReview to the API server for each request. The other kubelet mode is `AlwaysAllow`, which accepts every authenticated caller. `Node` is an authorization mode of the API server, not of the kubelet, and `NodeRestriction` limits what kubelets can change through the API. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet authentication/authorization](https://kubernetes.io/docs/reference/access-authn-authz/kubelet-authn-authz/#kubelet-authorization).
</details>

### 13. **An attacker copies the kubelet credentials from one worker node. The API server uses the `Node` authorizer and the `NodeRestriction` admission plugin. What can the attacker still do with these credentials?**

- A. Read the Secrets that are used by Pods on that node
- B. Change the labels and taints of other worker nodes
- C. Read all Secrets in each namespace that has a Pod on that node
- D. Create Pods on other nodes by setting `nodeName`

<details><summary>Answer</summary>

**Correct answer:** A

A kubelet needs the Secrets and ConfigMaps of the Pods that run on its node, so the `Node` authorizer allows exactly these. Other objects in the same namespace stay closed. `NodeRestriction` lets a kubelet change only its own Node object and Pods bound to its node. See [chapter 10](../../course/10/README.md).

Documentation: [Using Node Authorization](https://kubernetes.io/docs/reference/access-authn-authz/node/).
</details>

### 14. **Last month several nodes went offline because their kubelet client certificates had expired. The certificates were renewed by hand once a year. What does `rotateCertificates: true` in the kubelet configuration change?**

- A. The API server limits the lifetime of all node certificates to 24 hours
- B. The kubelet requests a new client certificate before the current one expires
- C. The kubelet continues to use an expired certificate until its next restart
- D. The API server revokes the old certificate as soon as a new one is issued

<details><summary>Answer</summary>

**Correct answer:** B

With rotation enabled, the kubelet asks for a new certificate through the `certificates.k8s.io` API as the expiry date comes closer. Rotation does not make the lifetime shorter: the signer sets it, and the `kube-controller-manager` default is one year. Kubernetes also does not revoke the old certificate; it stays valid until it expires. See [chapter 18](../../course/18/README.md).

Documentation: [Configure Certificate Rotation for the Kubelet](https://kubernetes.io/docs/tasks/tls/certificate-rotation/).
</details>

### 15. **An administrator adds an `EncryptionConfiguration` for Secrets to a running cluster and restarts the API server. Later, an auditor reads `etcd` directly and still finds old Secrets in plain form. What is the most likely reason?**

- A. The API server encrypts only Secrets that are mounted into a Pod
- B. Each `etcd` member needs its own copy of the encryption configuration
- C. Old Secrets are encrypted only after they are marked as immutable
- D. Old Secrets are not encrypted until they are written again

<details><summary>Answer</summary>

**Correct answer:** D

The API server encrypts data when it writes the data to `etcd`. Existing objects keep their old form until they are updated, so all Secrets must be rewritten once after encryption is enabled. The configuration belongs to `kube-apiserver` (`--encryption-provider-config`), not to `etcd`. See [chapter 12](../../course/12/README.md).

Documentation: [Encrypting Confidential Data at Rest](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/).
</details>

### 16. **A port scan shows that ports 10257 (`kube-controller-manager`) and 10259 (`kube-scheduler`) are open on all interfaces of a control-plane node. No remote system uses them. Which setting on both components removes this exposure?**

- A. `--bind-address=127.0.0.1`
- B. `--profiling=false`
- C. `--leader-elect=false`
- D. `--tls-min-version=VersionTLS13`

<details><summary>Answer</summary>

**Correct answer:** A

The default bind address of both components is `0.0.0.0`. On `127.0.0.1` only processes on the same node can reach the ports. These ports already use HTTPS with authentication and authorization, but some paths, such as the health checks, are open by default. `--profiling=false` is useful hardening, but the ports stay reachable. See [chapter 07](../../course/07/README.md).

Documentation: [kube-scheduler reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-scheduler/).
</details>

### 17. **A monitoring vendor asks you to mount `/run/containerd/containerd.sock` into its Pods and says that this is safe, because the mount uses `readOnly: true`. Why is this claim wrong?**

- A. A client can still send commands through the socket and control the runtime
- B. The kubelet ignores the `readOnly` option for all files in the `/run` directory
- C. The runtime writes the Secret values of all Pods into the socket file
- D. The socket file contains the registry passwords of all images on the node

<details><summary>Answer</summary>

**Correct answer:** A

A read-only mount protects the socket file from being deleted or replaced, but a process can still connect to the socket and use the runtime API. It can then start a privileged container and take over the node. The file is a communication endpoint and does not store passwords or Secret values. See [chapter 08](../../course/08/README.md).

Documentation: [OWASP Docker Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html).
</details>

### 18. **In a typical cluster, which component on each node creates the rules that forward traffic from a Service IP to Pods, but does not enforce NetworkPolicy objects?**

- A. The CNI plugin
- B. The kubelet
- C. CoreDNS
- D. `kube-proxy`

<details><summary>Answer</summary>

**Correct answer:** D

`kube-proxy` implements Service virtual IP addresses on the node. NetworkPolicy is enforced by the network plugin. CoreDNS only translates the name of a Service into its IP address. Some network plugins, for example Cilium, can also replace `kube-proxy`. See [chapter 08](../../course/08/README.md).

Documentation: [kube-proxy reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-proxy/).
</details>

### 19. **An unknown person copied the file `/etc/kubernetes/pki/ca.key` from a control-plane node. Why is this worse than the theft of one developer's client certificate?**

- A. The key can change RBAC roles, because the cluster CA signs each role
- B. The key can decrypt all Secrets that are stored in `etcd` and in its backups
- C. The key can decrypt all TLS traffic that was recorded in the cluster before
- D. The key can sign new certificates for any user or group, including administrators

<details><summary>Answer</summary>

**Correct answer:** D

The API server trusts client certificates that are signed by the cluster CA. With the CA key an attacker can create an identity in a privileged group. Kubernetes cannot revoke such certificates one by one, so the CA must be replaced. The CA key is not used to encrypt Secrets or TLS sessions, and RBAC objects are not signed. See [chapter 18](../../course/18/README.md).

Documentation: [PKI certificates and requirements](https://kubernetes.io/docs/setup/best-practices/certificates/).
</details>

### 20. **On an old node the kubelet read-only port (10255) is still enabled. Which statement describes the risk most accurately?**

- A. Any authenticated user can read the Secret values of all Pods on the node
- B. Anyone who can reach the port can run commands in containers without credentials
- C. Anyone who can reach the port can read Pod specs and metrics without credentials
- D. Any authenticated user can change Pod specs and skip admission control

<details><summary>Answer</summary>

**Correct answer:** C

The read-only port has no authentication and no authorization. It shows information about the node and its Pods, which helps an attacker to plan the next step, but it does not allow changes or commands. In the kubelet configuration file `readOnlyPort` is `0` (disabled) by default. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet Configuration (v1beta1)](https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/).
</details>

### 21. **A team must run third-party code on a shared cluster. This code needs a stronger boundary than the kernel it shares with other containers. The other workloads must keep the default runtime. What should the administrator configure?**

- A. A `RuntimeClass` for a sandbox such as gVisor, used only by these Pods
- B. The `restricted` Pod Security level for the namespace of these Pods
- C. The `RuntimeDefault` seccomp profile, used only by these Pods
- D. A `PriorityClass` with a low value, used only by these Pods

<details><summary>Answer</summary>

**Correct answer:** A

A `RuntimeClass` selects another runtime handler for a Pod, for example gVisor or Kata Containers, and other Pods are not affected. The `restricted` level and seccomp are good hardening, but the container still works directly with the shared host kernel. See [chapter 05](../../course/05/README.md).

Documentation: [Runtime Class](https://kubernetes.io/docs/concepts/containers/runtime-class/).
</details>

## Kubernetes Security Fundamentals - questions 22-34

### 22. **A request to the API server returns `403 Forbidden` with the text `User "anna" cannot list resource "pods"`. What does this response show?**

- A. The action was allowed, but the namespace does not exist
- B. The caller was identified, but no rule allows this action
- C. The caller was not identified, because the token has expired
- D. The action was allowed, but an admission webhook rejected it

<details><summary>Answer</summary>

**Correct answer:** B

The API server knows the user name, so authentication was successful. The request failed at authorization. An invalid or expired token gives `401 Unauthorized`. Listing Pods is a read request, so admission control does not process it. See [chapter 10](../../course/10/README.md).

Documentation: [Controlling Access to the Kubernetes API](https://kubernetes.io/docs/concepts/security/controlling-access/).
</details>

### 23. **Ten teams need the same read-only permissions, but each team only in its own namespace. The administrator wants to keep the list of rules in one place. Which design meets both goals?**

- A. One Role in `kube-system` and one RoleBinding in each namespace
- B. One Role in each namespace and one ClusterRoleBinding for all teams
- C. One ClusterRole and one ClusterRoleBinding for each team
- D. One ClusterRole and one RoleBinding in each team's namespace

<details><summary>Answer</summary>

**Correct answer:** D

A RoleBinding can reference a ClusterRole and gives its permissions only in the namespace of the RoleBinding. A ClusterRoleBinding would give each team access to all namespaces. A RoleBinding cannot use a Role from another namespace, and a ClusterRoleBinding cannot reference a Role. See [chapter 10](../../course/10/README.md).

Documentation: [Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding).
</details>

### 24. **A static web server never calls the Kubernetes API, but a scan finds an API token inside its container. Which change removes the token and does not affect the application?**

- A. Set `serviceAccountName: default` in the Pod spec
- B. Set `readOnlyRootFilesystem: true` in the container spec
- C. Delete all RoleBindings of the ServiceAccount
- D. Set `automountServiceAccountToken: false` in the Pod spec

<details><summary>Answer</summary>

**Correct answer:** D

This setting stops the automatic mount of the token. It can be set on the Pod or on the ServiceAccount; the value in the Pod spec has priority. Without RoleBindings the token has few rights, but it is still present and identifies the workload. The `default` ServiceAccount also gets a token. See [chapter 10](../../course/10/README.md).

Documentation: [Configure Service Accounts for Pods](https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/#opt-out-of-api-credential-automounting).
</details>

### 25. **An attacker steals a ServiceAccount token from a running Pod. The token came from the default projected volume, not from a Secret of type `kubernetes.io/service-account-token`. Which property limits the use of this token?**

- A. It works only from the IP address of the Pod that received it
- B. It can be used only once, because each request needs a new token
- C. It expires, and it becomes invalid when the Pod is deleted
- D. It is encrypted with a key that only the kubelet of the node has

<details><summary>Answer</summary>

**Correct answer:** C

Projected tokens come from the TokenRequest API. They have an audience and an expiry time, they are bound to the Pod, and the kubelet renews them. Until then, an attacker who can reach the API server can use the token from another machine. Tokens in Secrets do not expire. See [chapter 10](../../course/10/README.md).

Documentation: [Service Accounts](https://kubernetes.io/docs/concepts/security/service-accounts/).
</details>

### 26. **A namespace enforces the `restricted` Pod Security Standard. All four containers below use the `RuntimeDefault` seccomp profile and `allowPrivilegeEscalation: false`. Which container is accepted?**

- A. `runAsNonRoot: true`, drops `NET_RAW`, adds nothing
- B. `runAsNonRoot: true`, drops `ALL`, adds `NET_BIND_SERVICE`
- C. `runAsUser: 0`, drops `ALL`, adds nothing
- D. `runAsNonRoot: true`, drops `ALL`, adds `NET_ADMIN`

<details><summary>Answer</summary>

**Correct answer:** B

The `restricted` standard requires a non-root user and `drop: ["ALL"]`. The only capability that a container may add back is `NET_BIND_SERVICE`. Dropping only `NET_RAW` is not enough, and UID 0 is not allowed. See [chapter 11](../../course/11/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#restricted).
</details>

### 27. **A namespace must reject Pods that break the `baseline` standard. At the same time, users should only get a warning for Pods that break `restricted`. How can this be done with built-in features?**

- A. Set the labels `enforce=restricted` and `warn=baseline` on the namespace
- B. Set the annotations `baseline` and `restricted` on each Deployment
- C. Set the labels `enforce=baseline` and `warn=restricted` on the namespace
- D. Set both levels in a ConfigMap in the `kube-system` namespace

<details><summary>Answer</summary>

**Correct answer:** C

Pod Security Admission reads namespace labels, and each mode can use its own level. The full names are `pod-security.kubernetes.io/enforce` and `pod-security.kubernetes.io/warn`. If the two values are swapped, Pods that break `restricted` are rejected. See [chapter 11](../../course/11/README.md).

Documentation: [Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/#pod-security-admission-labels-for-namespaces).
</details>

### 28. **A team applies a correct default-deny NetworkPolicy. `kubectl get networkpolicy` shows the object, but Pods still accept all connections. What is the most likely reason?**

- A. The policy becomes active only after the Pods are restarted
- B. The policy needs `kube-proxy` to run in the `ipvs` mode
- C. The network plugin of the cluster does not support NetworkPolicy
- D. The policy applies only to traffic that enters through an Ingress

<details><summary>Answer</summary>

**Correct answer:** C

The API server stores the object in any cluster, but the network plugin has to enforce it. Without a plugin that supports NetworkPolicy the object has no effect, and no error is shown. A supported policy applies to running Pods without a restart. See [chapter 13](../../course/13/README.md).

Documentation: [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/#prerequisites).
</details>

### 29. **A namespace has one NetworkPolicy with `podSelector: {}`, `policyTypes: ["Ingress"]`, and no `ingress` rules. The network plugin supports NetworkPolicy. What is the result for Pods in this namespace?**

- A. Incoming connections are blocked, and outgoing connections are not limited
- B. Outgoing connections are blocked, and incoming connections are not limited
- C. Nothing is blocked, because the policy does not contain any rules
- D. Incoming and outgoing connections are blocked, except for DNS requests

<details><summary>Answer</summary>

**Correct answer:** A

The empty `podSelector` selects all Pods in the namespace. The policy isolates them only for ingress, and no rule allows any source, so all incoming connections are denied. Egress needs its own policy with `policyTypes: ["Egress"]`. See [chapter 13](../../course/13/README.md).

Documentation: [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/#default-deny-all-ingress-traffic).
</details>

### 30. **Auditors want to know who changed Secrets and when. However, the values of Secrets must never appear in the audit log. Which audit level should the policy rule for Secrets use?**

- A. `None`
- B. `Request`
- C. `Metadata`
- D. `RequestResponse`

<details><summary>Answer</summary>

**Correct answer:** C

`Metadata` records the user, the time, the verb, and the object, but not the content. `Request` and `RequestResponse` also record the body, so Secret values could appear in the log. `None` records nothing. See [chapter 14](../../course/14/README.md).

Documentation: [Auditing](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/#audit-policy).
</details>

### 31. **After `readOnlyRootFilesystem: true` was set, an application fails because it cannot write to `/tmp`. The security team wants to keep this setting. What is the best solution?**

- A. Set `allowPrivilegeEscalation: true` for the container
- B. Run the container as root, so that it can write to `/tmp`
- C. Mount an `emptyDir` volume at `/tmp`
- D. Mount the `/tmp` directory of the node with `hostPath`

<details><summary>Answer</summary>

**Correct answer:** C

An `emptyDir` volume gives the application a place for temporary files, while the rest of the root filesystem stays read-only. `hostPath` would also make `/tmp` writable, but it opens a part of the node to the container. Root cannot write to a read-only mount either. See [chapter 09](../../course/09/README.md).

Documentation: [Configure a Security Context](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/).
</details>

### 32. **A developer pushes a Secret manifest to a public Git repository and says that the password is safe, because the file contains it only in `base64` form. What is the best answer?**

- A. Anyone can decode it, but deleting the file in a new commit is enough
- B. Anyone can decode `base64` without a key, so the password must be changed
- C. The password is safe as long as the encryption key of the cluster is safe
- D. The password is safe as long as RBAC limits who can read the Secret

<details><summary>Answer</summary>

**Correct answer:** B

`base64` is an encoding, not encryption. The password must be treated as leaked and replaced. Deleting the file in a new commit leaves it in the Git history and in copies of the repository. Encryption at rest and RBAC protect the object in the cluster, not the file in Git. See [chapter 12](../../course/12/README.md).

Documentation: [Good practices for Kubernetes Secrets](https://kubernetes.io/docs/concepts/security/secrets-good-practices/).
</details>

### 33. **Which mechanism limits the system calls that a container process may make to the kernel of the node?**

- A. RBAC
- B. AppArmor
- C. Control groups
- D. Seccomp

<details><summary>Answer</summary>

**Correct answer:** D

A seccomp profile allows or blocks system calls. AppArmor is the closest wrong answer: its profiles control access to resources such as files, capabilities, and the network. Control groups limit resource use, and RBAC controls requests to the Kubernetes API. See [chapter 09](../../course/09/README.md).

Documentation: [Restrict a Container's Syscalls with seccomp](https://kubernetes.io/docs/tutorials/security/seccomp/).
</details>

### 34. **A container runs as UID 1000. Its image contains a `setuid` root program with a known flaw. Which setting stops the process from getting root rights through this program?**

- A. `runAsNonRoot: true`
- B. `allowPrivilegeEscalation: false`
- C. `readOnlyRootFilesystem: true`
- D. `automountServiceAccountToken: false`

<details><summary>Answer</summary>

**Correct answer:** B

`allowPrivilegeEscalation: false` sets the `no_new_privs` flag, so a `setuid` program cannot give the process more rights than it has. `runAsNonRoot: true` only checks the user with which the container starts, and this container already starts as UID 1000. See [chapter 09](../../course/09/README.md).

Documentation: [Configure a Security Context](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/).
</details>

## Kubernetes Threat Model - questions 35-44

### 35. **An attacker with write access to a registry replaces the image behind the tag `shop:1.4` with a changed version. Which STRIDE category describes this action best?**

- A. Tampering
- B. Repudiation
- C. Information disclosure
- D. Spoofing

<details><summary>Answer</summary>

**Correct answer:** A

Tampering means that data or code is changed without permission. Spoofing means that someone uses a false identity; it could be how the attacker got write access, but the described action is the change of the image. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 36. **A cluster has strict NetworkPolicy rules. However, one Pod can still connect to a service that listens only on `127.0.0.1` of its node. Which Pod setting makes this possible?**

- A. `hostPID: true`
- B. `hostIPC: true`
- C. `shareProcessNamespace: true`
- D. `hostNetwork: true`

<details><summary>Answer</summary>

**Correct answer:** D

With `hostNetwork: true` the Pod uses the network namespace of the node, including its `localhost`. Network plugins usually do not apply Pod policies to such Pods in the normal way. `hostPID` and `hostIPC` share other namespaces of the node, and `shareProcessNamespace` works only between containers of one Pod. See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline).
</details>

### 37. **A team wants to run a troubleshooting Pod with `hostPID: true` on a production node. Which risk comes directly from this setting?**

- A. The container sees the processes of the node and any secrets in their command lines
- B. The container sees the traffic on all network interfaces of the node
- C. The container sees all files in the `/etc` directory of the node
- D. The container sees the shared memory segments of processes on the node

<details><summary>Answer</summary>

**Correct answer:** A

`hostPID: true` shares the process ID namespace of the node. The container can list the processes of the node and of other containers, and it may also be able to send signals to them. Network traffic, shared memory, and host files need other settings: `hostNetwork`, `hostIPC`, and `hostPath`. See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline).
</details>

### 38. **A memory leak in one Pod caused failures of other Pods on the same node. The Pod had no memory limit. Which object sets a limit for new containers in the namespace, even if developers forget to write one?**

- A. A `ResourceQuota` with a maximum number of Pods
- B. A `PodDisruptionBudget` for each Deployment
- C. A `PriorityClass` with a low value for the team
- D. A `LimitRange` with a default memory limit

<details><summary>Answer</summary>

**Correct answer:** D

A `LimitRange` can add default requests and limits to containers that do not have them. A `ResourceQuota` limits the total for a namespace: a quota for memory limits would reject a Pod without a limit, but it does not add one. A fork bomb is a different problem, which the kubelet PID limit (`podPidsLimit`) controls. See [chapter 16](../../course/16/README.md).

Documentation: [Resource Quotas](https://kubernetes.io/docs/concepts/policy/resource-quotas/).
</details>

### 39. **An attacker had write access to one namespace for a short time. Which action would most likely let the attacker return after the compromised Pod is deleted?**

- A. Creating a CronJob that starts a new Pod every few minutes
- B. Starting a cryptocurrency miner as a process in the same Pod
- C. Reading the logs of all Pods to find names of internal services
- D. Deleting the events of the namespace to hide earlier actions

<details><summary>Answer</summary>

**Correct answer:** A

A CronJob creates new Pods again and again, so it gives persistence. Deleting events is defense evasion, and reading logs is discovery. A miner that runs inside the deleted Pod stops together with the Pod. See [chapter 16](../../course/16/README.md).

Documentation: [Threat Matrix for Kubernetes](https://microsoft.github.io/Threat-Matrix-for-Kubernetes/techniques/Kubernetes%20CronJob/).
</details>

### 40. **An application on a cloud worker node has a server-side request forgery (SSRF) flaw. The node has a cloud role. An attacker makes the application request `http://169.254.169.254/` and gets an answer. What is the most likely serious result?**

- A. The attacker gets the private key of the cluster CA
- B. The attacker gets the encryption keys of all disks in the region
- C. The attacker gets the `cluster-admin` token of the control plane
- D. The attacker gets temporary cloud credentials of the node's role

<details><summary>Answer</summary>

**Correct answer:** D

This address is the instance metadata service of many cloud providers. It can return credentials of the role that is attached to the virtual machine. Useful controls are session-based metadata access with a small hop limit (IMDSv2 on AWS), workload identity with narrow roles, and an egress policy. A Pod with `hostNetwork: true` can still get around some of them. See [chapter 04](../../course/04/README.md).

Documentation: [Identity and Access Management (Amazon EKS best practices)](https://docs.aws.amazon.com/eks/latest/best-practices/identity-and-access-management.html).
</details>

### 41. **An investigation finds four events. Which one is a container escape?**

- A. A process in a container uses an open port to enter a Pod in another namespace
- B. A process in a container uses a stolen token to read Secrets through the API
- C. A process in a container uses a kernel flaw to run commands on the node
- D. A process in a container uses a `setuid` program to become root in the container

<details><summary>Answer</summary>

**Correct answer:** C

A container escape crosses the boundary between the container and its host. Typical reasons are kernel or runtime flaws, `privileged: true`, strong capabilities, and dangerous `hostPath` mounts. The other events are use of stolen credentials, privilege escalation inside a container, and lateral movement. See [chapter 16](../../course/16/README.md).

Documentation: [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/).
</details>

### 42. **A support engineer needs to read Pod logs in one namespace. The engineer received `cluster-admin`, because this was faster to configure. Which OWASP Kubernetes Top 10 risk does this describe?**

- A. Missing network segmentation controls
- B. Overly permissive authorization (RBAC) configurations
- C. Insecure workload configurations
- D. Broken authentication mechanisms

<details><summary>Answer</summary>

**Correct answer:** B

The engineer is identified correctly, so this is not an authentication problem; the permissions are too broad. The 2022 edition lists this risk as K03 "Overly Permissive RBAC Configurations", and the 2025 edition lists it as K02 "Overly Permissive Authorization Configurations". See [chapter 05](../../course/05/README.md).

Documentation: [OWASP Kubernetes Top 10](https://kubernetes-top10.owasp.org/).
</details>

### 43. **A developer replaces `privileged: true` with the added capability `CAP_SYS_ADMIN` and writes: "Now the container is safe." Which review comment is the most accurate?**

- A. The risk is now low, because the API server checks each use of a capability
- B. The risk is now low, because one capability allows only one kernel operation
- C. The risk is exactly the same, because both settings open all devices of the host
- D. The risk stays high, because this capability allows many operations that help an escape

<details><summary>Answer</summary>

**Correct answer:** D

`CAP_SYS_ADMIN` covers a very wide set of operations, for example mounting filesystems. It is not identical to `privileged: true`, which also gives all other capabilities and access to host devices, but it is still close to it. The kernel checks capabilities, not the API server. See [chapter 09](../../course/09/README.md).

Documentation: [capabilities(7)](https://man7.org/linux/man-pages/man7/capabilities.7.html).
</details>

### 44. **A team used STRIDE and found twelve threats. Now it wants to rank them by damage, reproducibility, exploitability, affected users, and discoverability. Which model was designed for this step?**

- A. DREAD
- B. OWASP Top 10
- C. CVSS
- D. MITRE ATT&CK

<details><summary>Answer</summary>

**Correct answer:** A

The five criteria form the name DREAD: Damage, Reproducibility, Exploitability, Affected users, Discoverability. STRIDE helps to find and group threats, and DREAD helps to rank them. CVSS also gives a score, but it describes the severity of a known vulnerability with other metrics. See [chapter 15](../../course/15/README.md).

Documentation: [Threat modeling for drivers: the DREAD approach](https://learn.microsoft.com/en-us/windows-hardware/drivers/driversecurity/threat-modeling-for-drivers).
</details>

## Platform Security - questions 45-54

### 45. **An image passes signature verification with the company's public key. One hour later, a scanner finds a critical CVE in the same image. How should the team understand these two results?**

- A. The image was changed after signing, because a new CVE changes the digest
- B. The scanner is wrong, because signed layers cannot contain known flaws
- C. Both can be correct: a signature shows origin and integrity, not safety
- D. The signature is wrong, because only images without CVEs can be signed

<details><summary>Answer</summary>

**Correct answer:** C

A valid signature shows that the holder of a trusted key or identity signed this exact content and that it has not changed since then. It says nothing about vulnerabilities. Scanning and signing answer different questions, so a pipeline needs both. See [chapter 17](../../course/17/README.md).

Documentation: [Sigstore: Verifying Signatures](https://docs.sigstore.dev/cosign/verifying/verify/).
</details>

### 46. **A Deployment uses the image `registry.example.com/api:2.0`. Its manifest did not change, but new replicas started today run different code than yesterday's replicas. Which practice prevents this?**

- A. Setting `imagePullPolicy: Always` for the container
- B. Referencing the image by its `sha256` digest
- C. Adding `imagePullSecrets` to the Pod spec
- D. Referencing the image by a longer tag, such as `2.0.1`

<details><summary>Answer</summary>

**Correct answer:** B

A tag can be moved to another image in the registry, and this is also true for a detailed tag. A digest identifies the exact content. `imagePullPolicy: Always` would make the new replicas check the tag again, so it does not prevent the change. See [chapter 06](../../course/06/README.md).

Documentation: [Images](https://kubernetes.io/docs/concepts/containers/images/#image-names).
</details>

### 47. **A company must reject Pods with images from unapproved registries. The rule must apply to `kubectl`, CI jobs, and all controllers in the cluster. Where should the rule be enforced?**

- A. In the CI pipeline that builds and deploys the images
- B. In a commit hook in the Git repositories of the developers
- C. In a validating admission policy or webhook in the cluster
- D. In a Falco rule that checks new containers on the nodes

<details><summary>Answer</summary>

**Correct answer:** C

All requests that create Pods go through admission control, so the rule works for every client. A CI check is useful for early feedback, but a direct `kubectl` request does not pass through CI. Falco can report a container only after it has started. See [chapter 17](../../course/17/README.md).

Documentation: [Dynamic Admission Control](https://kubernetes.io/docs/reference/access-authn-authz/extensible-admission-controllers/).
</details>

### 48. **All traffic between microservices must be encrypted, and both sides of each connection must prove their identity. The developers do not want to change the application code. Which solution fits best?**

- A. An Ingress controller that ends TLS connections for all services
- B. A service mesh that gives each workload a certificate for mTLS
- C. A NetworkPolicy that allows only known Pods to use port 443
- D. A Secret with one TLS key that all services mount and share

<details><summary>Answer</summary>

**Correct answer:** B

A service mesh such as Istio or Linkerd adds mutual TLS and workload identity outside the application code. An Ingress controller handles traffic that enters the cluster. NetworkPolicy limits connections but does not encrypt them. With one shared key the services cannot be told apart. See [chapter 18](../../course/18/README.md).

Documentation: [Istio security](https://istio.io/latest/docs/concepts/security/).
</details>

### 49. **A critical flaw in a popular logging library is published. A company runs 400 images and wants to find the affected ones quickly, without rebuilding them. What helps most?**

- A. Provenance that shows the build system of each image
- B. An SBOM that was saved for each released image
- C. A signature that was saved for each released image
- D. Audit logs that show who deployed each image

<details><summary>Answer</summary>

**Correct answer:** B

An SBOM (Software Bill of Materials) lists the packages and libraries in an artifact, so the team can search for the library in all images. Provenance is close, but it describes how and from which source the image was built. It does not have to list every library. See [chapter 17](../../course/17/README.md).

Documentation: [SPDX](https://spdx.dev/).
</details>

### 50. **Customers ask for evidence of where, how, and from which source an artifact was built, so that changes made by an attacker on the build server are harder to hide. Which framework defines levels for this?**

- A. SLSA
- B. CIS Benchmarks
- C. NIST CSF
- D. SPDX

<details><summary>Answer</summary>

**Correct answer:** A

SLSA (Supply-chain Levels for Software Artifacts) defines levels with growing requirements for builds and their provenance. SPDX is also a supply chain term, but it is a format for an SBOM. A SLSA level does not mean that the code has no vulnerabilities. See [chapter 17](../../course/17/README.md).

Documentation: [SLSA specification](https://slsa.dev/spec/v1.2/).
</details>

### 51. **At night, an attacker uses a flaw in a web application to open a shell inside its container. The attacker does not use the Kubernetes API. Which tool is designed to notice this event?**

- A. Trivy, which looks for known flaws in images
- B. Kyverno, which checks objects during admission
- C. Falco, which watches system calls on the node
- D. Audit logging, which records `pods/exec` requests

<details><summary>Answer</summary>

**Correct answer:** C

Falco watches runtime behavior and can send an alert when a shell starts in a container. Audit logging is the closest wrong answer, but it records requests to the API server, and this attack does not make one. Falco detects and alerts; it does not block the process by itself. See [chapter 18](../../course/18/README.md).

Documentation: [Falco documentation](https://falco.org/docs/).
</details>

### 52. **A CI job of a test project was compromised. The attacker used its registry credentials to overwrite images of the production project. Which registry setup would have prevented this?**

- A. One shared push account with a password that changes every month
- B. A separate account for each project that can push only to that project
- C. A vulnerability scan of each image directly after it is pushed
- D. Anonymous pull access, so that the nodes do not store any passwords

<details><summary>Answer</summary>

**Correct answer:** B

Credentials with a small scope limit the damage of a theft: the account of the test project cannot write to the production project. Changing a shared password often makes the attack window shorter, but the account still has access to all projects. A scan does not stop an attacker from replacing an image. See [chapter 17](../../course/17/README.md).

Documentation: [Harbor: Create Project Robot Accounts](https://goharbor.io/docs/main/working-with-projects/project-configuration/create-robot-accounts/).
</details>

### 53. **A team keeps passwords in HashiCorp Vault. A new rule says that the values must not be stored in `etcd`, even in encrypted form. Which way to deliver the passwords to Pods can meet this rule?**

- A. Encryption at rest, which protects Secrets with a KMS key
- B. External Secrets Operator, which syncs the values to Secrets
- C. Sealed Secrets, which decrypts the values into Secrets
- D. Secrets Store CSI Driver, which mounts the values as files

<details><summary>Answer</summary>

**Correct answer:** D

The Secrets Store CSI Driver can mount values directly into the Pod, so no Kubernetes `Secret` is needed. This is true only if its optional sync to Secrets is not used. External Secrets Operator and Sealed Secrets create normal `Secret` objects, and these are stored in `etcd`. See [chapter 12](../../course/12/README.md).

Documentation: [Secrets Store CSI Driver](https://secrets-store-csi-driver.sigs.k8s.io/).
</details>

### 54. **A team wants to replace its admission webhook with the built-in `ValidatingAdmissionPolicy`. Which of its rules cannot be written in this policy?**

- A. Reject images that are not signed with a trusted key
- B. Reject Pods that set `hostNetwork: true`
- C. Reject Deployments with more than 20 replicas
- D. Reject containers that have no memory limit

<details><summary>Answer</summary>

**Correct answer:** A

`ValidatingAdmissionPolicy` uses CEL expressions inside the API server and can check the fields of an object. To verify a signature, the policy engine must read data from a registry, and CEL cannot do this. The other three rules only compare values in the object. See [chapter 17](../../course/17/README.md).

Documentation: [Validating Admission Policy](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/).
</details>

## Compliance and Security Frameworks - questions 55-60

### 55. **An administrator needs concrete recommendations for API server flags, kubelet settings, and file permissions. A tool such as `kube-bench` should be able to check them. Which document fits best?**

- A. NIST Cybersecurity Framework
- B. Pod Security Standards
- C. OWASP Kubernetes Top 10
- D. CIS Kubernetes Benchmark

<details><summary>Answer</summary>

**Correct answer:** D

The CIS Kubernetes Benchmark contains detailed checks for control-plane components, nodes, and policies, and `kube-bench` automates many of them. Pod Security Standards describe only the settings of Pods. The OWASP list describes risks, and the NIST framework describes general security goals. See [chapter 05](../../course/05/README.md).

Documentation: [CIS Kubernetes Benchmark](https://www.cisecurity.org/benchmark/kubernetes).
</details>

### 56. **A manager asks what the NSA/CISA Kubernetes Hardening Guidance is. Which answer is correct?**

- A. A certificate that a cluster receives after a successful scan
- B. A law for all companies in the United States that run containers
- C. A list of known attacks with an ID number for each technique
- D. Advice on topics such as Pod security, network separation, and logging

<details><summary>Answer</summary>

**Correct answer:** D

The guidance was published by two U.S. government agencies. It recommends measures for Pod security, network separation, authentication, logging, and upgrades. It is not a law and not a certification. A knowledge base of attack techniques with ID numbers is MITRE ATT&CK. See [chapter 19](../../course/19/README.md).

Documentation: [Kubernetes blog: NSA/CISA Kubernetes Hardening Guidance](https://kubernetes.io/blog/2021/10/05/nsa-cisa-kubernetes-hardening-guidance/).
</details>

### 57. **An auditor asks which admission rules were active in March and who approved each change. Which practice makes it easiest to answer this question?**

- A. Allowing only one trusted administrator to change the policies
- B. Storing the policies in Git with reviews and applying them from there
- C. Storing the policies in the cluster and making daily `etcd` backups
- D. Exporting a list of all active policies on the day of the audit

<details><summary>Answer</summary>

**Correct answer:** B

This is policy as code: Git keeps the history, the author, and the approval of each change, and the same rules can be used in all clusters. Backups show the state on a given day, but not who approved it. The policies must be applied to the cluster only from Git, so that the history also shows what was active. See [chapter 19](../../course/19/README.md).

Documentation: [OPA for Kubernetes](https://www.openpolicyagent.org/docs/kubernetes).
</details>

### 58. **A U.S. hospital accepts card payments and stores electronic health records of patients. Which statement about PCI DSS and HIPAA is correct?**

- A. Both are voluntary, and a CIS scan can replace them
- B. PCI DSS is a law, and HIPAA is an industry standard
- C. PCI DSS is an industry standard, and HIPAA is a law
- D. Both are laws, and one government agency checks them

<details><summary>Answer</summary>

**Correct answer:** C

PCI DSS protects payment card data. It comes from the payment card industry, and the card brands and banks require it in their programs and contracts. HIPAA is a U.S. federal law that protects health information. A CIS scan can give technical evidence for some controls, but it does not replace either of them. See [chapter 19](../../course/19/README.md).

Documentation: [PCI Security Standards Council](https://www.pcisecuritystandards.org/standards/pci-dss/).
</details>

### 59. **A company worries that a supplier could deliver software with hidden malicious functions or weak security. It looks for NIST guidance on cybersecurity supply chain risk management. Which publication fits best?**

- A. NIST SP 800-63
- B. NIST SP 800-190
- C. NIST SP 800-161
- D. NIST SP 800-207

<details><summary>Answer</summary>

**Correct answer:** C

NIST SP 800-161 Rev. 1 explains how to identify, assess, and reduce cybersecurity risks in the supply chain. SP 800-190 is the guide for application containers, SP 800-207 describes zero trust architecture, and SP 800-63 covers digital identity. See [chapter 17](../../course/17/README.md).

Documentation: [NIST SP 800-161 Rev. 1](https://csrc.nist.gov/pubs/sp/800/161/r1/upd1/final).
</details>

### 60. **A scanner finds a CVE in a production image, but the National Vulnerability Database (NVD) shows no score for it. A manager suggests ignoring the finding. What is the best answer?**

- A. A missing score means that the CVE identifier was withdrawn by mistake
- B. A missing score does not prove low risk, so check other sources and the exposure
- C. A missing score means that nobody can use the flaw in a real attack
- D. A missing score means that the scanner reported a wrong package version

<details><summary>Answer</summary>

**Correct answer:** B

The CVE Program assigns identifiers, and the NVD, run by NIST, adds data such as CVSS scores. Since April 2026 the NVD adds this data only to CVEs that meet its priority criteria, so many CVEs have no NVD score. Use the vendor's advisory, the severity from other sources, and the real exposure of the workload. See [chapter 06](../../course/06/README.md).

Documentation: [NIST: NVD operations update](https://www.nist.gov/news-events/news/2026/04/nist-updates-nvd-operations-address-record-cve-growth).
</details>
