# Lab 03 - Cloud Native Architecture (KCNA domain, ~16%)

Namespace: `lab-03`. Needs metrics-server: `make sb-metrics`. Check: `make verify LAB=03`.

Concepts: autoscaling, RBAC and least privilege, extensibility (CRDs, operators), the CNCF landscape.

## Tasks
1. Deployment `busy` (`registry.k8s.io/hpa-example`, CPU request 100m) plus Service `busy`. Create HPA `busy` (min 1, max 5, 50% CPU). Generate load from a throwaway pod (`while true; do wget -q -O- http://busy; done`) and watch `kubectl get hpa -w`.
2. RBAC: create ServiceAccount `reader`, Role `pod-reader` (get/list/watch on pods) and RoleBinding `reader-binding`. Prove it with
   `kubectl auth can-i list pods --as=system:serviceaccount:lab-03:reader -n lab-03` (yes) and `... delete pods ...` (no).
3. CRD: apply a CRD `widgets.lab.example.com` (namespaced, kind `Widget`, a `size` integer field), then create a Widget `w1`. Notice that nothing *acts* on it. That missing piece is the operator/controller half of the operator pattern.
4. Read-only: browse the CNCF landscape. Where do Prometheus, Envoy, Helm, Argo CD, containerd, etcd, CoreDNS sit? Which are Graduated?

## Think about
Why do CRDs plus a controller give you "Kubernetes as a platform"? What problem does a service mesh solve that a Service does not?
