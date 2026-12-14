# Lab 02 - Container Orchestration (KCNA domain, ~22%)

Namespace: `lab-02`. Check: `make verify LAB=02`.

Concepts: container runtimes and CRI, probes, resources, config and secrets, storage, jobs, networking and policy.

## Tasks
1. Create Deployment `api` (`nginx:1.27`, 2 replicas) with:
   - a readiness probe (HTTP GET `/` on 80) and a liveness probe,
   - requests `cpu: 50m, memory: 64Mi` and limits `cpu: 200m, memory: 128Mi`.
2. Create ConfigMap `api-config` (`MODE=practice`) and Secret `api-secret` (`TOKEN=abc123`). Inject the ConfigMap as env vars and mount the Secret as a file at `/etc/secret`.
3. Create PVC `data` (100Mi, default StorageClass `standard`) and mount it in a Pod `writer` at `/data`. Write a file, delete the Pod, recreate it, confirm the file is still there.
4. Create Job `hello` (busybox, prints a line, completes) and CronJob `tick` running every minute.
5. Break the readiness probe path on purpose and watch what happens to the Service endpoints and to `kubectl get pods`.
6. NetworkPolicy (needs `make sb-netpol-up`, context `kind-sandbox-netpol`; the default kindnet CNI does not enforce policies):
   deny all ingress in `lab-02`, then allow only pods labelled `role=client` to reach `api`. This step is manual: `make verify` only covers the main sandbox.

## Explore
- `docker exec -it sandbox-worker crictl ps` : the kubelet talks to containerd through CRI.
- `kubectl get storageclass`, `kubectl get pv`
- `kubectl describe pod` on a pod stuck in Pending (ask for 100 CPUs to produce one).
