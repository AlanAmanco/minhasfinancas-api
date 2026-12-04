# Minhas Finanças — API

API REST para controle de finanças pessoais. Cada usuário registra suas receitas e despesas (os **lançamentos**), acompanha o status de cada uma e consulta o saldo.
Projeto de estudos de 2022. O front-end, em React, fica no repositório [minhas-financas-app](https://github.com/AlanAmanco/minhas-financas-app).

## Tecnologias

- Java 8 e Spring Boot 2.7 (Web, Data JPA, Security)
- Login com token JWT (biblioteca jjwt) e senha guardada com BCrypt
- PostgreSQL

## Organização do código

| Pasta (`src/main/java/.../minhasfinancas`) | O que tem |
|---|---|
| `api/resource` | os controllers REST e o filtro que lê o token JWT |
| `service` e `service/impl` | as regras de negócio (validação, saldo, autenticação) |
| `model/entity`, `model/enums`, `model/repository` | as entidades JPA, os tipos e status, e os repositórios |
| `DTO` | os objetos de entrada e saída da API |
| `config` | segurança (rotas liberadas, BCrypt) e CORS |
| `exception` | os erros de regra de negócio e de autenticação |

## Endpoints

Rotas marcadas com "sim" exigem o cabeçalho `Authorization: Bearer <token>`.

| Método | Caminho | O que faz | Token |
|---|---|---|---|
| POST | `/api/usuarios` | cadastra um usuário (`nome`, `email`, `senha`); o email não pode repetir | não |
| POST | `/api/usuarios/autenticar` | faz o login e devolve `nome`, `id` e `token` | não |
| GET | `/api/usuarios/{id}/saldo` | saldo: receitas menos despesas, contando só os lançamentos efetivados | sim |
| GET | `/api/lancamentos?usuario={id}&descricao=&mes=&ano=` | busca os lançamentos do usuário; `descricao`, `mes` e `ano` são filtros opcionais | sim |
| GET | `/api/lancamentos/{id}` | busca um lançamento | sim |
| POST | `/api/lancamentos` | cria um lançamento, que começa como `PENDENTE` | sim |
| PUT | `/api/lancamentos/{id}` | altera um lançamento | sim |
| PUT | `/api/lancamentos/{id}/atualiza-status` | muda o status para `PENDENTE`, `CANCELADO` ou `EFETIVADO` | sim |
| DELETE | `/api/lancamentos/{id}` | exclui um lançamento | sim |

**Regras de um lançamento:** descrição preenchida, mês de 1 a 12, ano com 4 dígitos, valor maior que zero, usuário informado e tipo `RECEITA` ou `DESPESA`.

## Como rodar

**Precisa de:** Java 8 (a versão definida no `pom.xml`) e PostgreSQL.

1. **Criar o banco e as tabelas** (o script está na raiz do repositório):

   ```bash
   psql -U postgres -c "CREATE DATABASE minhasfinancas;"
   psql -U postgres -d minhasfinancas -f criar-banco.sql
   ```

2. **Conferir a conexão** em `src/main/resources/application.properties`. O padrão é o usuário `postgres` com a senha `123` em `localhost:5432`; troque pela senha do seu PostgreSQL.

3. **Subir a API:**

   ```bash
   ./mvnw spring-boot:run        # no Windows: mvnw.cmd spring-boot:run
   ```

   Ela responde em http://localhost:8080. O token vale 30 minutos (`jwt.expiracao`).

### Exemplo rápido

```bash
# cadastrar e fazer login
curl -X POST http://localhost:8080/api/usuarios -H "Content-Type: application/json" \
     -d '{"nome":"Ana","email":"ana@exemplo.com","senha":"123456"}'
curl -X POST http://localhost:8080/api/usuarios/autenticar -H "Content-Type: application/json" \
     -d '{"email":"ana@exemplo.com","senha":"123456"}'

# com o token devolvido no login (e o id do usuário):
curl -X POST http://localhost:8080/api/lancamentos -H "Authorization: Bearer SEU_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{"descricao":"Salário","mes":11,"ano":2022,"valor":5000,"tipo":"RECEITA","usuario":1}'
```

## Observação

A senha do banco e a chave que assina o token estão no `application.properties` porque este é um projeto de estudo. Num ambiente real, elas viriam de variáveis de ambiente ou de um cofre de segredos.
