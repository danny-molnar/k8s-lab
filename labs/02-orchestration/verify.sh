#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
echo "Lab 02 - Orchestration"
D='-n lab-02 get deploy api'
check "deployment api exists with 2 ready replicas" jp_eq $D -o jsonpath='{.status.readyReplicas}' -- 2
check "readinessProbe set" bash -c "[ -n \"\$(kubectl --context $CTX -n lab-02 get deploy api -o jsonpath='{.spec.template.spec.containers[0].readinessProbe}')\" ]"
check "livenessProbe set" bash -c "[ -n \"\$(kubectl --context $CTX -n lab-02 get deploy api -o jsonpath='{.spec.template.spec.containers[0].livenessProbe}')\" ]"
check "cpu limit 200m" jp_eq $D -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}' -- 200m
check "memory request 64Mi" jp_eq $D -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}' -- 64Mi
check "configmap api-config has MODE=practice" jp_eq -n lab-02 get cm api-config -o jsonpath='{.data.MODE}' -- practice
check "secret api-secret exists" k -n lab-02 get secret api-secret
check "secret mounted at /etc/secret" bash -c "kubectl --context $CTX -n lab-02 get deploy api -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[*].mountPath}' | grep -q /etc/secret"
check "pvc data is Bound" jp_eq -n lab-02 get pvc data -o jsonpath='{.status.phase}' -- Bound
check "job hello completed" jp_eq -n lab-02 get job hello -o jsonpath='{.status.succeeded}' -- 1
check "cronjob tick exists" k -n lab-02 get cronjob tick
summary
