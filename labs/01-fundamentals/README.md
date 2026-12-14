# Lab 01 - Kubernetes Fundamentals (KCNA domain, ~46%)

Namespace: `lab-01`. Cluster: `make sb-up`. Check yourself: `make verify LAB=01`.

Concepts: Pods, ReplicaSets, Deployments, Services, labels/selectors, scheduling, namespaces, control plane components.

## Tasks
1. Create namespace `lab-01`.
2. Create a Deployment `web` (image `nginx:1.26`, 3 replicas) in `lab-01`.
3. Expose it with a ClusterIP Service `web` on port 80.
4. Roll the Deployment to `nginx:1.27`. Then look at `kubectl rollout history` and the two ReplicaSets.
5. Label one worker: `disk=ssd`. Create a bare Pod `pinned` (any image) that must land on that node using `nodeSelector`.
6. Change the Service to `NodePort` 30080 and `curl http://localhost:30080` from your Mac.
7. Spread challenge: make `web` use a `topologySpreadConstraint` over the `zone` label so replicas land in different zones.

## Explore (no check, just look)
- `kubectl -n kube-system get pods -o wide`: find etcd, apiserver, scheduler, controller-manager, kube-proxy, kubelet (a systemd service inside each kind node: `docker exec -it sandbox-worker systemctl status kubelet`).
- Delete a `web` pod. Who recreates it, and which component notices?
- `kubectl explain pod.spec.containers.livenessProbe`

## Think about
What is the difference between a Pod, a ReplicaSet and a Deployment? Why does a Service use selectors instead of pod names?
