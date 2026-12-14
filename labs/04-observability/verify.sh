#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
echo "Lab 04 - Observability / troubleshooting"
check "metrics API available (kubectl top)" k top nodes
for d in typo-image crasher greedy missing-config; do
  check "deployment $d is fully available" bash -c "[ \"\$(kubectl --context $CTX -n lab-04 get deploy $d -o jsonpath='{.status.availableReplicas}' 2>/dev/null)\" = \"\$(kubectl --context $CTX -n lab-04 get deploy $d -o jsonpath='{.spec.replicas}' 2>/dev/null)\" ]"
done
check "no pods stuck outside Running/Succeeded" bash -c "[ -z \"\$(kubectl --context $CTX -n lab-04 get pods --field-selector=status.phase!=Running,status.phase!=Succeeded --no-headers 2>/dev/null)\" ]"
summary
