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

Mock 04 has the same style as Mock 03: short work situations and wrong answers that are close to the correct one. It is a separate set of questions, although some topics overlap with the other mocks.

## Overview of Cloud Native Security - questions 1-8

### 1. **A backup job must list the PersistentVolumeClaims of one namespace. It does not need any other access. Which permission follows the principle of least privilege?**

- A. A ClusterRole with `get` and `list` on `persistentvolumeclaims`, bound in the whole cluster
- B. A Role with `get` and `list` on all resources in this namespace
- C. The built-in `view` ClusterRole, bound only in this namespace
- D. A Role with `get` and `list` on `persistentvolumeclaims` in this namespace

<details><summary>Answer</summary>

**Correct answer:** D

Least privilege means only the needed actions, on the needed resources, in the needed scope. The `view` role is limited to the namespace, but it also allows reading many other objects. The cluster-wide binding has the right resource, but its scope is too large. See [chapter 02](../../course/02/README.md).

Documentation: [RBAC Good Practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/#least-privilege).
</details>

### 2. **An internal service accepts all requests without authentication. Its owner says: "Only Pods in our cluster can reach it." Which idea of zero trust does this design break?**

- A. Each service must run in a cluster with its own administrator
- B. Each user must log in again before every single request
- C. All internal traffic must go through one central firewall
- D. The network location of a client is not a reason to trust it

<details><summary>Answer</summary>

**Correct answer:** D

In a zero trust architecture a request from the internal network is not trusted automatically. The service must authenticate and authorize its clients, for example with mTLS or tokens. A central firewall is the older perimeter model: it does not help when an attacker already controls a Pod in the cluster. See [chapter 02](../../course/02/README.md).

Documentation: [NIST SP 800-207: Zero Trust Architecture](https://csrc.nist.gov/pubs/sp/800/207/final).
</details>

### 3. **During an incident, an engineer opens a shell in a running production container and upgrades a vulnerable library with the package manager. Why is this not a good long-term fix?**

- A. The fix is lost when the container is replaced, and the image stays vulnerable
- B. The fix changes the image digest, so the kubelet stops all other replicas
- C. The fix is copied to the registry, so it can break other applications
- D. The fix is visible only in the audit log, so scanners report a wrong result

<details><summary>Answer</summary>

**Correct answer:** A

Containers should be treated as immutable: change the source or the Dockerfile, build and scan a new image, and roll it out. A manual change exists only in the writable layer of one container. It does not change the image or its digest, and the other replicas still run the vulnerable library. See [chapter 02](../../course/02/README.md).

Documentation: [Containers](https://kubernetes.io/docs/concepts/containers/).
</details>

### 4. **A container cannot see the processes of other containers, but it used almost all the memory of the node. Which Linux kernel feature should limit its memory use?**

- A. Linux namespaces
- B. Seccomp filters
- C. Linux capabilities
- D. Control groups (cgroups)

<details><summary>Answer</summary>

**Correct answer:** D

Control groups measure and limit CPU, memory, and I/O. The container runtime sets them from the resource limits of the Pod. Namespaces already work in this example: they hide other processes, but they do not limit how much memory a process can use. See [chapter 09](../../course/09/README.md).

Documentation: [cgroups(7)](https://man7.org/linux/man-pages/man7/cgroups.7.html).
</details>

### 5. **A change in Terraform code made a storage bucket with cluster backups public. The team wants to find such mistakes before they exist in the cloud account. Which check fits best?**

- A. A scan of the Terraform code in each pull request
- B. A daily scan of the cloud account for public buckets
- C. A penetration test of the environment after each release
- D. A signature check of the Terraform program in CI

<details><summary>Answer</summary>

**Correct answer:** A

A scan of infrastructure as code (IaC) finds the wrong setting before the change is applied. A daily scan of the account is also valuable, for example for manual changes, but it finds the bucket only after it is public. See [chapter 05](../../course/05/README.md).

Documentation: [Cloud Native Security Whitepaper](https://github.com/cncf/tag-security/blob/main/community/resources/security-whitepaper/v2/cloud-native-security-whitepaper.md).
</details>

### 6. **A container process runs as root (UID 0), and the Pod does not use user namespaces. The attacker escapes from this container to the node. The container runtime runs as root. As which user does the process run on the node?**

- A. Root, because UID 0 is the same user inside and outside the container
- B. A new user without rights, because RBAC does not know this process
- C. The user of the kubelet service, because the kubelet manages the Pod
- D. The user `nobody`, because the kernel changes the UID during an escape

<details><summary>Answer</summary>

**Correct answer:** A

Without user namespaces the UID in the container is the same UID on the host. A non-root user in the container or a Pod with user namespaces (`hostUsers: false`) reduces the damage of an escape. RBAC applies to API requests and not to Linux processes. See [chapter 09](../../course/09/README.md).

Documentation: [User Namespaces](https://kubernetes.io/docs/concepts/workloads/pods/user-namespaces/).
</details>

### 7. **A team discusses four improvements for its cluster. Which one makes the attack surface smaller, instead of helping to detect an attack or to recover from it?**

- A. Sending the API audit logs to a separate storage system
- B. Removing a web UI that nobody uses, together with its public port
- C. Adding an alert for shells that start inside containers
- D. Testing the restore of an `etcd` snapshot every month

<details><summary>Answer</summary>

**Correct answer:** B

The attack surface is everything that an attacker can reach and try to use: open ports, services, packages, and permissions. Removing an unused component removes the flaws in it as well. Logs and alerts help with detection, and a tested backup helps with recovery. See [chapter 02](../../course/02/README.md).

Documentation: [Securing a Cluster](https://kubernetes.io/docs/tasks/administer-cluster/securing-a-cluster/).
</details>

### 8. **A developer wants to run an application in the `kube-system` namespace, because "it is always there". What is the most important security reason against this?**

- A. Pods in this namespace always receive a token with `cluster-admin` rights
- B. Rights in this namespace can give access to system components and their tokens
- C. Pods in this namespace always use the host network of a control-plane node
- D. NetworkPolicy and RBAC objects cannot be created in this namespace

<details><summary>Answer</summary>

**Correct answer:** B

System components and their ServiceAccounts are in `kube-system`. A team that can create Pods or read Secrets there could use these identities. The namespace has no automatic `cluster-admin` token, and NetworkPolicy and RBAC work there as in other namespaces. Applications should have their own namespaces. See [chapter 13](../../course/13/README.md).

Documentation: [Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/#initial-namespaces).
</details>

## Kubernetes Cluster Component Security - questions 9-21

### 9. **A hardening guide from 2018 recommends `--insecure-port=0` for `kube-apiserver`. What should an administrator of a current Kubernetes version know about this advice?**

- A. The flag is still required, because plain HTTP is enabled by default
- B. The flag now closes the HTTPS port, so the API server stops answering
- C. The flag works only if anonymous authentication is also disabled
- D. The flag no longer exists, because the API server serves only HTTPS

<details><summary>Answer</summary>

**Correct answer:** D

The insecure HTTP port was removed. The API server uses `--secure-port` (6443 by default), and this port cannot be switched off. An unknown flag in the manifest stops the API server from starting, so old guides must be checked against the current reference. HTTPS alone does not authenticate clients. See [chapter 07](../../course/07/README.md).

Documentation: [kube-apiserver reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-apiserver/).
</details>

### 10. **An `etcd` cluster has three members. Clients must use a valid certificate, but the members do not check client certificates on the peer port. What can a host in the same network try to do?**

- A. Connect to the API server and log in as the user `etcd`, without a password
- B. Connect to the peer port and act as a member, without a trusted certificate
- C. Connect to a kubelet and change the static Pod of `etcd`, without a token
- D. Connect to the client port and read all keys, without a trusted certificate

<details><summary>Answer</summary>

**Correct answer:** B

`etcd` has separate settings for clients (port 2379) and for peers (port 2380). With `--peer-client-cert-auth=true` and `--peer-trusted-ca-file` a member accepts peer connections only from hosts with a certificate from the trusted CA. Firewall rules should also limit both ports to the hosts that need them. See [chapter 07](../../course/07/README.md).

Documentation: [etcd transport security model](https://etcd.io/docs/v3.6/op-guide/security/).
</details>

### 11. **A nightly job saves `etcd` snapshots and copies them to a shared file server. Encryption at rest is not configured in the API server. Which measure protects the Secrets in these files best?**

- A. Encrypt the snapshot files and limit who can read them
- B. Use TLS client certificates when `etcdctl` makes the snapshot
- C. Set `immutable: true` on all Secrets before the snapshot
- D. Set the mode `700` on the `/var/lib/etcd` directory

<details><summary>Answer</summary>

**Correct answer:** A

A snapshot contains the full state of the cluster, and `etcdctl` does not encrypt the file. TLS protects the data only while it moves between `etcd` and `etcdctl`. The mode `700` on the data directory is a good setting (the CIS Benchmark recommends it), but it does not protect copies on another server. See [chapter 07](../../course/07/README.md).

Documentation: [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#backing-up-an-etcd-cluster).
</details>

### 12. **An API server runs with `--authorization-mode=Node,RBAC,AlwaysAllow`. A colleague says that this is safe, because RBAC is checked before `AlwaysAllow`. Why is the colleague wrong?**

- A. RBAC is skipped, because the `Node` mode already accepts all requests
- B. RBAC is skipped, because the API server uses only the last mode in the list
- C. RBAC works only for users, so `AlwaysAllow` accepts all ServiceAccounts
- D. RBAC cannot deny a request, so `AlwaysAllow` accepts what RBAC does not allow

<details><summary>Answer</summary>

**Correct answer:** D

The API server asks the authorizers in order until one of them allows or denies the request. RBAC has only rules that allow. If no rule matches, RBAC has no opinion, and the next authorizer decides. `AlwaysAllow` then accepts everything. The usual setting is `Node,RBAC`. See [chapter 10](../../course/10/README.md).

Documentation: [Authorization](https://kubernetes.io/docs/reference/access-authn-authz/authorization/).
</details>

### 13. **Some kernel parameters of a node are different from the values that the kubelet expects. What does the kubelet do when `protectKernelDefaults: true` is set?**

- A. It changes the parameters to the values that it expects
- B. It starts normally and adds a warning taint to the node
- C. It stops with an error and does not change the parameters
- D. It starts normally and rejects all Pods that set `sysctls`

<details><summary>Answer</summary>

**Correct answer:** C

With `false` (the default) the kubelet tries to change the parameters itself. With `true` it reports an error, so the administrator notices the difference and stays in control of the kernel settings. The option does not control the `sysctls` field of Pods. See [chapter 08](../../course/08/README.md).

Documentation: [Kubelet Configuration (v1beta1)](https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/).
</details>

### 14. **A web UI for a cluster is open to the internet and can be used without a login. Its ServiceAccount is bound to `cluster-admin`. Which change reduces the risk most?**

- A. Send the access logs of the UI to a central system and keep them for one year
- B. Move the UI to its own namespace and set a ResourceQuota for this namespace
- C. Close the public access and give the ServiceAccount only the rights it needs
- D. Add a TLS certificate from a public CA and redirect all HTTP requests to HTTPS

<details><summary>Answer</summary>

**Correct answer:** C

Two errors together make this dangerous: anyone can reach the UI, and the UI can do everything in the cluster. HTTPS protects the connection, but it does not check who the visitor is. The old Kubernetes Dashboard project is archived, and the Kubernetes documentation suggests Headlamp, but the same rule applies to any cluster UI. See [chapter 07](../../course/07/README.md).

Documentation: [Deploy and Access the Kubernetes Dashboard](https://kubernetes.io/docs/tasks/access-application-cluster/web-ui-dashboard/).
</details>

### 15. **A client certificate signed by the cluster CA contains `CN=anna` and `O=developers`. How does the API server use these two fields?**

- A. User name `anna`, namespace `developers`
- B. User name `anna`, group `developers`
- C. User name `developers`, group `anna`
- D. User name `anna`, ClusterRole `developers`

<details><summary>Answer</summary>

**Correct answer:** B

The API server checks the certificate against the CA in `--client-ca-file`. Then it uses the Common Name as the user name and each Organization as a group. The certificate does not contain permissions: RBAC bindings for this user or group are still needed. See [chapter 10](../../course/10/README.md).

Documentation: [Authenticating](https://kubernetes.io/docs/reference/access-authn-authz/authentication/#x509-client-certificates).
</details>

### 16. **A Pod manifest has no `serviceAccountName` field. After the Pod is created, its spec shows `serviceAccountName: default` and an additional token volume. Which component added them?**

- A. The ServiceAccount admission controller
- B. The scheduler that selected the node
- C. The token controller in the controller manager
- D. The kubelet on the node of the Pod

<details><summary>Answer</summary>

**Correct answer:** A

The `ServiceAccount` admission controller changes the Pod during creation: it sets the `default` ServiceAccount and adds the volume if automounting is not disabled. Later, the kubelet requests the token and renews it. The token controller manages the old type of tokens in Secrets. See [chapter 10](../../course/10/README.md).

Documentation: [Managing Service Accounts](https://kubernetes.io/docs/reference/access-authn-authz/service-accounts-admin/#serviceaccount-admission-controller).
</details>

### 17. **The support period of a cluster's Kubernetes version ended six months ago. The team does not need any new features. What is the main security reason to upgrade?**

- A. RBAC rules are no longer checked after the support period
- B. Certificates from this version are no longer accepted
- C. New vulnerabilities are no longer fixed in this version
- D. Images for this version can no longer be scanned for CVEs

<details><summary>Answer</summary>

**Correct answer:** C

A minor version gets patches for about 14 months: 12 months of standard support and 2 months of maintenance. After that, the cluster continues to work, but new flaws stay open. The operating system and the container runtime have their own support periods. See [chapter 07](../../course/07/README.md).

Documentation: [Patch Releases](https://kubernetes.io/releases/patch-releases/#support-period).
</details>

### 18. **An administrator protects some nodes with a `NoSchedule` taint. A user creates a Pod without a matching toleration, but sets `nodeName` to one of these nodes. What happens?**

- A. The Pod is moved by the kubelet to a node that does not have the taint
- B. The Pod is rejected, because only the scheduler can write `nodeName`
- C. The Pod is placed on the node, because `nodeName` bypasses the scheduler
- D. The Pod stays `Pending`, because the scheduler checks the taint first

<details><summary>Answer</summary>

**Correct answer:** C

The scheduler applies `NoSchedule` taints, and a Pod with `nodeName` does not go through the scheduler. Therefore, a taint is not a security boundary. To stop users from selecting nodes, check this field with an admission policy. A `NoExecute` taint is different: the node evicts a Pod that does not tolerate it. See [chapter 07](../../course/07/README.md).

Documentation: [Taints and Tolerations](https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/).
</details>

### 19. **A local user without root rights can write files to `/etc/kubernetes/manifests/` on a control-plane node. The cluster has strict RBAC and admission policies. What can this user do?**

- A. Nothing, because the kubelet accepts only manifests that are signed by the cluster CA
- B. Run a Pod only in `kube-system`, because the kubelet uses the RBAC rules of this namespace
- C. Run a Pod only after approval, because the API server must admit each static Pod first
- D. Run a privileged Pod on the node, because the kubelet starts it without the API server

<details><summary>Answer</summary>

**Correct answer:** D

The kubelet reads static Pods directly from this directory. If admission control rejects such a Pod, it is not shown in the API, but it still runs on the node. The directory and its files must belong to `root:root`; the CIS Benchmark recommends mode `600` or stricter for the files. See [chapter 07](../../course/07/README.md).

Documentation: [Kubernetes API Server Bypass Risks](https://kubernetes.io/docs/concepts/security/api-server-bypass-risks/#static-pods).
</details>

### 20. **An employee left the company one hour ago, and the account was disabled in the OIDC identity provider. The employee still has an ID token that has not expired. How does Kubernetes treat this token?**

- A. It rejects the token, because it asks the identity provider for each request
- B. It accepts the token without a time limit, because ID tokens do not expire
- C. It accepts the token until it expires, because ID tokens cannot be revoked
- D. It rejects the token, because the RoleBindings of the user are deleted

<details><summary>Answer</summary>

**Correct answer:** C

The API server checks the signature and the expiry time of the token by itself and does not call the provider for each request. Therefore, ID tokens must be short-lived. The provider can refuse to issue new ones. To stop access at once, an administrator can remove the RBAC bindings of the user, but this does not happen automatically. See [chapter 10](../../course/10/README.md).

Documentation: [Authenticating](https://kubernetes.io/docs/reference/access-authn-authz/authentication/#openid-connect-tokens).
</details>

### 21. **For the next few weeks, the API server of a cluster must stay reachable from the internet. Which set of measures reduces the risk most during this time?**

- A. A list of allowed IP ranges, login with MFA, and fast security updates
- B. A public TLS certificate, one shared administrator account, and daily backups
- C. A port other than 6443, a long DNS name, and a larger control plane
- D. A NetworkPolicy in `kube-system`, a ResourceQuota, and more log space

<details><summary>Answer</summary>

**Correct answer:** A

The allowlist limits who can connect, MFA (for example through an OIDC provider) makes stolen passwords less useful, and updates close known flaws. Another port or a long name only hides the server for a short time. A normal NetworkPolicy does not filter connections to the API server on the host network. A private endpoint is the better long-term solution. See [chapter 07](../../course/07/README.md).

Documentation: [Securing a Cluster](https://kubernetes.io/docs/tasks/administer-cluster/securing-a-cluster/).
</details>

## Kubernetes Security Fundamentals - questions 22-34

### 22. **A monitoring agent must list nodes. A developer created a Role with `resources: ["nodes"]` and a RoleBinding in the `monitoring` namespace, but access is still denied. Why?**

- A. Nodes are a subresource of Pods, so the rule must use `pods/nodes` instead
- B. Nodes belong to `kube-system`, so the Role and the RoleBinding must be created there
- C. Nodes can be listed only by kubelets, so an RBAC rule cannot allow this access
- D. Nodes are cluster-scoped, so a ClusterRole and a ClusterRoleBinding are needed

<details><summary>Answer</summary>

**Correct answer:** D

A Role works only for resources inside its namespace. Cluster-scoped resources, such as nodes and PersistentVolumes, need a ClusterRole that is bound with a ClusterRoleBinding. A RoleBinding to a ClusterRole would not help here, because it also limits the access to one namespace. See [chapter 10](../../course/10/README.md).

Documentation: [Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#role-and-clusterrole).
</details>

### 23. **A reviewer checks four rules in a custom ClusterRole that is bound in the whole cluster. Which rule gives its user the most direct way to become a cluster administrator?**

- A. `update` on `services` and `configmaps`
- B. `watch` on `namespaces` and `events`
- C. `impersonate` on `users` and `groups`
- D. `list` on `pods` and `nodes`

<details><summary>Answer</summary>

**Correct answer:** C

With `impersonate` a user can send requests as another user or group, for example as a member of `system:masters`. The verbs `bind` and `escalate` are also dangerous, because they bypass the protection against privilege escalation in RBAC. Changing ConfigMaps can also cause damage, but it is a less direct way. See [chapter 10](../../course/10/README.md).

Documentation: [RBAC Good Practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/#escalate-verb).
</details>

### 24. **A ClusterRole has `apiGroups: ["*"]`, `resources: ["*"]`, and `verbs: ["get", "list"]`. It is bound with a ClusterRoleBinding. The owner says that it is harmless, because it is read-only. What is the best answer?**

- A. It can read all Secrets and all resource types that are added later
- B. It can also change objects, because `*` in `resources` includes all verbs
- C. It cannot read anything, because `*` is allowed only in the `verbs` field
- D. It can read only the `default` namespace, so it does not work as planned

<details><summary>Answer</summary>

**Correct answer:** A

Reading can be dangerous: Secrets contain passwords and tokens. The wildcard also includes new custom resources that are installed in the future. List only the needed resources. The built-in `view` role, for example, does not allow reading Secrets. See [chapter 10](../../course/10/README.md).

Documentation: [RBAC Good Practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/#least-privilege).
</details>

### 25. **A namespace has only the label `pod-security.kubernetes.io/warn: restricted`, and the cluster uses the default Pod Security settings. A user creates a Pod that runs as root. What happens?**

- A. The Pod is rejected, and the user sees an error
- B. The Pod is created, and the user sees a warning
- C. The Pod is created, and only the audit log shows a warning
- D. The Pod is created, but the kubelet does not start it

<details><summary>Answer</summary>

**Correct answer:** B

The `warn` mode shows a message to the user but does not block the Pod. The `audit` mode adds an annotation to the audit event, and only the `enforce` mode rejects Pods. Teams often use `warn` and `audit` first and turn on `enforce` later. See [chapter 11](../../course/11/README.md).

Documentation: [Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/#pod-security-admission-labels-for-namespaces).
</details>

### 26. **A namespace has a default-deny egress policy and a rule that allows egress to the database Pods on port 5432. The application still cannot connect to `db.prod.svc` by its name. What is missing?**

- A. An egress rule to the cluster DNS Pods on port 53 (UDP and TCP)
- B. An egress rule to the API server on port 6443 (TCP), which finds Services
- C. An ingress rule for the DNS replies to the application on port 53 (UDP)
- D. An ingress rule for the replies of the database on port 5432 (TCP)

<details><summary>Answer</summary>

**Correct answer:** A

The application first has to translate the name into an IP address, and the default-deny policy also blocks DNS requests. Replies to allowed connections are permitted automatically, so rules for replies are not needed. Pods ask the cluster DNS service, not the API server. See [chapter 13](../../course/13/README.md).

Documentation: [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/#default-deny-all-egress-traffic).
</details>

### 27. **A container process owns a file, so the normal Linux file permissions allow it to write. The security team wants the kernel to block this write with a policy for the container. Which mechanism can do this?**

- A. AppArmor or SELinux
- B. Linux namespaces
- C. The `RuntimeDefault` seccomp profile
- D. Kubernetes RBAC

<details><summary>Answer</summary>

**Correct answer:** A

AppArmor and SELinux are mandatory access control systems: their policy also applies when the file permissions allow an action. Seccomp is the closest wrong answer: it filters system calls and cannot decide by file path. RBAC controls requests to the Kubernetes API. See [chapter 09](../../course/09/README.md).

Documentation: [Linux kernel security constraints for Pods and containers](https://kubernetes.io/docs/concepts/security/linux-kernel-security-constraints/).
</details>

### 28. **One webhook adds a sidecar container to each Pod. Another webhook must reject Pods in which any container has no memory limit. Why should the second one be a validating webhook?**

- A. It runs before all mutating webhooks, so it checks the Pod without changes
- B. It runs after all mutating webhooks, so it also checks the added sidecar
- C. It runs after the Pod is saved in `etcd`, so it does not slow down requests
- D. It can add the missing limit, so it does not have to reject any Pods

<details><summary>Answer</summary>

**Correct answer:** B

Admission control has two phases: first mutating, then validating. A validating webhook sees the final object and can accept or reject it, but it cannot change it. Both phases finish before the object is saved in `etcd`. See [chapter 17](../../course/17/README.md).

Documentation: [Admission Control](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#admission-control-phases).
</details>

### 29. **A password in a Secret was changed. Pods that mount the Secret as a volume now see the new value, but Pods that use it as an environment variable still have the old one. Why?**

- A. Environment variables are set only when the container starts
- B. Environment variables are saved in the image when it is built
- C. Environment variables are updated only after the Secret is immutable
- D. Environment variables are read from a cache in the `kube-proxy`

<details><summary>Answer</summary>

**Correct answer:** A

The kubelet updates files from a Secret volume after some time, except for `subPath` mounts. Environment variables do not change in a running process, so these Pods need a restart. Environment variables can also appear in crash reports and debug output, which is another reason to prefer files. See [chapter 12](../../course/12/README.md).

Documentation: [Secrets](https://kubernetes.io/docs/concepts/configuration/secret/).
</details>

### 30. **A team sets `immutable: true` on a Secret. It thinks that a user with full rights on Secrets in this namespace can no longer change the password that new Pods receive. Is this correct?**

- A. Yes, a Secret that is immutable cannot be deleted while a Pod uses it
- B. No, the user can delete the Secret and create a new one with the same name
- C. Yes, only a cluster administrator can replace a Secret that is immutable
- D. No, the user can set `immutable` to `false` again and then edit the value

<details><summary>Answer</summary>

**Correct answer:** B

`immutable: true` protects against changes by mistake and reduces the load on the API server. It is not access control. The field cannot be set back and the data cannot be edited, but the object can be deleted and created again. RBAC must limit who can do this. See [chapter 12](../../course/12/README.md).

Documentation: [Secrets](https://kubernetes.io/docs/concepts/configuration/secret/#secret-immutable).
</details>

### 31. **An auditor wants to know which users can open a shell in the running containers of a namespace. Which RBAC permission should the auditor search for first?**

- A. `get` on `pods/log`
- B. `create` on `pods/eviction`
- C. `create` on `pods/exec`
- D. `update` on `pods/status`

<details><summary>Answer</summary>

**Correct answer:** C

`kubectl exec` uses the subresource `pods/exec`, and the verb is `create`. Before Kubernetes 1.35, `get` on `pods/exec` could be enough for a WebSocket connection, so the auditor should also look for this rule. `get` on `pods/log` allows reading the output of a container, but not running commands. See [chapter 10](../../course/10/README.md).

Documentation: [Feature Gates](https://kubernetes.io/docs/reference/command-line-tools-reference/feature-gates/#AuthorizePodWebsocketUpgradeCreatePermission).
</details>

### 32. **A Pod has no seccomp settings, and the kubelet runs with its default configuration. Which seccomp profile do the containers of this Pod use?**

- A. `Restricted`, which comes from Pod Security Admission
- B. `Unconfined`, so no system calls are filtered
- C. `RuntimeDefault`, which comes from the container runtime
- D. `Localhost`, which is a file in a directory of the node

<details><summary>Answer</summary>

**Correct answer:** B

If nothing is set, Kubernetes runs the container without a seccomp filter. `RuntimeDefault` must be set in the `securityContext`, or the kubelet must use `seccompDefault: true`. The `restricted` Pod Security Standard requires a profile, but it is not a seccomp profile itself. See [chapter 09](../../course/09/README.md).

Documentation: [Seccomp and Kubernetes](https://kubernetes.io/docs/reference/node/seccomp/).
</details>

### 33. **An investigator wants to see the final status code of a normal, short API request in the audit log. Which audit stage contains this information?**

- A. `ResponseStarted`
- B. `Panic`
- C. `ResponseComplete`
- D. `RequestReceived`

<details><summary>Answer</summary>

**Correct answer:** C

`ResponseComplete` is recorded when the response is finished. `ResponseStarted` is created only for long-running requests, such as `watch`. `RequestReceived` is recorded before the request is processed, so there is no result yet. See [chapter 14](../../course/14/README.md).

Documentation: [Auditing](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/).
</details>

### 34. **An application needs no special kernel rights, but it runs with the default capabilities of the container runtime. What does `capabilities.drop: ["ALL"]` improve?**

- A. A compromised process has fewer special kernel rights to misuse
- B. A compromised process can read fewer files that belong to its user
- C. A compromised process can use less CPU time and memory on the node
- D. A compromised process can open fewer connections to other Pods

<details><summary>Answer</summary>

**Correct answer:** A

Container runtimes give a small set of capabilities by default, for example `CHOWN` and `NET_RAW`. Most applications do not need them. If one is needed, add only this one. Connections are limited by NetworkPolicy, files by permissions and mounts, and CPU and memory by resource limits. See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#restricted).
</details>

## Kubernetes Threat Model - questions 35-44

### 35. **An attacker copies the ServiceAccount token of a billing service and sends API requests under the identity of this service. Which STRIDE category describes the use of the token best?**

- A. Denial of service
- B. Repudiation
- C. Tampering
- D. Spoofing

<details><summary>Answer</summary>

**Correct answer:** D

Spoofing means acting under the identity of another user or service. The theft of the token is information disclosure, but the question is about its use. It would become tampering if the attacker changed data with it. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 36. **Someone deleted a production namespace. All administrators share one `kubeconfig`, audit logging is off, and every administrator denies the action. Which STRIDE category describes this missing proof?**

- A. Tampering
- B. Repudiation
- C. Spoofing
- D. Information disclosure

<details><summary>Answer</summary>

**Correct answer:** B

Repudiation means that a person can deny an action, because nobody can prove who did it. Personal accounts and audit logs that are stored outside the cluster reduce this threat. Deleting the namespace is a different problem; the question asks about the missing proof. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 37. **A log collector mounts the directory `/` of the node with `hostPath` and write access. It only needs to read the files in `/var/log`. Which change reduces the risk most?**

- A. Keep the mount, but run the collector in its own namespace
- B. Keep the mount, but pull the collector image by its digest
- C. Keep the mount, but set CPU and memory limits for the collector
- D. Mount only `/var/log` and make the mount read-only

<details><summary>Answer</summary>

**Correct answer:** D

With write access to `/`, a process can change files such as `/etc/shadow` or add static Pod manifests, and so take over the node. A small read-only mount gives the collector only what it needs. Even read access to host files can show sensitive data, so `hostPath` should be rare. See [chapter 09](../../course/09/README.md).

Documentation: [Volume types: hostPath](https://kubernetes.io/docs/reference/storage/volume-types/#hostpath).
</details>

### 38. **A data-flow diagram shows requests that go from the internet to an Ingress, then to a frontend Pod, and then to a payment service of another team. Where are trust boundaries in this diagram?**

- A. Only at the payment service, because it stores the most important data
- B. At each point where data moves between two different worker nodes
- C. At each point where data moves between zones with different trust levels
- D. Only at the Ingress, because all Pods of one cluster have equal trust

<details><summary>Answer</summary>

**Correct answer:** C

A trust boundary is a place where the level of trust or privilege changes, for example between the internet and the cluster or between two teams. At these places the design needs authentication, authorization, and input checks. The node on which a Pod runs does not decide how much it is trusted. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 39. **An attacker controls a frontend Pod and uses its network access to take over a Redis Pod in another namespace. Which MITRE ATT&CK tactic describes this step best?**

- A. Lateral Movement
- B. Persistence
- C. Exfiltration
- D. Initial Access

<details><summary>Answer</summary>

**Correct answer:** A

Lateral Movement means going from one compromised system to the next. Initial Access was the step that gave the attacker the frontend Pod. NetworkPolicy, authentication in Redis, and narrow RBAC rights make lateral movement harder. See [chapter 15](../../course/15/README.md).

Documentation: [MITRE ATT&CK: Lateral Movement](https://attack.mitre.org/tactics/TA0008/).
</details>

### 40. **Two reviewers score the same threat with DREAD. One reviewer gives 8 points out of 10, and the other gives 4 points. Which known weakness of DREAD does this example show?**

- A. The model counts only the damage, so the probability has no influence
- B. The scores depend on personal opinion, so the ranking can be subjective
- C. The model covers only network attacks, so many threats are missing
- D. The model needs a CVE identifier, so new threats cannot be scored

<details><summary>Answer</summary>

**Correct answer:** B

DREAD gives numbers for damage, reproducibility, exploitability, affected users, and discoverability. People can rate these criteria differently. Teams reduce this problem with clear descriptions for each score, or they use simple levels such as high, medium, and low for likelihood and impact. See [chapter 15](../../course/15/README.md).

Documentation: [OWASP Threat Modeling Process](https://community.owasp.org/Threat_Modeling_Process).
</details>

### 41. **An attacker steals the account of an open source maintainer and publishes a new package version with a backdoor. A company's pipeline downloads it, builds an image, signs it, and deploys it. Which type of attack is this?**

- A. A registry attack through an image tag that was replaced
- B. A container escape through a flaw in the container runtime
- C. A credential attack on the signing key of the company
- D. A software supply chain attack through a dependency

<details><summary>Answer</summary>

**Correct answer:** D

The malicious code came in through a third-party package before the image was built. The company's signature is valid, because the company really built this image, so signing alone does not stop the attack. Pinned versions, dependency checks, and a delay before using new versions reduce the risk. See [chapter 17](../../course/17/README.md).

Documentation: [SLSA: Supply chain threats](https://slsa.dev/spec/v1.2/threats-overview).
</details>

### 42. **A Pod with `hostIPC: true` runs on a node where a database process of the host uses shared memory. What is the specific risk of this Pod setting?**

- A. The Pod may write to the data files on the disks of the host
- B. The Pod may record packets on the network interfaces of the host
- C. The Pod may read or change the shared memory of the host process
- D. The Pod may see the process list of the host and stop the process

<details><summary>Answer</summary>

**Correct answer:** C

`hostIPC: true` shares the inter-process communication (IPC) namespace of the node, which includes shared memory and message queues. The process list needs `hostPID`, packets need `hostNetwork`, and files need `hostPath`. The `baseline` Pod Security Standard forbids all four. See [chapter 09](../../course/09/README.md).

Documentation: [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline).
</details>

### 43. **A cluster has no NetworkPolicy objects. A Pod in the `test` namespace can connect to the database in the `prod` namespace. Which OWASP Kubernetes Top 10 risk does this describe?**

- A. Overly permissive authorization (RBAC) configurations
- B. Broken authentication mechanisms
- C. Inadequate logging and monitoring
- D. Missing network segmentation controls

<details><summary>Answer</summary>

**Correct answer:** D

By default, all Pods can connect to each other, also between namespaces. RBAC does not change this, because it controls API requests and not network connections. The risk is K07 in the 2022 edition of the list and K05 in the 2025 edition. See [chapter 05](../../course/05/README.md).

Documentation: [OWASP Kubernetes Top 10](https://kubernetes-top10.owasp.org/).
</details>

### 44. **At night, the CPU use of all nodes goes up to 100 percent. An unknown Deployment runs a public image and keeps a connection to an unknown "pool" server. Which attack is most likely?**

- A. Denial of service with a flood of API requests
- B. Cryptojacking with stolen computing power
- C. Data theft with a leaked database password
- D. Ransomware with encrypted volumes

<details><summary>Answer</summary>

**Correct answer:** B

In a cryptojacking attack, someone uses the cluster to mine cryptocurrency. Typical entry points are an open API server or web UI, stolen credentials, and malicious images. High CPU use can also come from a denial-of-service attack, but the unknown Deployment and the pool connection point to mining. See [chapter 16](../../course/16/README.md).

Documentation: [Threat Matrix for Kubernetes](https://microsoft.github.io/Threat-Matrix-for-Kubernetes/techniques/Resource%20hijacking/).
</details>

## Platform Security - questions 45-54

### 45. **Services in two clusters and on one virtual machine must prove their identity to each other. The company does not want shared passwords and prefers an open standard. Which solution fits best?**

- A. SPIFFE identities that are issued by SPIRE
- B. ServiceAccount names that are sent in an HTTP header
- C. IP addresses that are listed in a firewall rule
- D. One TLS certificate that is copied to all services

<details><summary>Answer</summary>

**Correct answer:** A

SPIFFE is an open standard for workload identity, and SPIRE is an implementation of it. Each workload gets its own short-lived identity document (SVID). A header can be written by anyone, one shared certificate does not show which service is calling, and IP addresses change often in a cluster. See [chapter 18](../../course/18/README.md).

Documentation: [SPIFFE overview](https://spiffe.io/docs/latest/spiffe-about/overview/).
</details>

### 46. **Payment data must be encrypted on every network connection between the client and the Pod. Today TLS ends at the Ingress, and the Ingress sends HTTP to the Pod. Which change meets the requirement?**

- A. Use a NetworkPolicy that allows only the Ingress to connect
- B. Use encryption at rest for the Secret with the certificate
- C. Use a stronger key for the certificate of the Ingress
- D. Use TLS between the Ingress and the Pod as well

<details><summary>Answer</summary>

**Correct answer:** D

After TLS ends at the Ingress, the data moves through the cluster network in plain form. TLS to the backend, TLS passthrough, or mTLS from a service mesh closes this gap. A NetworkPolicy limits who can connect to the Pod, but it does not encrypt the connection. See [chapter 18](../../course/18/README.md).

Documentation: [Ingress: TLS](https://kubernetes.io/docs/concepts/services-networking/ingress/#tls).
</details>

### 47. **A pipeline fails on every scanner finding, including low-risk flaws that have no fix yet. Developers have started to skip the scan. Which change improves security most?**

- A. Keep the rule, but let an image pass after the third failed scan
- B. Keep the rule, but show the scan results only to the security team
- C. Block serious flaws that have a fix, and track the others with a deadline
- D. Remove the scan from the pipeline, and use only runtime detection instead

<details><summary>Answer</summary>

**Correct answer:** C

A control that developers avoid does not protect anything. Clear rules by severity and available fix keep the gate useful, and the other findings are still visible and have an owner. A serious flaw without a fix also needs a decision, for example another control or a limited exception. See [chapter 17](../../course/17/README.md).

Documentation: [Trivy: vulnerability scanning](https://trivy.dev/docs/latest/scanner/vulnerability/).
</details>

### 48. **An image passed the CI scan without findings. It has not changed since then. Two months later, the registry scanner reports a critical CVE in it. What is the most likely reason?**

- A. The image was changed in the registry after the push
- B. The signature of the image expired after the push
- C. The CI scan checked only the digest of the image
- D. The flaw became publicly known after the CI scan

<details><summary>Answer</summary>

**Correct answer:** D

New vulnerabilities are published every day, also for software that was released long ago. An old scan result is therefore only a snapshot. Images in the registry and in the cluster must be scanned again regularly. The image itself did not change, so its digest is still the same. See [chapter 17](../../course/17/README.md).

Documentation: [Trivy: vulnerability scanning](https://trivy.dev/docs/latest/scanner/vulnerability/).
</details>

### 49. **Twice this year, an expired TLS certificate of an Ingress stopped a web shop. The certificates are requested and copied by hand. Which tool solves the cause of this problem?**

- A. Falco, which reports unexpected access to files
- B. cert-manager, which requests and renews certificates
- C. Trivy, which scans images and configuration files
- D. Sealed Secrets, which stores encrypted Secrets in Git

<details><summary>Answer</summary>

**Correct answer:** B

`cert-manager` gets certificates from a CA, such as Let's Encrypt or a private one, saves them in Secrets, and renews them before they expire. Sealed Secrets could store the certificate safely in Git, but someone would still have to renew it. See [chapter 18](../../course/18/README.md).

Documentation: [cert-manager documentation](https://cert-manager.io/docs/).
</details>

### 50. **Why can tools based on eBPF, such as Tetragon or Falco, notice actions of a container that a registry scanner cannot see?**

- A. They watch events in the kernel of the node while the container runs
- B. They check API requests in `kube-apiserver` before objects are saved
- C. They read the source code of the application from the image labels
- D. They unpack all image layers on the node before the container starts

<details><summary>Answer</summary>

**Correct answer:** A

eBPF programs run inside the Linux kernel after a safety check, and no kernel source code has to be changed. They can see events such as started processes, opened files, and network connections. A registry scanner checks only the files in the image, so it cannot see what happens at run time. See [chapter 13](../../course/13/README.md).

Documentation: [What is eBPF?](https://ebpf.io/what-is-ebpf/).
</details>

### 51. **Argo CD manages a production Deployment, and automatic self-healing is enabled. The image version is defined in Git, but a developer changes it directly with `kubectl`. What happens next?**

- A. Argo CD deletes the Deployment, because its state is no longer trusted
- B. Argo CD rejects the `kubectl` request, so the Deployment never changes
- C. Argo CD restores the state from Git, so the direct change does not stay
- D. Argo CD writes the new state to Git, so the change is documented later

<details><summary>Answer</summary>

**Correct answer:** C

In GitOps, Git contains the desired state, and a controller compares the cluster with it. Self-healing reverts a direct change after it was made; it does not block the request. RBAC or admission control is needed for that. Write access to the Git repository must be protected, because it can change the cluster. See [chapter 02](../../course/02/README.md).

Documentation: [Argo CD: Automated Sync Policy](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/#automatic-self-healing).
</details>

### 52. **The install manifest of a third-party operator binds its ServiceAccount to `cluster-admin`. The operator manages databases in only one namespace. What is the best step before the installation?**

- A. Install it in `kube-system`, where full rights are normal for Pods
- B. Replace the binding with a Role for the resources it needs there
- C. Accept the binding, but allow the operator to use only one replica
- D. Accept the binding, because an operator cannot work with fewer rights

<details><summary>Answer</summary>

**Correct answer:** B

An operator is a controller that runs in the cluster with its own ServiceAccount. If it is compromised, the attacker gets all its rights. Most operators document the rights they need. Creating the custom resource definitions usually needs cluster rights, but an administrator can do this once during the installation. See [chapter 10](../../course/10/README.md).

Documentation: [Operator pattern](https://kubernetes.io/docs/concepts/extend-kubernetes/operator/).
</details>

### 53. **A developer pushed an API key to a public Git repository. Ten minutes later, the developer removed it with a new commit. What should the team do first?**

- A. Delete the key from the whole Git history
- B. Check the logs for any misuse of the key
- C. Make the repository private for some days
- D. Revoke the key and create a new one

<details><summary>Answer</summary>

**Correct answer:** D

The key was public and may already have been copied, so it must stop working first. Cleaning the history and checking the logs are useful next steps, but they do not make the key harmless. Secret scanning before the push helps to prevent such cases. See [chapter 06](../../course/06/README.md).

Documentation: [GitHub: Removing sensitive data from a repository](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).
</details>

### 54. **One suspicious request passes through five microservices. An engineer wants to see its whole path and the time spent in each service. Which type of telemetry data was made for this?**

- A. Logs
- B. Metrics
- C. Traces
- D. Events

<details><summary>Answer</summary>

**Correct answer:** C

A distributed trace connects the steps of one request across services. Metrics are numbers over time, for example the rate of failed logins, and are good for alerts. Logs contain details of single events, but without a shared ID it is difficult to connect them across services. See [chapter 18](../../course/18/README.md).

Documentation: [OpenTelemetry: Traces](https://opentelemetry.io/docs/concepts/signals/traces/).
</details>

## Compliance and Security Frameworks - questions 55-60

### 55. **A detection team wants to check which known attacker techniques against containers its alerts cover. Which resource is the best basis for this work?**

- A. The NVD
- B. MITRE ATT&CK
- C. STRIDE
- D. CIS Benchmarks

<details><summary>Answer</summary>

**Correct answer:** B

MITRE ATT&CK describes tactics and techniques from real attacks and has a matrix for containers. A team can compare its alerts with each technique. STRIDE has six general threat categories, CIS Benchmarks contain configuration checks, and the NVD describes single vulnerabilities. See [chapter 15](../../course/15/README.md).

Documentation: [MITRE ATT&CK Containers matrix](https://attack.mitre.org/matrices/enterprise/containers/).
</details>

### 56. **A U.S. hospital moves an application with electronic patient records to Kubernetes. Which of these is a technical safeguard in the HIPAA Security Rule?**

- A. Signed images for all containers with patient data
- B. At least three control-plane nodes for each cluster
- C. Audit controls for systems that contain patient data
- D. A CIS Benchmark score of at least 90 percent

<details><summary>Answer</summary>

**Correct answer:** C

The technical safeguards include access control, audit controls, integrity, authentication, and transmission security. The rule does not name Kubernetes settings or special products. High availability, benchmark scans, and signed images can support a security program, but the rule does not name them as technical safeguards. See [chapter 19](../../course/19/README.md).

Documentation: [45 CFR 164.312: Technical safeguards](https://www.ecfr.gov/current/title-45/subtitle-A/subchapter-C/part-164/subpart-C/section-164.312).
</details>

### 57. **A company in Canada runs its cluster in Canada and sells an online service to people who live in Germany. Does the GDPR apply to the personal data of these customers?**

- A. Yes, because it offers a service to people who are in the EU
- B. No, because only companies with an EU office must follow it
- C. No, because the company and the cluster are outside the EU
- D. Yes, but only if it copies the data to a server in the EU

<details><summary>Answer</summary>

**Correct answer:** A

The GDPR also applies to organizations outside the EU if they offer goods or services to people in the EU or monitor their behavior there. The location of the servers and the citizenship of the people do not decide this. Unlike a NIST publication, the GDPR is a binding law. See [chapter 19](../../course/19/README.md).

Documentation: [GDPR Article 3: Territorial scope](https://gdpr-info.eu/art-3-gdpr/).
</details>

### 58. **A team writes a container security policy. It looks for a NIST guide that describes risks of images, registries, orchestrators, containers, and the host operating system. Which publication fits best?**

- A. NIST SP 800-161
- B. NIST SP 800-190
- C. NIST SP 800-207
- D. NIST SP 800-53

<details><summary>Answer</summary>

**Correct answer:** B

SP 800-190 is the Application Container Security Guide and uses exactly these five groups. SP 800-161 is about supply chain risk, SP 800-53 is a large catalog of security controls for all kinds of systems, and SP 800-207 describes zero trust architecture. See [chapter 19](../../course/19/README.md).

Documentation: [NIST SP 800-190](https://csrc.nist.gov/pubs/sp/800/190/final).
</details>

### 59. **A company uses NIST SP 800-161 as its guide. Which activity is closest to the main purpose of this publication?**

- A. Planning how long the company can work without its systems
- B. Comparing control-plane file permissions with a benchmark
- C. Assessing the security risks of suppliers and their products
- D. Choosing the password length for employees and customers

<details><summary>Answer</summary>

**Correct answer:** C

SP 800-161 Rev. 1 is about cybersecurity supply chain risk management (C-SCRM). It helps organizations to manage the risks of products and services that they buy, for example malicious functions, counterfeits, or poor development practices. File permissions are a topic of the CIS Benchmark. See [chapter 17](../../course/17/README.md).

Documentation: [NIST SP 800-161 Rev. 1](https://csrc.nist.gov/pubs/sp/800/161/r1/upd1/final).
</details>

### 60. **A customer asks a service provider for a SOC 2 report. The provider answers: "All our clusters pass the CIS Benchmark scan." Why does this answer not replace the report?**

- A. SOC 2 is a law in the EU, and the CIS Benchmark is only advice
- B. SOC 2 covers only payment data, and the CIS scan covers only nodes
- C. SOC 2 needs a higher score than the CIS Benchmark scan can give
- D. SOC 2 needs an independent examination of the provider's controls

<details><summary>Answer</summary>

**Correct answer:** D

In a SOC 2 examination, an independent auditor (CPA) checks controls for Security and, if selected, Availability, Processing Integrity, Confidentiality, and Privacy. A CIS scan checks technical settings at one moment. It can be used as evidence for some controls, but it does not cover processes or people. See [chapter 19](../../course/19/README.md).

Documentation: [AICPA: SOC suite of services](https://www.aicpa-cima.com/resources/landing/system-and-organization-controls-soc-suite-of-services).
</details>
