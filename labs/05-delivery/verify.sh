#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
echo "Lab 05 - Delivery"
check "helm release demo-app is deployed" bash -c "helm --kube-context $CTX -n lab-05 status demo-app -o json | grep -q '\"status\":\"deployed\"'"
check "release has >= 5 revisions (upgrades + failed upgrade + rollback)" bash -c "[ \$(helm --kube-context $CTX -n lab-05 history demo-app -o json | grep -o '\"revision\"' | wc -l) -ge 5 ]"
check "deployment demo-app is available" bash -c "kubectl --context $CTX -n lab-05 rollout status deploy/demo-app --timeout=5s"
summary
