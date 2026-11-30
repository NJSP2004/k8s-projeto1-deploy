# Projeto 1: Deploy de aplicação no Kubernetes (DIO)

Deploy de uma aplicação de três camadas (frontend estático, backend PHP e banco MySQL) em um cluster Kubernetes. O repositório reúne o código da aplicação, os dockerfiles, o pipeline que gera as imagens e os manifestos do Kubernetes.

Aplicação base: [denilsonbonatti/k8s-projeto1-app-base](https://github.com/denilsonbonatti/k8s-projeto1-app-base)

## Arquitetura

- **Frontend** (`frontend/`): `index.html`, `css.css` e `js.js`. Página estática com um formulário de comentários que envia os dados ao backend.
- **Backend** (`backend/`): PHP com Apache. Recebe os dados do formulário e grava na tabela `mensagens`. Roda com 6 réplicas, distribuídas entre os nós.
- **Banco de dados** (`database/`): MySQL 8.0 com 1 réplica. A tabela `mensagens` tem os campos `id`, `nome`, `email` e `comentario`.
- **Rede**: o backend é exposto por um Service `LoadBalancer` (porta 80). O MySQL fica atrás de um Service interno `ClusterIP` chamado `mysql-connection`, que é o host usado no `conexao.php`.

```
Frontend (estático)
        |
  Load Balancer
        |
Cluster Kubernetes (3 nós)
  Backend x6  --->  MySQL x1 (mysql-connection)
```

## Estrutura do repositório

```
.
├── .github/workflows/build.yml   # build e publicação das imagens
├── backend/                      # dockerfile, index.php, conexao.php
├── database/                     # dockerfile, sql.sql
├── frontend/                     # index.html, css.css, js.js
├── deployment.yml                # Deployments do MySQL e do backend
└── services.yml                  # Services do MySQL e do backend
```

## Imagens no Docker Hub

- Backend: [previatt0/projeto-backend:1.0](https://hub.docker.com/r/previatt0/projeto-backend)
- Database: [previatt0/projeto-database:1.0](https://hub.docker.com/r/previatt0/projeto-database)

As imagens são construídas e publicadas pelo GitHub Actions (`.github/workflows/build.yml`), a cada push na branch `main` ou manualmente. As credenciais do Docker Hub ficam nos secrets `DOCKERHUB_USERNAME` e `DOCKERHUB_TOKEN` do repositório.

## Como subir no cluster

1. Aplicar os manifestos:

   ```bash
   kubectl apply -f deployment.yml -f services.yml
   ```

2. Conferir os pods (6 do backend distribuídos entre os nós e 1 do MySQL):

   ```bash
   kubectl get pods -o wide
   ```

3. Aguardar o IP externo do Load Balancer:

   ```bash
   kubectl get svc php --watch
   ```

4. Editar `frontend/js.js` e preencher o `url` com `http://IP_EXTERNO/index.php`.

5. Abrir `frontend/index.html` no navegador e enviar um comentário.

## Observações

- O MySQL roda sem volume persistente: se o pod reiniciar, os dados são perdidos.
- As credenciais do banco (`Senha123`) são de exemplo, para uso didático. Em produção, devem ficar em Secrets do Kubernetes.
- O `url` do `js.js` fica vazio no repositório, porque o IP do Load Balancer só existe depois do deploy.