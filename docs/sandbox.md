# Sandbox: KCNA and general Kubernetes practice

A disposable layer on top of this repo. Docker runs the kind "nodes"; nothing else is installed on the host except the CLIs.
The existing `lab-eks` cluster (Terraform + Helm platform) stays as the "realistic" environment; the sandbox is for breaking things.

## Layout

```
cluster/kind-sandbox.yaml         1 control plane + 3 workers (zone=a/b/c), NodePorts 30080-30082 and ingress ports on 127.0.0.1
cluster/kind-sandbox-netpol.yaml  no default CNI; Cilium is installed so NetworkPolicy is enforced
cluster/kind-sandbox-b.yaml       second cluster for kubeconfig/context practice
mk/sandbox.mk                     make targets (included from the Makefile)
labs/01..05-*/                    one lab per KCNA domain: README with tasks + verify.sh
quiz/                             question bank + quiz.py (practice and timed mock exam)
scripts/lab-env.sh                aliases and completion
```

Isolation from `lab-eks`: different cluster names, kube contexts (`kind-sandbox*`), and host ports (9080/9443/30080-30082 vs 8080/8443).
Both can run at once; budget roughly 4 CPUs and 6-8 GB RAM for Docker if so.

## Daily loop

```sh
make sb-up               # ~1-2 min
make sb-metrics          # when a lab needs kubectl top / HPA
cat labs/01-fundamentals/README.md   # do the tasks by hand
make verify LAB=01       # check yourself
make sb-reset            # seconds; wipes lab-* namespaces and default, keeps the cluster
make quiz ARGS="--domain fundamentals --count 10"
make exam                # timed mock
make sb-down             # when finished
```

## KCNA map (verify weights against the current CNCF curriculum before you book)

| Domain | Weight | Lab | Also use |
|---|---|---|---|
| Kubernetes Fundamentals | ~46% | 01 | `kubectl explain`, poking at kube-system |
| Container Orchestration | ~22% | 02 | `sb-netpol-up` for NetworkPolicy |
| Cloud Native Architecture | ~16% | 03 | CNCF landscape reading |
| Cloud Native Observability | ~8% | 04 | kube-prometheus-stack on `lab-eks` |
| Cloud Native Application Delivery | ~8% | 05 | existing `helm/app` chart; optional Argo CD |

KCNA is a multiple-choice exam (60 questions, 90 minutes, 75% to pass as I know it), so labs build understanding and the quiz builds exam speed. Alternate them.

## Suggested pacing (4 weeks, ~45 min/day)

1. Week 1: lab 01 + quiz fundamentals. Re-read your Lab 0 notes.
2. Week 2: lab 02, lab 03 + quiz orchestration/architecture.
3. Week 3: lab 04, lab 05 + quiz observability/delivery; start doing a full `make exam` twice a week.
4. Week 4: only exams, drill the weak domains the score breakdown shows, then book.

## Docker / Mac notes

- Apple Silicon: kind images and everything used here are multi-arch. If Docker Desktop is short on memory, drop to 2 workers in `kind-sandbox.yaml`.
- Colima or Docker Desktop both work; `kind` just needs a working `docker` CLI.
- `docker exec -it sandbox-worker bash` gets you onto a node (crictl, journalctl, kubelet status).

## Growing it

- Add questions to `quiz/questions.json` (same shape: `id`, `domain`, `q`, `options`, `answer` index, `why`). Write them from your own mistakes and from the curriculum bullets; the seed bank is only 28 questions, too few for a full-length mock.
- Ideas: Lab 06 service mesh (Linkerd), Lab 07 Argo CD, a CKA-style `make challenge` that applies a broken cluster state.
- Not yet verified end to end against a live Docker daemon (see the note in the hand-off). Run `make sb-up && make verify LAB=01` after your first attempt at a lab and tell me what breaks.
