Alternatively to [[Running on Docker]], Docker images may also be deployed to a Kubernetes Cluster.

Following steps describes how to deploy to a local Kubernetes Cluster provided by [Canonical MicroK8s](https://microk8s.io/).

## Install MicroK8s

So far only [installation as Snap package](https://microk8s.io/docs) on Ubuntu 20.04 LTS was tested:

1. Install Snap package
   ```
   sudo snap install microk8s --classic --channel=1.20
   ```
2. Join the group
   ```
   sudo usermod -a -G microk8s $USER
   sudo chown -f -R $USER ~/.kube
   ```
   Re-enter the session for the group update to take place:
   ```
   su - $USER
   ```
3. Check the status
   ```
   microk8s status --wait-ready
   ```
4. Enable `dns` and `storage` add-ons
   ```
   microk8s enable dns storage
   ```
5. Change DNS servers for resolving addresses from default Google’s 8.8.8.8 and 8.8.4.4 by running the command:
   ```
   microk8s kubectl -n kube-system edit configmap/coredns
   ```
   This will invoke the `vim` editor so that you can alter the configuration.
6. Verify if the host name of the node is resolve-able by coreDNS [deploying gcr.io/kubernetes-e2e-test-images/dnsutils:1.3](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/)
   ```
   microk8s kubectl apply -f https://k8s.io/examples/admin/dns/dnsutils.yaml
   ```
   and lookup for the host name of this node:
   ```
   microk8s kubectl exec -i -t dnsutils -- nslookup test-ng
   ```
   ```
   Server:		10.152.183.10
   Address:	10.152.183.10#53
   
   Name:	test-ng
   Address: 192.168.2.145
   ```
