# Jenkins (завдання 3)

Jenkins стоїть на VM як системний сервіс (`vm/setup.sh`), порт 8081.

## Автоматичне налаштування (без майстра)

Так налаштовано Jenkins у нашій VM:

```bash
sudo install -o jenkins -g jenkins -d /var/lib/jenkins/init.groovy.d
sudo install -o jenkins -g jenkins -m 600 ~/teachua-devops/.env /var/lib/jenkins/teachua.env
sudo cp jenkins/init-plugins.groovy /var/lib/jenkins/init.groovy.d/01-plugins.groovy
sudo cp jenkins/init-job.groovy     /var/lib/jenkins/init.groovy.d/02-job.groovy
sudo systemctl restart jenkins
# після старту: прибрати копію .env і вимкнути скрипти
sudo shred -u /var/lib/jenkins/teachua.env
sudo mv /var/lib/jenkins/init.groovy.d /var/lib/jenkins/init.groovy.d.done
```

Вхід: користувач `admin`, пароль з `/var/lib/jenkins/secrets/initialAdminPassword`; потім змінити його в профілі.

## Перший запуск вручну (альтернатива)

1. Відкрити http://localhost:8081/ на Windows.
2. Пароль розблокування: `sudo cat /var/lib/jenkins/secrets/initialAdminPassword` на VM.
3. "Install suggested plugins", створити свого адміністратора.
4. Додатково встановити плагіни: **GitHub**, **Pipeline: Stage View**, **Timestamper**.

## Job

1. New Item -> **Pipeline**, назва `teachua`.
2. Build Triggers: **GitHub hook trigger for GITScm polling** (і Poll SCM `H/5 * * * *` як запасний).
3. Pipeline -> **Pipeline script from SCM** -> Git -> URL репозиторію, гілка `*/main`, Script Path `Jenkinsfile`.
4. Manage Jenkins -> Credentials -> Global -> Add -> **Secret file**, id `teachua-env`, файл `.env`.

## Автозапуск при новому коді на GitHub

GitHub -> репозиторій -> Settings -> Webhooks -> Add webhook:

- Payload URL: `http://<публічна-адреса-jenkins>/github-webhook/`
- Content type: `application/json`, подія: **Just the push event**.

VM стоїть за NAT, тому GitHub напряму до неї не достукається. Варіанти:

- тунель (наприклад `ngrok http 8081` або `cloudflared tunnel --url http://localhost:8081`) і його адреса як Payload URL;
- або Poll SCM з `Jenkinsfile` (`H/5 * * * *`): Jenkins сам перевіряє репозиторій кожні 5 хвилин.
