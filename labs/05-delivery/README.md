# Lab 05 - Cloud Native Application Delivery (KCNA domain, ~8%)

Namespace: `lab-05`. Check: `make verify LAB=05`. Uses the chart already in `helm/app/`.

Concepts: Helm, release history, rollbacks, GitOps, CI vs CD.

## Tasks
1. Install the chart as release `demo-app` in `lab-05`:
   `helm upgrade --install demo-app helm/app -n lab-05 --create-namespace --set ingress.enabled=false --set hpa.enabled=false`
2. Upgrade it twice (change `replicaCount`, then `image.tag`). Run `helm history demo-app -n lab-05` (3 revisions).
3. Make a bad upgrade (`--set image.tag=does-not-exist`), watch the rollout stall, then `helm rollback demo-app 3 -n lab-05`. History should now show 5 revisions.
4. `helm template helm/app | less` and `helm get manifest demo-app -n lab-05`. What is different from `kubectl apply`?
5. Compare Helm's revision history with `kubectl rollout history deploy/demo-app -n lab-05` (same app, two histories; this was also in your Lab 0 notes).
6. Optional GitOps: install Argo CD or Flux in the sandbox and point it at a Git repo holding the chart values. Change values in Git only and watch the cluster converge. Then change something with `kubectl edit` and watch it get reverted.

## Think about
In GitOps, what is the single source of truth, and who pulls from whom? Why is "pull" often considered safer than a CI job pushing with cluster credentials?
