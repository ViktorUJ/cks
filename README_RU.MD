Русский · [English](README.MD) · [Español](README_ES.MD) · [Français](README_FR.MD) · [Deutsch](README_DE.MD) · [ქართული](README_GE.MD) · [繁體中文](README_TW.MD) · [日本語](README_JP.MD)

# SRE Learning Platform

<p align="center">
  <a href="https://github.com/ViktorUJ/cks"><img src="https://raw.githubusercontent.com/ViktorUJ/terraform-aws-vpc/master/img/logo_192x192.png" width="192" height="192" alt="SRE Learning Platform"/></a>
</p>

**SRE Learning Platform - открытый образовательный проект, где мы создаём курсы, лабораторные и пробные экзамены, чтобы помогать сообществу развивать инженерные навыки и делиться актуальными знаниями.** Сегодня доступны материалы по Kubernetes, безопасности, Istio, Amazon EKS и другим направлениям из каталога ниже. Мы постепенно расширяем платформу: в планах курсы по Prometheus, Elastic Stack, базам данных и другим технологиям, с которыми инженеры работают каждый день.

Курсов и книг много, но технологии меняются быстро, и даже хорошие материалы со временем устаревают. Наша идея - развивать учебные материалы как open-source проект: обновлять их вместе с технологиями, проверять на практике, исправлять ошибки и дополнять опытом сообщества.

Мы хотим, чтобы учиться мог каждый. Платные курсы и книги не всем по карману, особенно студентам, поэтому наши учебные материалы доступны бесплатно. Мы переводим курсы на восемь языков, чтобы иностранный язык не становился препятствием для обучения.

**Для сообщества и вместе с сообществом.** Добавляйте новые темы и лабораторные, помогайте с переводами, присылайте pull request с исправлениями. Делитесь обратной связью о курсах и лабораторных: что было полезно, что стоит улучшить и насколько платформа помогла вам подготовиться к экзаменам и решать задачи в реальной работе. Ваш опыт помогает нам развивать материалы и делать обучение полезнее.

Рассказывайте о платформе и делитесь ссылками на неё в **LinkedIn, Reddit, HackerNoon**, личных блогах, учебных сообществах и любых других источниках. Мы рады таким публикациям: они помогают большему числу людей найти материалы, а сообществу - расти и обмениваться знаниями. [Обратная связь и предложения](https://github.com/ViktorUJ/cks/issues) · [Контакты](#contacts).

Если платформа была вам полезна, [поставьте звезду репозиторию](https://github.com/ViktorUJ/cks). Для нашей команды это приятный знак поддержки и мотивация развивать проект дальше.

## [Быстрый старт через Docker](docs/run_from_docker_RU.MD)

## Курсы, лабораторные и мок-экзамены

| Направление | Курс | Лабы | Мок-экзамены |
|---|---|---|---|
| [CKA](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) | [Общий курс CKA + CKAD](tasks/cka/course/README_RU.md) | [Лабы](docs/labs.MD#cka-labs) | [01](tasks/cka/mock/01/README.MD) · [02](tasks/cka/mock/02/README.MD) |
| [CKAD](https://training.linuxfoundation.org/certification/certified-kubernetes-application-developer-ckad/) | [Общий курс CKA + CKAD](tasks/cka/course/README_RU.md) | [Лабы](docs/labs.MD#cka-labs) | [01](tasks/ckad/mock/01/README.md) · [02](tasks/ckad/mock/02/README.md) |
| [CKS](https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/) | [Курс](tasks/cks/course/README_RU.md) | [Лабы](docs/labs.MD#cks-labs) | [01](tasks/cks/mock/01/README.MD) · [02](tasks/cks/mock/02/README.MD) · [03](tasks/cks/mock/03/README.MD) · [04](tasks/cks/mock/04/README.MD) |
| Amazon EKS | [Курс](tasks/eks/course/README_RU.md) | [Лабы](docs/labs.MD#eks-labs) | - |
| [Istio / ICA](https://training.linuxfoundation.org/certification/istio-certified-associate-ica/) | [Курс](tasks/ica/course/README_RU.md) | [Лабы](docs/labs.MD#ica-labs-istio-certified-associate) | [01](tasks/ica/mock/01/README.MD) · [02](tasks/ica/mock/02/README.MD) |
| [KCSA](https://training.linuxfoundation.org/certification/kubernetes-and-cloud-native-security-associate-kcsa/) | [Курс](tasks/kcsa/course/README_RU.md) | - | [01](tasks/kcsa/mock/01/README.md) · [02](tasks/kcsa/mock/02/README.md) · [03](tasks/kcsa/mock/03/README.md) · [04](tasks/kcsa/mock/04/README.md) |
| [KCNA](https://training.linuxfoundation.org/certification/kubernetes-cloud-native-associate/) | - | - | [01](tasks/kcna/mock/01/README.MD) |
| [LFCS](https://training.linuxfoundation.org/certification/linux-foundation-certified-sysadmin-lfcs/) | - | - | [01](tasks/lfcs/mock/01/README.md) · [02](tasks/lfcs/mock/02/README.md) |
| [AWS Certified AI Practitioner](https://aws.amazon.com/certification/certified-ai-practitioner/) | - | - | [01](tasks/aws_AI_practitioner/mock/01/README.MD) |
| HR-сценарии | - | - | [01](tasks/hr/mock/01/README.md) |

Каталог лабораторных общий: выбирайте язык рядом с каждой переведённой работой. Мок-экзамены остаются на исходном языке.

## Материалы и помощь

[Документация и инструкции](docs/README_RU.md) · [Участие в проекте](docs/contributing_RU.md) · [История изменений](CHANGELOG/CHANGELOG.MD)

<a id="contacts"></a>

## Совместная подготовка и сотрудничество

Telegram-каналы для совместной подготовки: [CKA](https://t.me/sre_platform_cka) · [CKS](https://t.me/sre_platform_cks) · [CKAD](https://t.me/sre_platform_ckad).

Вопросы, предложения и сотрудничество: [Email](mailto:viktoruj@gmail.com) · [Telegram](https://t.me/viktor_uj) · [LinkedIn](https://www.linkedin.com/in/viktar-mikalayeu-mns).

## Лицензия

Проект распространяется под [Apache License 2.0](LICENSE).
