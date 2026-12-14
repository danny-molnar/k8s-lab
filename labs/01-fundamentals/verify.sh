#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
echo "Lab 01 - Fundamentals"
check "namespace lab-01 exists" k get ns lab-01
check "deployment web has 3 ready replicas" jp_eq -n lab-01 get deploy web -o jsonpath='{.status.readyReplicas}' -- 3
check "web runs nginx:1.27" jp_eq -n lab-01 get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}' -- nginx:1.27
check "web has >= 2 revisions" bash -c "[ \$(kubectl --context $CTX -n lab-01 get rs -l app=web --no-headers 2>/dev/null | wc -l) -ge 2 ] || [ \$(kubectl --context $CTX -n lab-01 get rs --no-headers | wc -l) -ge 2 ]"
check "service web exists" k -n lab-01 get svc web
check "service web has endpoints" bash -c "[ -n \"\$(kubectl --context $CTX -n lab-01 get endpoints web -o jsonpath='{.subsets[0].addresses[0].ip}' 2>/dev/null)\" ]"
check "service web is NodePort 30080" jp_eq -n lab-01 get svc web -o jsonpath='{.spec.ports[0].nodePort}' -- 30080
check "pod pinned is Running" jp_eq -n lab-01 get pod pinned -o jsonpath='{.status.phase}' -- Running
check "pod pinned runs on a node labelled disk=ssd" bash -c "n=\$(kubectl --context $CTX -n lab-01 get pod pinned -o jsonpath='{.spec.nodeName}'); [ \"\$(kubectl --context $CTX get node \$n -o jsonpath='{.metadata.labels.disk}')\" = ssd ]"
check "web pods span >= 2 zones (spread challenge)" bash -c "[ \$(for n in \$(kubectl --context $CTX -n lab-01 get pods -l app=web -o jsonpath='{.items[*].spec.nodeName}'); do kubectl --context $CTX get node \$n -o jsonpath='{.metadata.labels.zone}{\"\\n\"}'; done | sort -u | wc -l) -ge 2 ]"
summary
