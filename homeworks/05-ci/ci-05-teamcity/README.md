# Домашнее задание к занятию 11 «Teamcity»

## Подготовка к выполнению

1. В Yandex Cloud создайте новый инстанс (4CPU4RAM) на основе образа `jetbrains/teamcity-server`.

**Выполнено**

![alt text](images/00-1.png)

2. Дождитесь запуска teamcity, выполните первоначальную настройку.

**Выполнено**

![alt text](images/00-2.png)

3. Создайте ещё один инстанс (2CPU4RAM) на основе образа `jetbrains/teamcity-agent`. Пропишите к нему переменную окружения `SERVER_URL: "http://<teamcity_url>:8111"`.

**Выполнено**

4. Авторизуйте агент.

**Выполнено**

![alt text](images/00-4.png)

5. Сделайте fork [репозитория](https://github.com/aragastmatb/example-teamcity).

**Выполнено**

![alt text](images/00-5.png)

6. Создайте VM (2CPU4RAM) и запустите [playbook](./infrastructure).

**Выполнено**

![alt text](images/00-6-1.png)

Дополнительно в Nexus:

- сменён пароль `admin` (по умолчанию `admin123`, а Nexus доступен из интернета);
- в `maven-releases` включён **Deployment policy: Allow redeploy**. Версия в `pom.xml` не меняется (`0.0.2`), а сборка `master` с `mvn clean deploy` по заданию запускается несколько раз (шаги 7, 8, 14, 17). Без этого повторная загрузка той же версии отклоняется с ошибкой `400 Repository does not allow updating assets`.

![alt text](images/00-6-2.png)

![alt text](images/00-6-3.png)

## Основная часть

1. Создайте новый проект в teamcity на основе fork.

**Выполнено**

![alt text](images/01.png)

2. Сделайте autodetect конфигурации.

**Выполнено**

![alt text](images/02-1.png)

![alt text](images/02-2.png)

3. Сохраните необходимые шаги, запустите первую сборку master.

**Выполнено**

![alt text](images/03-1.png)

![alt text](images/03-2.png)

4. Поменяйте условия сборки: если сборка по ветке `master`, то должен происходит `mvn clean deploy`, иначе `mvn clean test`.

**Выполнено**

Два шага Maven с условиями на параметр `teamcity.build.branch`:

- `Deploy (master)`: `clean deploy`, если `teamcity.build.branch` equals `master`;
- `Test (other branches)`: `clean test`, если `teamcity.build.branch` does not equal `master`.

![alt text](images/04-1.png)

![alt text](images/04-2.png)

5. Для deploy будет необходимо загрузить [settings.xml](https://github.com/netology-code/mnt-homeworks/blob/MNT-video/09-ci-05-teamcity/teamcity/settings.xml) в набор конфигураций maven у teamcity, предварительно записав туда креды для подключения к nexus.

**Выполнено**

`settings.xml` загружен в Maven Settings проекта как `nexus-settings.xml` и выбран в шаге `Deploy (master)`. `<server><id>nexus</id>` совпадает с `<id>` репозитория в `distributionManagement` из `pom.xml`.

Пароль в файле задан ссылкой `${env.NEXUS_PASSWORD}`, а сам пароль хранится в параметре проекта `env.NEXUS_PASSWORD` типа Password. Причина: после шага 8 TeamCity хранит загруженные Maven-файлы в репозитории (`.teamcity/pluginData/_Self/mavenSettings/`), и пароль открытым текстом попал бы в публичный fork. В Kotlin DSL параметр типа Password выгружается ссылкой `credentialsJSON:…`, без значения.

![alt text](images/05-1.png)

![alt text](images/05-2.png)

6. В pom.xml необходимо поменять ссылки на репозиторий и nexus.

**Выполнено**

В `distributionManagement` указан Nexus стенда по внутреннему адресу (`http://10.0.1.8:8081/repository/maven-releases`): deploy выполняет агент, находящийся в той же сети.

![alt text](images/06.png)

7. Запустите сборку по master, убедитесь, что всё прошло успешно и артефакт появился в nexus.

**Выполнено**

![alt text](images/07-1.png)

![alt text](images/07-2.png)

![alt text](images/07-3.png)

8. Мигрируйте `build configuration` в репозиторий.

**Выполнено**

Versioned Settings: синхронизация с fork, формат Kotlin, каталог `.teamcity`.

Режим **Kotlin DSL execution: On the server**. В TeamCity 2026.2 по умолчанию DSL выполняется на агенте служебной сборкой. Она падала, поэтому выбран режим, в котором DSL выполняет сервер, как в версиях из лекции.

![alt text](images/08-1.png)

![alt text](images/08-2.png)

9. Создайте отдельную ветку `feature/add_reply` в репозитории.

**Выполнено**

![alt text](images/09.png)

10. Напишите новый метод для класса Welcomer: метод должен возвращать произвольную реплику, содержащую слово `hunter`.

**Выполнено**

![alt text](images/10.png)

11. Дополните тест для нового метода на поиск слова `hunter` в новой реплике.

**Выполнено**

![alt text](images/11.png)

12. Сделайте push всех изменений в новую ветку репозитория.

**Выполнено**

![alt text](images/12.png)

13. Убедитесь, что сборка самостоятельно запустилась, тесты прошли успешно.

**Выполнено**

![alt text](images/13-1.png)

![alt text](images/13-2.png)

14. Внесите изменения из произвольной ветки `feature/add_reply` в `master` через `Merge`.

**Выполнено**

![alt text](images/14-1.png)

![alt text](images/14-2.png)

15. Убедитесь, что нет собранного артефакта в сборке по ветке `master`.

**Выполнено**

Сборка `master` после merge успешна, но артефактов сборки нет: правила артефактов ещё не заданы. Jar при этом загружен в Nexus шагом deploy.

![alt text](images/15-1.png)

![alt text](images/15-2.png)

16. Настройте конфигурацию так, чтобы она собирала `.jar` в артефакты сборки.

**Выполнено**

Artifact paths: `target/plaindoll-*.jar`. Шаблон `target/*.jar` не подходит: maven-shade-plugin оставляет в `target/` ещё `original-plaindoll-*.jar`.

![alt text](images/16.png)

17. Проведите повторную сборку мастера, убедитесь, что сбора прошла успешно и артефакты собраны.

**Выполнено**

![alt text](images/17-1.png)

![alt text](images/17-2.png)

18. Проверьте, что конфигурация в репозитории содержит все настройки конфигурации из teamcity.

**Выполнено**

[.teamcity/settings.kts](https://github.com/deravchukma/example-teamcity/blob/master/.teamcity/settings.kts) содержит всё, что настроено в интерфейсе: VCS root, оба шага Maven с условиями, goals, выбранный `nexus-settings.xml`, VCS-триггер, `artifactRules`, параметр `env.NEXUS_PASSWORD` (ссылкой на токен). Изменение Artifact paths из шага 16 TeamCity сам закоммитил в fork.

![alt text](images/18-1.png)

![alt text](images/18-2.png)

19. В ответе пришлите ссылку на репозиторий.

**Выполнено**

https://github.com/deravchukma/example-teamcity

Стенд описан в Terraform ([terraform](./terraform)): три прерываемые ВМ в Yandex Cloud (зона `ru-central1-a`), одна сеть и группа безопасности (22, 8111, 8081 снаружи, весь трафик внутри подсети).

| ВМ | Образ | Ресурсы |
|---|---|---|
| `teamcity-server` | Container Optimized Image, контейнер `jetbrains/teamcity-server` | 4 vCPU (50%), 4 ГБ |
| `teamcity-agent` | Container Optimized Image, контейнер `jetbrains/teamcity-agent` | 2 vCPU (50%), 4 ГБ |
| `nexus-01` | CentOS 7 | 2 vCPU (20%), 4 ГБ |

Контейнеры описаны в метаданных `docker-container-declaration` ([templates](./terraform/templates)). Для Nexus Terraform генерирует inventory плейбука ([ansible.tf](./terraform/ansible.tf)). Версия TeamCity — 2026.2.2.

---

### Как оформить решение задания

Выполненное домашнее задание пришлите в виде ссылки на .md-файл в вашем репозитории.

---
