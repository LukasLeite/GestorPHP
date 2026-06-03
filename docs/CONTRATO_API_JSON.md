# Contrato JSON sugerido

Este arquivo orienta o backend PHP e o frontend. Os nomes seguem os campos do banco.

## Padrao de autenticacao

Depois do login, enviar o token em todas as rotas privadas:

```http
Authorization: Bearer TOKEN_AQUI
Content-Type: application/json
```

## POST /api/register

Request:

```json
{
  "first_name": "Joao",
  "last_name": "Silva",
  "birth_date": "2001-04-15",
  "login": "joao.silva",
  "password": "123456"
}
```

Response `201`:

```json
{
  "id": 1,
  "first_name": "Joao",
  "last_name": "Silva",
  "birth_date": "2001-04-15",
  "login": "joao.silva",
  "created_at": "2026-05-31T16:45:00"
}
```

## POST /api/login

Request:

```json
{
  "login": "joao.silva",
  "password": "123456"
}
```

Response `200`:

```json
{
  "token": "jwt.token.aqui",
  "user": {
    "id": 1,
    "first_name": "Joao",
    "last_name": "Silva",
    "login": "joao.silva"
  },
  "overdue_activities": [
    {
      "id": 2,
      "title": "Revisar atividades atrasadas",
      "due_date": "2026-05-29",
      "status": "aberto"
    }
  ]
}
```

## POST /api/logout

Request: sem corpo. O backend usa o JWT enviado no header.

Response `200`:

```json
{
  "message": "Logout realizado com sucesso."
}
```

## GET /api/activities

Response `200`:

```json
[
  {
    "id": 1,
    "title": "Preparar tela principal",
    "description": "Listar atividades do usuario autenticado.",
    "created_at": "2026-05-31T16:45:00",
    "due_date": "2026-06-05",
    "completed_at": null,
    "status": "aberto",
    "is_overdue": false
  }
]
```

## POST /api/activities

Request:

```json
{
  "title": "Preparar tela principal",
  "description": "Listar atividades do usuario autenticado.",
  "due_date": "2026-06-05"
}
```

Response `201`: retorna a atividade criada.

## PUT /api/activities/{id}

Request:

```json
{
  "title": "Preparar tela principal",
  "description": "Atualizar listagem apos editar, deletar ou concluir.",
  "due_date": "2026-06-06"
}
```

Response `200`: retorna a atividade atualizada.

## PATCH /api/activities/{id}/complete

Request: sem corpo.

Response `200`: retorna a atividade com `status = "concluida"` e `completed_at` preenchido.

## DELETE /api/activities/{id}

Response `200`:

```json
{
  "message": "Atividade removida com sucesso."
}
```

## Padrao de erro

```json
{
  "error": "Mensagem clara do erro."
}
```

Codigos comuns:

- `400`: dados invalidos.
- `401`: usuario nao autenticado ou token invalido.
- `403`: usuario tentando acessar recurso de outro usuario.
- `404`: recurso nao encontrado.
- `409`: login ja cadastrado.
- `500`: erro interno.
