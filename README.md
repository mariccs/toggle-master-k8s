# ToggleMaster

Plataforma de feature flags feita de cinco microsserviços, rodando em Kubernetes na AWS. Esse repositório tem o código dos serviços, a infraestrutura como código (Terraform) e os manifestos de deploy (Kubernetes).

## Como o sistema funciona

Tem cinco peças:

- **auth-service** (Go) cuida das chaves de API — quem pode chamar o quê.
- **flag-service** (Python) guarda as definições das flags: nome, se está ligada ou desligada.
- **targeting-service** (Python) guarda as regras de segmentação, tipo "50% dos usuários".
- **evaluation-service** (Go) é o serviço que o cliente final chama de verdade: recebe um usuário e uma flag, e devolve true ou false. Usa Redis como cache pra não bater toda hora no flag-service/targeting-service.
- **analytics-service** (Python) fica ouvindo uma fila SQS e grava cada avaliação feita no DynamoDB, sem atrapalhar a resposta do evaluation-service.

RDS guarda os dados relacionais (flags e regras), ElastiCache é o cache do evaluation-service, e DynamoDB guarda o histórico de avaliações.

## Rodando localmente

```
docker compose up --build
```

Sobe os cinco serviços mais os bancos que eles precisam: dois Postgres (um pro auth-service, outro compartilhado entre flag-service e targeting-service), Redis, e um DynamoDB Local pra não precisar de conta AWS só pra testar.

Fluxo básico pra testar:

```
curl -X POST http://localhost:8001/admin/keys \
  -H "Authorization: Bearer admin-secreto-123" \
  -H "Content-Type: application/json" \
  -d '{"name": "teste"}'
```

Isso cria uma API key. Com ela dá pra criar flags no flag-service, regras no targeting-service, e chamar o /evaluate do evaluation-service.

## Subindo a infraestrutura na AWS

A infra inteira é criada via Terraform — cluster EKS, os cinco repositórios ECR, três instâncias RDS, o Redis, a tabela DynamoDB e a fila SQS. Os detalhes estão em `terraform/README.md`.

Depois de aplicar o Terraform e publicar as imagens no ECR, os manifestos em `k8s/` sobem os cinco serviços no cluster. O passo a passo está em `k8s/README.md`.

## Estrutura do repositório

```
auth-service/            código do serviço + Dockerfile
flag-service/
targeting-service/
evaluation-service/
analytics-service/
compose/init/             scripts de inicialização dos bancos locais
docker-compose.yml
k8s/                       manifestos do cluster
terraform/                 infraestrutura AWS
scripts/                   utilitários (aplicar schema no RDS, seed de dados, etc)
docs/                       anotações sobre o que foi ajustado no código original
```
