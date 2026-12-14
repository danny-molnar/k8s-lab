# source scripts/lab-env.sh : shell conveniences for the sandbox
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"
alias k=kubectl
alias ksb='kubectl --context kind-sandbox'
alias kn='kubectl config set-context --current --namespace'
alias kall='kubectl get all,ing,cm,secret,pvc'
# completion (bash or zsh)
if [ -n "$ZSH_VERSION" ]; then source <(kubectl completion zsh); compdef k=kubectl
elif [ -n "$BASH_VERSION" ]; then source <(kubectl completion bash); complete -o default -F __start_kubectl k
fi
# handy
export do="--dry-run=client -o yaml"   # k create deploy x --image=nginx $do > x.yaml
