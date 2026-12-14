# Sandbox / KCNA practice targets. Included from the main Makefile.
# Everything here targets its own kind clusters and never touches lab-eks.

SB_NAME   ?= sandbox
SB_CTX    := kind-$(SB_NAME)
KUBECTL_SB = kubectl --context $(SB_CTX)

.PHONY: sb-help sb-up sb-down sb-reset sb-status sb-metrics sb-netpol-up sb-netpol-down \
        sb-multi-up sb-multi-down sb-shell-env verify quiz exam

sb-help:
	@echo "Sandbox targets:"
	@echo "  sb-up            create 1 control-plane + 3 workers (zones a/b/c)"
	@echo "  sb-reset         wipe lab-* namespaces and the default namespace, keep the cluster"
	@echo "  sb-down          delete the cluster"
	@echo "  sb-metrics       install metrics-server (needed for kubectl top / HPA)"
	@echo "  sb-netpol-up     separate cluster with Cilium so NetworkPolicy is enforced"
	@echo "  sb-multi-up      add a second cluster (sandbox-b) for context practice"
	@echo "  verify LAB=01    run the checks for a lab"
	@echo "  quiz / exam      KCNA question practice / timed 60-question mock"

sb-up:
	@kind get clusters 2>/dev/null | grep -qx $(SB_NAME) \
	  && echo ">> $(SB_NAME) already exists" \
	  || kind create cluster --config cluster/kind-sandbox.yaml
	@$(KUBECTL_SB) get nodes -L zone

sb-down:
	- kind delete cluster --name $(SB_NAME)

# Fast "factory reset" between labs (seconds, versus minutes to recreate the cluster).
sb-reset:
	@echo ">> resetting $(SB_CTX)"
	- $(KUBECTL_SB) get ns -o name | grep -E '^namespace/lab-' | xargs -r $(KUBECTL_SB) delete --wait=false
	- $(KUBECTL_SB) -n default delete deploy,sts,ds,job,cronjob,pod,svc,cm,secret --all --field-selector metadata.name!=kubernetes --wait=false
	- $(KUBECTL_SB) delete pvc --all -n default --wait=false
	@for n in $$($(KUBECTL_SB) get nodes -o name); do \
	  $(KUBECTL_SB) label $$n disk- >/dev/null 2>&1 || true; \
	  $(KUBECTL_SB) taint $$n dedicated- >/dev/null 2>&1 || true; \
	done
	@echo ">> done"

sb-status:
	@kind get clusters
	@$(KUBECTL_SB) get nodes -L zone
	@$(KUBECTL_SB) get ns

sb-metrics:
	helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/ >/dev/null
	helm upgrade --install metrics-server metrics-server/metrics-server -n kube-system \
	  --kube-context $(SB_CTX) \
	  --set args={--kubelet-insecure-tls,--kubelet-preferred-address-types=InternalIP}

# --- NetworkPolicy-capable cluster (kindnet does not enforce policies) -------------------
sb-netpol-up:
	@kind get clusters 2>/dev/null | grep -qx sandbox-netpol || kind create cluster --config cluster/kind-sandbox-netpol.yaml
	helm repo add cilium https://helm.cilium.io >/dev/null
	helm upgrade --install cilium cilium/cilium -n kube-system --kube-context kind-sandbox-netpol \
	  --set image.pullPolicy=IfNotPresent --set ipam.mode=kubernetes
	kubectl --context kind-sandbox-netpol -n kube-system rollout status ds/cilium --timeout=300s

sb-netpol-down:
	- kind delete cluster --name sandbox-netpol

# --- Second cluster ------------------------------------------------------------------------
sb-multi-up: sb-up
	@kind get clusters 2>/dev/null | grep -qx sandbox-b || kind create cluster --config cluster/kind-sandbox-b.yaml
	@kubectl config get-contexts

sb-multi-down:
	- kind delete cluster --name sandbox-b

# --- Practice ------------------------------------------------------------------------------
verify:
	@test -n "$(LAB)" || { echo "usage: make verify LAB=01"; exit 2; }
	@CTX=$(SB_CTX) bash labs/$(LAB)-*/verify.sh

quiz:
	@python3 quiz/quiz.py $(ARGS)

exam:
	@python3 quiz/quiz.py --exam
