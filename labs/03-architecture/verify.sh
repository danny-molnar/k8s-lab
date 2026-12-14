#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
echo "Lab 03 - Architecture"
check "metrics API available" k top nodes
check "hpa busy exists (max 5)" jp_eq -n lab-03 get hpa busy -o jsonpath='{.spec.maxReplicas}' -- 5
check "hpa targets 50% cpu" jp_eq -n lab-03 get hpa busy -o jsonpath='{.spec.metrics[0].resource.target.averageUtilization}' -- 50
check "serviceaccount reader exists" k -n lab-03 get sa reader
check "reader CAN list pods" bash -c "[ \"\$(kubectl --context $CTX auth can-i list pods -n lab-03 --as=system:serviceaccount:lab-03:reader)\" = yes ]"
check "reader CANNOT delete pods" bash -c "[ \"\$(kubectl --context $CTX auth can-i delete pods -n lab-03 --as=system:serviceaccount:lab-03:reader)\" = no ]"
check "CRD widgets.lab.example.com exists" k get crd widgets.lab.example.com
check "Widget w1 exists" k -n lab-03 get widgets.lab.example.com w1
summary
