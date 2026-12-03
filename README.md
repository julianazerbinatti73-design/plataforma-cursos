# Plataforma de Cursos — API RESTful
## Sobre o projeto

Projeto Final Integrador da disciplina Programação Back-End 1 (PBE1).

O projeto consiste no desenvolvimento de uma API RESTful para gerenciamento de cursos e matrículas de alunos, utilizando Node.js e Express.

## Tecnologias utilizadas

* Node.js
* Express
* JavaScript
* Bash
* Debian Linux
* Git e GitHub
* cURL
* jq

## Entidades

### Cursos

* id
* nome
* descricao
* carga_horaria
* categoria
* instrutor
* ativo

### Matrículas

* id
* aluno
* email
* curso_id
* data_matricula
* status

## Endpoints

### Cursos

| Método | Endpoint        | Descrição       |
| ------ | --------------- | --------------- |
| GET    | /api/cursos     | Listar cursos   |
| GET    | /api/cursos/:id | Buscar curso    |
| POST   | /api/cursos     | Cadastrar curso |
| PUT    | /api/cursos/:id | Atualizar curso |
| DELETE | /api/cursos/:id | Excluir curso   |

### Matrículas

| Método | Endpoint            | Descrição           |
| ------ | ------------------- | ------------------- |
| GET    | /api/matriculas     | Listar matrículas   |
| GET    | /api/matriculas/:id | Buscar matrícula    |
| POST   | /api/matriculas     | Cadastrar matrícula |
| PUT    | /api/matriculas/:id | Atualizar matrícula |
| DELETE | /api/matriculas/:id | Excluir matrícula   |

## Query Params

Exemplos de filtros:

* /api/cursos?nome=Web
* /api/cursos?categoria=Programacao
* /api/matriculas?aluno=Juliana
* /api/matriculas?curso_id=1
* /api/matriculas?status=ativa

## Códigos HTTP

* 200: Operação realizada com sucesso.
* 201: Registro criado com sucesso.
* 400: Dados inválidos.
* 404: Registro ou endpoint não encontrado.
* 500: Erro interno do servidor.

## Instalação

Clone o repositório:

```bash
git clone URL_DO_REPOSITORIO
cd plataforma-cursos
```

Instale as dependências:

```bash
npm install
```

Inicie o servidor:

```bash
npm run dev
```

A API estará disponível em:

```text
http://localhost:3018
```

## Testes automatizados

Instale o jq:

```bash
sudo apt install jq -y
```

Execute:

```bash
chmod +x scripts/testes.sh
./scripts/testes.sh
```

O resultado será armazenado em:

```text
resultado_execucao.log
```

## Gerenciamento de processos

Consultar processos:

```bash
ps aux | grep node
```

Consultar a porta:

```bash
sudo lsof -i :3018
```

Encerrar processo:

```bash
kill PID
```
-------------------------------
Exercício 1:

Execução dos curls (requisições):

1. POST — Cadastra um novo curso e guarda automaticamente o ID para os próximos comandos.
   
curl -sS -X POST http://localhost:3018/api/cursos -H "Content-Type: application/json" -d '{"nome":"Curso Teste","descricao":"Curso para testes","carga_horaria":40,"categoria":"Programacao","instrutor":"Carlos Silva"}' | tee /tmp/curso_resposta.json | jq '.'; CURSO_ID=$(jq -r '.curso.id' /tmp/curso_resposta.json); echo "ID do curso: $CURSO_ID"


2. GET — Consulta todos os cursos cadastrados.

curl -i http://localhost:3018/api/cursos


3. PUT — Atualiza todos os dados do curso.
   
curl -i -X PUT http://localhost:3018/api/cursos/$CURSO_ID -H "Content-Type: application/json" -d '{"nome":"Curso Atualizado","descricao":"Curso atualizado completo","carga_horaria":50,"categoria":"Programacao","instrutor":"Carlos Silva"}'


4. PATCH — Atualiza somente o nome do curso.
   
curl -i -X PATCH http://localhost:3018/api/cursos/$CURSO_ID -H "Content-Type: application/json" -d '{"nome":"Curso Atualizado via PATCH"}'


5. DELETE — Exclui o curso cadastrado.
    
curl -i -X DELETE http://localhost:3018/api/cursos/$CURSO_ID


Executar na ordem, no mesmo terminal, com o servidor rodando na porta 3018.
----------------------------------------------
Exercício 2:
1. Iniciar o servidor:
npm start


2. Abrir outro terminal, entrar na pasta do projeto e executar:
./testes_automacao.sh

----------------------------------------------
Exercício 3:
fuser -k 3018/tcp

----------------------------------------------
Para visualização de gráficos:
Curso 1 — Desenvolvimento Web
curl -i -X POST http://localhost:3018/api/cursos \
-H "Content-Type: application/json" \
-d '{
  "nome": "Desenvolvimento Web",
  "descricao": "Desenvolvimento de sites e aplicações web",
  "carga_horaria": 80,
  "categoria": "Programacao",
  "instrutor": "Carlos Silva"
}'


Curso 2 — Banco de Dados
curl -i -X POST http://localhost:3018/api/cursos \
-H "Content-Type: application/json" \
-d '{
  "nome": "Banco de Dados",
  "descricao": "Modelagem e gerenciamento de bancos de dados",
  "carga_horaria": 60,
  "categoria": "Tecnologia",
  "instrutor": "Mariana Costa"
}'


Curso 3 — Design Digital
curl -i -X POST http://localhost:3018/api/cursos \
-H "Content-Type: application/json" \
-d '{
  "nome": "Design Digital",
  "descricao": "Fundamentos de design e comunicação visual",
  "carga_horaria": 40,
  "categoria": "Design",
  "instrutor": "Ana Souza"
}'


Resultado esperado
Cada cadastro deve retornar HTTP/1.1 201 Created.

Os IDs serão gerados automaticamente. Como os arrays começam vazios, os três primeiros cursos normalmente receberão IDs 1, 2 e 3.

Os nomes e dados acima são registros de demonstração para testar o projeto. Se forem dados reais, substitua pelos cursos cadastrados no seu trabalho.
3. Conferir os cursos cadastrados
Execute:
curl -s http://localhost:3018/api/cursos | jq .


Você deverá visualizar os três cursos em formato JSON, incluindo seus IDs, categorias, cargas horárias e instrutores.
4. Cadastrar as matrículas
Agora vamos vincular alunos aos cursos.

A matrícula precisa receber um curso_id que exista na API.

##Matrícula 1 — Desenvolvimento Web##
curl -i -X POST http://localhost:3018/api/matriculas \
-H "Content-Type: application/json" \
-d '{
  "aluno": "Joao Pereira",
  "email": "joao@email.com",
  "curso_id": 1
}'


##Matrícula 2 — Desenvolvimento Web##
curl -i -X POST http://localhost:3018/api/matriculas \
-H "Content-Type: application/json" \
-d '{
  "aluno": "Maria Oliveira",
  "email": "maria@email.com",
  "curso_id": 1
}'


##Matrícula 3 — Banco de Dados##
curl -i -X POST http://localhost:3018/api/matriculas \
-H "Content-Type: application/json" \
-d '{
  "aluno": "Pedro Santos",
  "email": "pedro@email.com",
  "curso_id": 2
}'


##Matrícula 4 — Design Digital##
curl -i -X POST http://localhost:3018/api/matriculas \
-H "Content-Type: application/json" \
-d '{
  "aluno": "Julia Martins",
  "email": "julia@email.com",
  "curso_id": 3
}'


Cada matrícula deve retornar 201 Created e receber automaticamente o status ativa.
##5. Conferir as matrículas##
Execute:
curl -s http://localhost:3018/api/matriculas | jq .


Você deverá encontrar quatro matrículas, cada uma relacionada ao curso correspondente.

Todos estarão inicialmente com status ativa.
##6. Consultar o dashboard##
Agora vamos conferir se a API está calculando os dados corretamente:
curl -s http://localhost:3018/api/v1/dashboard | jq .

## Observação

Os dados são armazenados em arrays JavaScript e permanecem disponíveis somente enquanto o servidor estiver em execução. Ao reiniciar a aplicação, os registros são reiniciados.

## Equipe

Projeto desenvolvido em dupla para a disciplina PBE1.

* Integrante 1: Juliana Zerbinatti Sendon Garrido n°18
* Integrante 2: Julia Souza Zampieri n°17

## Objetivo

Aplicar os conhecimentos de desenvolvimento de APIs RESTful, validação de dados, automação com Bash, gerenciamento de processos Linux e versionamento com Git e GitHub.

