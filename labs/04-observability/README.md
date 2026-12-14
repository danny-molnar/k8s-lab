# Lab 04 - Cloud Native Observability (KCNA domain, ~8%)

Namespace: `lab-04`. Needs `make sb-metrics`. Check: `make verify LAB=04`.

Concepts: metrics, logs, traces; Prometheus pull model; OpenTelemetry; troubleshooting with kubectl.

## Tasks: fix the broken app
`broken.yaml` deploys four things that are all wrong in different ways. Apply it, then diagnose each with only
`kubectl get`, `describe`, `logs` (including `--previous`) and `events`, and fix them **without deleting the namespace**.

```sh
kubectl create ns lab-04
kubectl apply -f labs/04-observability/broken.yaml
kubectl -n lab-04 get pods
```
Done when every pod in `lab-04` is Running and Ready (the Job completes).

## Then
- `kubectl top nodes`, `kubectl top pods -A --sort-by=memory`
- `kubectl get events -A --sort-by=.lastTimestamp | tail`
- Optional: the repo's `terraform/` installs kube-prometheus-stack on `lab-eks`. Port-forward Prometheus, run `up` and `rate(container_cpu_usage_seconds_total[5m])`, and notice that Prometheus *scrapes* targets.

## Think about
Which pillar (metric, log, trace) answers "which of my 12 services made this request slow"?
