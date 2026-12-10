# Домашнее задание к занятию 15 «Система сбора логов Elastic Stack»

## Дополнительные ссылки

При выполнении задания используйте дополнительные ресурсы:

- [поднимаем elk в docker](https://www.elastic.co/guide/en/elastic-stack-get-started/current/get-started-docker.html);
- [поднимаем elk в docker с filebeat и docker-логами](https://www.sarulabs.com/post/5/2019-08-12/sending-docker-logs-to-elasticsearch-and-kibana-with-filebeat.html);
- [конфигурируем logstash](https://www.elastic.co/guide/en/logstash/current/configuration.html);
- [плагины filter для logstash](https://www.elastic.co/guide/en/logstash/current/filter-plugins.html);
- [конфигурируем filebeat](https://www.elastic.co/guide/en/beats/libbeat/5.3/config-file-format.html);
- [привязываем индексы из elastic в kibana](https://www.elastic.co/guide/en/kibana/current/index-patterns.html);
- [как просматривать логи в kibana](https://www.elastic.co/guide/en/kibana/current/discover.html);
- [решение ошибки increase vm.max_map_count elasticsearch](https://stackoverflow.com/questions/42889241/how-to-increase-vm.max-map-count).

В процессе выполнения в зависимости от системы могут также возникнуть не указанные здесь проблемы.

Используйте output stdout filebeat/kibana и api elasticsearch для изучения корня проблемы и её устранения.

## Задание повышенной сложности

Не используйте директорию [help](./help) при выполнении домашнего задания.

## Задание 1

Вам необходимо поднять в докере и связать между собой:

- elasticsearch (hot и warm ноды);
- logstash;
- kibana;
- filebeat.

Logstash следует сконфигурировать для приёма по tcp json-сообщений.

Filebeat следует сконфигурировать для отправки логов docker вашей системы в logstash.

В директории [help](./help) находится манифест docker-compose и конфигурации filebeat/logstash для быстрого
выполнения этого задания.

Результатом выполнения задания должны быть:

- скриншот `docker ps` через 5 минут после старта всех контейнеров (их должно быть 5);
- скриншот интерфейса kibana;
- docker-compose манифест (если вы не использовали директорию help);
- ваши yml-конфигурации для стека (если вы не использовали директорию help).

### Выполнено

Директория help не использовалась, все манифесты и конфигурации написаны самостоятельно.

Перед запуском на хосте выполнено `sudo sysctl -w vm.max_map_count=262144`.

Стек из 5 контейнеров поднят манифестом [docker-compose.yml](docker-compose.yml):

- `es-hot` — elasticsearch:8.7.0, роли `master,data_content,data_hot`, порт 9200;
- `es-warm` — elasticsearch:8.7.0, роли `master,data_warm`;
- обе ноды в кластере `netology-es` (`discovery.seed_hosts`, `cluster.initial_master_nodes`), security отключён для учебного стенда;
- `logstash` — принимает сообщения по tcp (beats, порт 5046), разбирает json фильтром и отправляет в `es-hot` в индекс `logstash-%{+YYYY.MM.dd}` ([конфиг pipeline](configs/logstash.conf), [logstash.yml](configs/logstash.yml));
- `kibana` — порт 5601, подключена к `es-hot`;
- `filebeat` — читает логи docker-контейнеров (`/var/lib/docker/containers/*/*.log`), обогащает их docker-метаданными и отправляет в logstash по tcp ([filebeat.yml](configs/filebeat.yml)).

Dummy-приложение ([pinger/run.py](pinger/run.py)) запущено отдельным контейнером вне compose-проекта, поэтому в проекте ровно 5 контейнеров, а его логи filebeat собирает наравне со всеми.

Так как у warm-ноды нет роли `data_content`, репликам logstash-индексов некуда аллоцироваться — для учебного стенда у индексов выставлено `"index.number_of_replicas": 0`, статус кластера `green`.

Скриншот `docker ps` через 5 минут после старта (в проекте ровно 5 контейнеров):

![docker ps](images/01-1.png)

Скриншот интерфейса Kibana (`http://localhost:5601`):

![kibana](images/01-2.png)

## Задание 2

Перейдите в меню [создания index-patterns  в kibana](http://localhost:5601/app/management/kibana/indexPatterns/create) и создайте несколько index-patterns из имеющихся.

Перейдите в меню просмотра логов в kibana (Discover) и самостоятельно изучите, как отображаются логи и как производить поиск по логам.

В манифесте директории help также приведенно dummy-приложение, которое генерирует рандомные события в stdout-контейнера.
Эти логи должны порождать индекс logstash-* в elasticsearch. Если этого индекса нет — воспользуйтесь советами и источниками из раздела «Дополнительные ссылки» этого задания.

### Выполнено

Логи dummy-приложения проходят цепочку filebeat → logstash → elasticsearch и порождают индекс `logstash-2026.12.10` (шаблон `logstash-%{+YYYY.MM.dd}`).

Созданы два index-pattern (data view): `logstash-*` и `logstash-2026.*`, оба с полем времени `@timestamp`:

![data views](images/02-1.png)

В разделе Discover изучено отображение логов и поиск по ним: по data view `logstash-*` выполнен KQL-запрос `container.name : "pinger"`, отобраны только события dummy-приложения (1 111 документов). В документах видны поля `@timestamp`, `message`, `container.name`, `container.image.name` и добавленные filebeat docker-метаданные:

![discover](images/02-2.png)

Раскрытый документ в Discover: `_index` = `logstash-2026.12.10`, `container.name` = `pinger`, `container.image.name` = `python:3.9-alpine`, в `event.original` — строка лога приложения:

![expanded document](images/02-3.png)

---

### Как оформить решение задания

Выполненное домашнее задание пришлите в виде ссылки на .md-файл в вашем репозитории.

---
