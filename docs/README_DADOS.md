# Gestor de Atividades - Banco de Dados

Este pacote contem a parte de dados da aplicacao do seminario. Foi feito para PostgreSQL, com modelagem simples e pronta para o backend PHP sem framework.

## Arquivos

- `database/01_schema_postgresql.sql`: cria extensao `pgcrypto`, tipos, tabelas, constraints, indices e triggers.
- `database/02_seed_example.sql`: insere usuarios e atividades de exemplo.
- `database/03_useful_queries.sql`: consultas prontas para usar no PHP com PDO.
- `database/gestor_atividades_dump.sql`: dump completo com estrutura e dados de exemplo.

## Como executar

No PostgreSQL, crie o banco:

```sql
CREATE DATABASE gestor_atividades;
```

Depois, no terminal:

```bash
psql -U postgres -d gestor_atividades -f database/01_schema_postgresql.sql
psql -U postgres -d gestor_atividades -f database/02_seed_example.sql
```

Tambem pode executar o dump completo:

```bash
psql -U postgres -d gestor_atividades -f database/gestor_atividades_dump.sql
```

## Modelagem

### users

Representa os usuarios da aplicacao.

Campos principais:

- `id`: identificador do usuario.
- `first_name`: nome.
- `last_name`: sobrenome.
- `birth_date`: data de nascimento.
- `login`: login unico.
- `password_hash`: senha criptografada com `password_hash()` no PHP.
- `created_at` e `updated_at`: controle de criacao e atualizacao.

### activities

Representa as atividades cadastradas por cada usuario.

Campos principais:

- `id`: identificador da atividade.
- `user_id`: dono da atividade.
- `title`: titulo.
- `description`: descricao.
- `created_at`: data de criacao.
- `due_date`: data prevista de conclusao.
- `completed_at`: data real de conclusao, preenchida somente quando concluida.
- `status`: `aberto` ou `concluida`.

### revoked_tokens

Representa tokens JWT invalidados no logout. Isso permite que o usuario faca logout mesmo usando JWT.

Campos principais:

- `token_hash`: hash SHA-256 do token JWT.
- `user_id`: usuario dono do token.
- `revoked_at`: data do logout.
- `expires_at`: data de vencimento original do token.

## Autenticacao escolhida

A abordagem recomendada para o grupo e JWT.

Motivos:

- O frontend e o backend ficarao separados.
- A comunicacao sera feita por AJAX usando JSON.
- O backend nao precisa depender de sessao PHP.
- O token pode ser enviado no header `Authorization: Bearer <token>`.

Fluxo sugerido:

1. Usuario envia `login` e `senha` em JSON para o backend.
2. Backend busca o usuario pelo `login`.
3. Backend valida a senha usando `password_verify($senha, $usuario['password_hash'])`.
4. Se estiver correto, backend gera um JWT com `user_id`, `login` e data de expiracao.
5. Frontend salva o token e envia nas proximas requisicoes.
6. No logout, backend salva o hash do token em `revoked_tokens`.

## Regras atendidas

- Usuario possui nome, sobrenome, data de nascimento, login e senha.
- Atividade possui titulo, descricao, data de criacao, data de conclusao prevista, data de conclusao real e status.
- Cada usuario acessa somente suas proprias atividades.
- Atividades abertas vencidas podem ser identificadas com `due_date < CURRENT_DATE`.
- O banco permite listar, criar, editar, deletar e marcar atividades como concluidas.
- A modelagem esta pronta para APIs JSON no backend PHP.

## Observacao importante sobre senha

Nunca salvar senha pura no banco.

No cadastro:

```php
$hash = password_hash($senha, PASSWORD_DEFAULT);
```

No login:

```php
if (password_verify($senha, $usuario['password_hash'])) {
    // senha correta
}
```

Nos dados de exemplo, a senha `123456` e gerada pelo PostgreSQL com `crypt('123456', gen_salt('bf'))` apenas para testes.

## Endpoints sugeridos para o backend

- `POST /api/register`: cadastrar usuario.
- `POST /api/login`: autenticar e devolver JWT.
- `POST /api/logout`: revogar JWT atual.
- `GET /api/activities`: listar atividades do usuario.
- `GET /api/activities/overdue`: listar atividades atrasadas.
- `POST /api/activities`: criar atividade.
- `PUT /api/activities/{id}`: editar atividade.
- `PATCH /api/activities/{id}/complete`: marcar como concluida.
- `DELETE /api/activities/{id}`: deletar atividade.

Todas as respostas devem ser JSON.
