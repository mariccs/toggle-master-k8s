# Infraestrutura AWS

Terraform cria tudo que os cinco microsserviços precisam pra rodar na AWS: cluster EKS com node group, os cinco repositórios ECR, três instâncias RDS Postgres, um Redis no ElastiCache, uma tabela DynamoDB e uma fila SQS com dead-letter queue.

As roles de IAM são criadas do zero — role do cluster, role dos nós, e duas roles de IRSA (uma pro evaluation-service, que só pode mandar mensagem pro SQS, e outra pro analytics-service, que só pode ler da fila e escrever no DynamoDB).

## Uso

```
cp terraform.tfvars.example terraform.tfvars
```

Ajusta `aws_region` e o resto se quiser algo diferente do padrão.

```
terraform init
terraform plan
terraform apply
```

O `db_password` fica null por padrão — o Terraform gera uma senha aleatória sozinho (só alfanumérica, de propósito, pra não quebrar connection strings). Se quiser definir uma senha específica, é só preencher a variável.

A versão do Kubernetes também fica sem valor fixo — assim a AWS sempre usa a mais recente disponível, em vez de correr o risco de fixar uma versão que sai de suporte depois de um tempo.

## Depois do apply

```
aws eks update-kubeconfig --name togglemaster-<environment> --region <sua-região>
```

Pra publicar as imagens no ECR:

```
export AWS_REGION=us-east-1
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
../terraform/build_and_push_ecr.sh
```

E pra ver os endpoints, ARNs e outras informações geradas:

```
terraform output
```

O schema dos bancos (as tabelas) não é criado automaticamente pelo RDS — diferente do Postgres local no docker-compose, que roda os scripts de init sozinho. É preciso aplicar manualmente uma vez, usando o script em `../scripts/apply_rds_schema.sh` (ele sobe um pod temporário dentro do cluster pra isso, já que o RDS não é acessível pela internet).

Depois disso, os manifestos em `../k8s/` sobem os serviços — o passo a passo está no README daquela pasta.

## Desligando tudo

```
terraform destroy
```

O Load Balancer criado pelo Nginx Ingress Controller não é gerenciado pelo Terraform, então precisa ser removido antes (`helm uninstall ingress-nginx -n ingress-nginx`), senão fica órfão na AWS.
