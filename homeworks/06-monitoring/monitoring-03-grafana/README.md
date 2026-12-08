# Домашнее задание к занятию 14 «Средство визуализации Grafana»

## Задание повышенной сложности

**При решении задания 1** не используйте директорию [help](./help) для сборки проекта. Самостоятельно разверните grafana, где в роли источника данных будет выступать prometheus, а сборщиком данных будет node-exporter:

- grafana;
- prometheus-server;
- prometheus node-exporter.

За дополнительными материалами можете обратиться в официальную документацию grafana и prometheus.

В решении к домашнему заданию также приведите все конфигурации, скрипты, манифесты, которые вы 
использовали в процессе решения задания.

**Выполнено**

Директория `help` не использовалась. Написаны собственные манифесты:

- [docker-compose.yml](docker-compose.yml) — стек из трёх сервисов в сети `monitor-net`: `prom/prometheus:v2.55.1`, `prom/node-exporter:v1.8.2`, `grafana/grafana:10.3.3` (в версии Grafana 10.3.3 корректно работают уведомления в Telegram). Наружу проброшены порты `3000` (Grafana) и `9090` (Prometheus). Дополнительно в Grafana через переменные окружения настроен SMTP (`smtp.mail.ru:465`) для канала уведомлений по email; логин и пароль приложения подставляются из файла `.env`, который исключён из git через [.gitignore](.gitignore);
- [prometheus/prometheus.yml](prometheus/prometheus.yml) — job `nodeexporter` с опросом `nodeexporter:9100` каждые 5 секунд.

Запуск и проверка:

```bash
cd homeworks/06-monitoring/monitoring-03-grafana
docker compose up -d
docker compose ps
curl -s http://localhost:9090/api/v1/targets | python3 -m json.tool | grep -E '"job"|"health"'
```

![Запуск стека и проверка targets](images/01-1.png)

Все три контейнера запущены, target `nodeexporter` в состоянии `up`.

![Prometheus targets](images/01-3.png)  

**При решении задания 3** вы должны самостоятельно завести удобный для вас канал нотификации, например, Telegram или email, и отправить туда тестовые события.

В решении приведите скриншоты тестовых событий из каналов нотификаций.  

**Выполнено**

Настроены два собственных канала уведомлений (Alerting → Contact points):

1. **Telegram** — создан бот через `@BotFather`, в contact point указаны токен бота и chat id. Для корректной работы использована Grafana 10.3.3 (в более новых версиях есть проблема с параметром `message thread id`). Для уведомлений настроен пользовательский шаблон сообщения с именем правила, временем в локальной таймзоне (UTC+5) и текстами summary/description.
2. **Email** — в `docker-compose.yml` для Grafana настроен SMTP `smtp.mail.ru:465` (переменные `GF_SMTP_*`), пароль приложения mail.ru хранится в `.env` вне git. Contact point отправляет на ящик mail.ru.

Тестовые события получены в обоих каналах, а также реальные уведомления о срабатывании правил (`firing`) и восстановлении (`resolved`) со значениями метрик из summary/description:

Уведомления о срабатывании и восстановлении правил в Telegram:

![Уведомления в Telegram](images/03-3.png)

Уведомление о срабатывании правила по email:

![Уведомление по email](images/03-2.png)

## Обязательные задания

## Задание 1

1. Используя директорию [help](./help) внутри этого домашнего задания, запустите связку prometheus-grafana.
1. Зайдите в веб-интерфейс grafana, используя авторизационные данные, указанные в манифесте docker-compose.
1. Подключите поднятый вами prometheus, как источник данных.
1. Решение домашнего задания — скриншот веб-интерфейса grafana со списком подключенных Datasource.

**Выполнено**

Стек поднят собственным манифестом (см. задание повышенной сложности выше). Вход в Grafana выполнен по адресу `http://localhost:3000` с логином и паролем `admin`/`admin` из `docker-compose.yml`.

Prometheus подключён как источник данных (Connections → Data sources → Add data source → Prometheus) с URL `http://prometheus:9090` — указывается имя контейнера, так как оба сервиса находятся в одной docker-сети `monitor-net`. Проверка `Save & test` пройдена, источник назначен default.

![Datasource](images/01-2.png)

## Задание 2

Изучите самостоятельно ресурсы:

1. [PromQL tutorial for beginners and humans](https://valyala.medium.com/promql-tutorial-for-beginners-9ab455142085).
1. [Understanding Machine CPU usage](https://www.robustperception.io/understanding-machine-cpu-usage).
1. [Introduction to PromQL, the Prometheus query language](https://grafana.com/blog/2020/02/04/introduction-to-promql-the-prometheus-query-language/).

Создайте Dashboard и в ней создайте Panels:

- утилизация CPU для nodeexporter (в процентах, 100-idle);
- CPULA 1/5/15;
- количество свободной оперативной памяти;
- количество места на файловой системе.

Для решения этого задания приведите promql-запросы для выдачи этих метрик, а также скриншот получившейся Dashboard.

**Выполнено**

Создан Dashboard `Netology monitoring` с четырьмя панелями типа Time series.

PromQL-запросы:

- Утилизация CPU, % (100 - idle), единицы Percent (0-100):

```promql
100 - (avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

- CPULA 1/5/15 — три запроса в одной панели с легендами `LA 1m`, `LA 5m`, `LA 15m`:

```promql
node_load1
node_load5
node_load15
```

- Количество свободной оперативной памяти, единицы bytes (IEC):

```promql
node_memory_MemAvailable_bytes
```

- Количество свободного места на файловой системе, единицы bytes (IEC), легенда `{{mountpoint}}`, служебные ФС исключены:

```promql
node_filesystem_avail_bytes{fstype!~"tmpfs|overlay"}
```

![Dashboard](images/02.png)

## Задание 3

1. Создайте для каждой Dashboard подходящее правило alert — можно обратиться к первой лекции в блоке «Мониторинг».
1. В качестве решения задания приведите скриншот вашей итоговой Dashboard.

**Выполнено**

Для каждой панели созданы правила алертинга (Edit панели → Alert → New alert rule), папка `netology`, группа `monitoring`, Evaluate every `1m`:

| Правило | Условие | Summary / Description |
|---|---|---|
| CPU utilization, % | выше 20% (демо-порог вместо 80%, чтобы показать срабатывание) | `Высокая утилизация CPU на {{ $labels.instance }}` / `Утилизация CPU превысила 20%. Текущее значение: <b>{{ humanize $values.B.Value }}</b>%. Проверьте процессы на узле.` |
| CPU Load Average (1m/5m/15m) | выше 2 | `Высокий Load Average на {{ $labels.instance }}` / `Load Average (1m/5m/15m) превысил 2. Текущее значение: <b>{{ humanize $values.D.Value }}</b>.` |
| Free RAM | ниже 2 GiB | `Заканчивается оперативная память на {{ $labels.instance }}` / `Свободной RAM осталось меньше 2 GiB. Текущее значение: <b>{{ humanize $values.B.Value }}</b> байт.` |
| Free disk space | ниже 1.5 GiB | `Заканчивается место на {{ $labels.mountpoint }} ({{ $labels.instance }})` / `Свободное место на файловой системе ниже порога. Текущее значение: <b>{{ humanize $values.B.Value }}</b> байт.` |

Пороги подобраны так, чтобы на скриншоте были видны разные состояния: правила CPU и Load Average переходят в `firing`, Free RAM остаётся в `inactive` (норма). В описаниях правил использованы шаблонные переменные: `$labels` — метки серии, `$values` — значение выражения-условия (refId свёртки `B` для одиночных запросов и `D` для панели с тремя запросами).

Итоговая Dashboard с индикаторами состояния алертов:

![Dashboard с алертами](images/03-1.png)

## Задание 4

1. Сохраните ваш Dashboard.Для этого перейдите в настройки Dashboard, выберите в боковом меню «JSON MODEL». Далее скопируйте отображаемое json-содержимое в отдельный файл и сохраните его.
1. В качестве решения задания приведите листинг этого файла.

**Выполнено**

Dashboard сохранён через Dashboard settings → JSON Model: [dashboard.json](dashboard.json). Файл содержит все четыре панели с их запросами, легендами и единицами измерения.

### Экспорт конфигурации Grafana

Вся настройка Grafana выгружена в файлы формата provisioning через API (`/api/v1/provisioning/.../export`) и приложена в каталоге [provisioning](provisioning):

| Файл | Содержимое |
|---|---|
| [datasources.yaml](provisioning/datasources.yaml) | Источник данных Prometheus (`http://prometheus:9090`, default) |
| [alert-rules.yaml](provisioning/alert-rules.yaml) | Все шесть правил алертинга из папки `netology` с запросами, условиями и аннотациями summary/description |
| [contact-points.yaml](provisioning/contact-points.yaml) | Каналы уведомлений Telegram и email. Токен бота выгружается API автоматически замаскированным (`[REDACTED]`), chat id и адрес почты заменены на плейсхолдеры |
| [notification-templates.yaml](provisioning/notification-templates.yaml) | Пользовательский шаблон сообщения `default.message2` (время в локальной зоне UTC+5, summary/description из аннотаций) |
| [notification-policies.yaml](provisioning/notification-policies.yaml) | Политики маршрутизации: root-маршрут в email, маршруты по метке `role` в Telegram |

Эти файлы можно положить в `/etc/grafana/provisioning/alerting/` и `/etc/grafana/provisioning/datasources/` — тогда при старте Grafana источник данных, правила, каналы, шаблон и политики создадутся автоматически без настройки через веб-интерфейс.

---

### Как оформить решение задания

Выполненное домашнее задание пришлите в виде ссылки на .md-файл в вашем репозитории.

---
