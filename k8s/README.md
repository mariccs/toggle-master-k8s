# Deploy no Kubernetes

Pressupõe que o cluster já existe (via `../terraform`) e que o `kubectl` está apontando pra ele.

## Antes dos serviços

Metrics Server, necessário pro HPA funcionar:

```
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

Nginx Ingress Controller:

```
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --set controller.service.type=LoadBalancer
```

## Imagens

Os manifestos de Deployment referenciam `<AWS_ACCOUNT_ID>.dkr.ecr.<AWS_REGION>.amazonaws.com/<serviço>:latest`. Depois de publicar as imagens no ECR:

```
export AWS_ACCOUNT_ID=123456789012
export AWS_REGION=us-east-1
for f in auth-service flag-service targeting-service evaluation-service analytics-service; do
  sed -i.bak "s#<AWS_ACCOUNT_ID>#$AWS_ACCOUNT_ID#g; s#<AWS_REGION>#$AWS_REGION#g" $f.yaml
done
```

## Secrets

`02-secrets.template.yaml` é só referência — não editar com valores reais nem aplicar direto. Os secrets de verdade são gerados a partir dos outputs do Terraform:

```
export AUTH_DB_URL="postgres://..."
export FLAG_DB_URL="postgres://..."
export TARGETING_DB_URL="postgres://..."
export MASTER_KEY="..."
export REDIS_URL="redis://..."
export SERVICE_API_KEY="..."
export SQS_URL="..."

./generate-secrets.sh
```

A `SERVICE_API_KEY` só existe depois que o auth-service estiver rodando (é gerada chamando `/admin/keys`), então normalmente essa variável é preenchida numa segunda passada.

## ServiceAccounts

`03-serviceaccounts.yaml` tem as annotations de IRSA — os ARNs vêm de `terraform output irsa_evaluation_service_role_arn` e `terraform output irsa_analytics_service_role_arn`.

## Aplicando

```
kubectl apply -f 00-namespace.yaml
kubectl apply -f 01-configmap.yaml
kubectl apply -f 03-serviceaccounts.yaml
kubectl apply -f auth-service.yaml
kubectl apply -f flag-service.yaml
kubectl apply -f targeting-service.yaml
kubectl apply -f evaluation-service.yaml
kubectl apply -f analytics-service.yaml
kubectl apply -f ingress.yaml
kubectl apply -f hpa-evaluation-service.yaml
kubectl apply -f hpa-analytics-service.yaml
```

## Escalabilidade

`hpa-evaluation-service.yaml` escala por CPU (alvo 70%, entre 2 e 8 réplicas). `hpa-analytics-service.yaml` faz o mesmo pro analytics-service. Se preferir escalar esse pela profundidade da fila SQS em vez de CPU, tem um `keda-analytics-scaledobject.yaml` alternativo — precisa do KEDA instalado no cluster, e nesse caso o HPA por CPU deve ser removido pra não competir com ele pelo mesmo Deployment.

## Conferindo

```
kubectl get pods -n togglemaster
kubectl get ingress -n togglemaster
kubectl get hpa -n togglemaster
```

A URL do Load Balancer:

```
kubectl get svc -n ingress-nginx ingress-nginx-controller
```
