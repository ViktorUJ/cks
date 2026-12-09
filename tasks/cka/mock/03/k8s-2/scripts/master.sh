#!/bin/bash
echo " *** master node cka mock-03 k8s-2"
export KUBECONFIG=/root/.kube/config
BASE_URL="https://raw.githubusercontent.com/ViktorUJ/cks/refs/heads/AG-157/tasks/cka/mock/03/k8s-2/scripts"

# This cluster has NO CNI plugin on purpose (question 4): the nodes stay NotReady
# until the candidate installs one. The workloads for question 13 can only start
# after that, so a transient systemd unit waits for the CNI and applies them later.
cat > /usr/local/bin/cka03-task13.sh <<SCRIPT
#!/bin/bash
export KUBECONFIG=/root/.kube/config
while true; do
  ready=\$(kubectl get nodes --no-headers 2>/dev/null | grep -c ' Ready')
  coredns=\$(kubectl -n kube-system get pods -l k8s-app=kube-dns --no-headers 2>/dev/null | grep -c ' Running')
  if [ "\$ready" -ge 2 ] && [ "\$coredns" -ge 1 ]; then
    break
  fi
  sleep 10
done
kubectl apply -f ${BASE_URL}/task13.yaml
SCRIPT
chmod +x /usr/local/bin/cka03-task13.sh
systemd-run --unit=cka03-task13 --description="apply question 13 workloads after CNI is ready" /usr/local/bin/cka03-task13.sh

echo "*** master node cka mock-03 k8s-2 ready" > /tmp/master_ready
