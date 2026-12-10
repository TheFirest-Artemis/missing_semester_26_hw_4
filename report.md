# ДЗ-4

ФИО: Рвачев Артём Андреевич

Делал уровни 4, 6 и 8. Ожидаю 8 баллов и ещё 2 за Terraform, всего 10.

4 балла

![](screenshots/4-level.png)

6 баллов. Сеть hw4-net, подсети 10.10.0.0/24 для web-ВМ и 10.10.1.0/24 для bastion.

![](screenshots/6-network.png)

![](screenshots/6-subnet.png)

10.10.1.34 внутри, 51.250.6.154 снаружи.

![](screenshots/6-vm.png)

![](screenshots/6-ssh.png)

8 баллов. Две ВМ, hw4-web-1 (10.10.0.8) и hw4-web-2 (10.10.0.21), без публичных адресов.

![](screenshots/8-vm-list.png)

Балансировщик hw4-alb (89.169.131.58), health check на /health каждые 2 секунды.
У web-ВМ порт 8080 открыт только из security group балансировщика, SSH только с bastion.

![](screenshots/8-alb.png)

![](screenshots/8-tg.png)

![](screenshots/8-health.png)

![](screenshots/8-sg.png)

Шесть запросов на балансировщик дают ответы и от web-1, и от web-2. После остановки
hw4-web-1 отвечает только web-2.

![](screenshots/8-roundrobin.png)

![](screenshots/8-failover.png)

![](screenshots/8-direct.png)

Terraform. Инфраструктура 6 и 8 описана в infra: сеть, подсети, ВМ, балансировщик,
правила доступа. Команды: terraform -chdir=infra init, plan, apply, destroy.
