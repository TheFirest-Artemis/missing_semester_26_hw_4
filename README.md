# ДЗ-4

Terraform для уровней 6 и 8
## Запуск

```bash
yc init
source scripts/env.sh
bash scripts/setup-ssh.sh
terraform -chdir=infra init
terraform -chdir=infra plan
terraform -chdir=infra apply
```

## Проверка

```bash
ALB=$(terraform -chdir=infra output -raw alb_public_ip)
BASTION=$(terraform -chdir=infra output -raw bastion_public_ip)
WEB1=$(terraform -chdir=infra output -json web_private_ips | jq -r '.[0]')

curl http://$ALB/health
for i in {1..6}; do curl -s http://$ALB/; echo; done
```

Ответы чередуются: `Hello from web-1` и `web-2`.

Останавливаю одну ВМ:

```bash
yc compute instance stop hw4-web-1
for i in {1..6}; do curl -s http://$ALB/; echo; done
yc compute instance start hw4-web-1
```

Прямой доступ к приложению закрыт:

```bash
ssh -i .ssh/hw4 ubuntu@$BASTION curl -m 5 http://$WEB1:8080
```

Уровень 6:

```bash
ssh -i .ssh/hw4 ubuntu@$BASTION
hostname
ip -brief address
```

Удаление:

```bash
terraform -chdir=infra destroy
```

Скрины в папке `screenshots`.
