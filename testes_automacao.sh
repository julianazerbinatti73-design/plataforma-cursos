
#!/bin/bash

# ==========================================================
# [FLUXO] PROJETO: PLATAFORMA DE CURSOS
# [FLUXO] SCRIPT: TESTES AUTOMATIZADOS DE API REST
# [FLUXO] TECNOLOGIAS: BASH + CURL + JQ
# [FLUXO] OBJETIVO: TESTAR CURSOS E MATRICULAS
# ==========================================================


# ==========================================================
# [FLUXO] 1. CONFIGURACAO DO AMBIENTE
# ==========================================================

# [FLUXO] Define o endereco da API
URL="http://localhost:3018"

# [FLUXO] Define o arquivo de armazenamento dos logs
LOG="resultado_execucao.log"

# [FLUXO] Define o arquivo temporario das respostas JSON
RESPOSTA="/tmp/resposta_api.json"

# [TRANSF] Inicializa os indicadores dos testes
TOTAL=0
APROVADOS=0
REPROVADOS=0


# ==========================================================
# [FLUXO] 2. INICIALIZACAO DO ARQUIVO DE LOG
# ==========================================================

# [FLUXO] Cria o cabecalho do relatorio
echo "==========================================" > "$LOG"
echo " TESTES AUTOMATIZADOS - PLATAFORMA CURSOS" >> "$LOG"
echo " Data: $(date)" >> "$LOG"
echo "==========================================" >> "$LOG"


# ==========================================================
# [FLUXO] 3. FUNCAO DE REQUISICAO HTTP
# ==========================================================

# [FLUXO] Funcao responsavel por comunicar com a API
requisicao() {

    # [TRANSF] Recebe os parametros da requisicao
    METODO="$1"
    ENDPOINT="$2"
    DADOS="$3"

    # [TRANSF] Verifica se existem dados para envio
    if [ -n "$DADOS" ]; then

        # [FLUXO] Envia requisicao HTTP com corpo JSON
        # [FLUXO] Armazena a resposta no arquivo temporario
        # [FLUXO] Captura o codigo HTTP retornado
        STATUS=$(curl -s -o "$RESPOSTA" -w "%{http_code}" \
            -X "$METODO" "$URL$ENDPOINT" \
            -H "Content-Type: application/json" \
            -d "$DADOS")

    else

        # [FLUXO] Envia requisicao HTTP sem corpo JSON
        STATUS=$(curl -s -o "$RESPOSTA" -w "%{http_code}" \
            -X "$METODO" "$URL$ENDPOINT")

    fi

    # [ERRO] Verifica se ocorreu falha de comunicacao
    if [ "$STATUS" = "000" ]; then
        echo "[ERRO] Falha de comunicacao com a API" | tee -a "$LOG"
    fi
}


# ==========================================================
# [TRANSF] 4. FUNCAO DE VERIFICACAO DOS TESTES
# ==========================================================

# [TRANSF] Compara o resultado recebido com o esperado
verificar() {

    # [TRANSF] Recebe a descricao e o codigo HTTP esperado
    DESCRICAO="$1"
    ESPERADO="$2"

    # [TRANSF] Incrementa o contador geral
    TOTAL=$((TOTAL + 1))

    # [ERRO] Compara o status recebido com o esperado
    if [ "$STATUS" = "$ESPERADO" ]; then

        # [FLUXO] Registra o teste aprovado no terminal e log
        echo "[APROVADO] $DESCRICAO - HTTP $STATUS" | tee -a "$LOG"

        # [TRANSF] Atualiza o contador de aprovados
        APROVADOS=$((APROVADOS + 1))

    else

        # [ERRO] Registra a divergencia encontrada
        echo "[REPROVADO] $DESCRICAO - Esperado: $ESPERADO | Recebido: $STATUS" | tee -a "$LOG"

        # [TRANSF] Atualiza o contador de reprovados
        REPROVADOS=$((REPROVADOS + 1))

    fi
}


# ==========================================================
# [FLUXO] 5. INICIO DOS TESTES DE CURSOS
# ==========================================================

echo "========== TESTES DE CURSOS ==========" | tee -a "$LOG"


# ----------------------------------------------------------
# [FLUXO] TESTE 01 - CADASTRAR CURSO
# ----------------------------------------------------------

# [FLUXO] Envia dados de um novo curso para a API
requisicao POST "/api/cursos" '{
    "nome": "Desenvolvimento Web",
    "descricao": "Curso de HTML CSS e JavaScript",
    "carga_horaria": 80,
    "categoria": "Programacao",
    "instrutor": "Carlos Silva"
}'

# [ERRO] Verifica se o cadastro retornou HTTP 201
verificar "Cadastrar curso" 201


# ----------------------------------------------------------
# [TRANSF] EXTRAIR IDENTIFICADOR DO CURSO
# ----------------------------------------------------------

# [TRANSF] Utiliza JQ para extrair o ID do JSON
CURSO_ID=$(jq -r '.curso.id // empty' "$RESPOSTA")

# [ERRO] Verifica se o identificador foi encontrado
if [ -z "$CURSO_ID" ]; then

    # [ERRO] Registra falha e interrompe a execucao
    echo "ERRO: Nao foi possivel cadastrar o curso." | tee -a "$LOG"

    exit 1
fi


# ----------------------------------------------------------
# [FLUXO] TESTE 02 - LISTAR CURSOS
# ----------------------------------------------------------

requisicao GET "/api/cursos" ""

# [ERRO] Espera HTTP 200
verificar "Listar cursos" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 03 - BUSCAR CURSO POR ID
# ----------------------------------------------------------

requisicao GET "/api/cursos/$CURSO_ID" ""

# [ERRO] Espera HTTP 200
verificar "Buscar curso por ID" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 04 - FILTRAR POR CATEGORIA
# ----------------------------------------------------------

requisicao GET "/api/cursos?categoria=Programacao" ""

# [ERRO] Espera HTTP 200
verificar "Filtrar cursos por categoria" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 05 - PESQUISAR POR NOME
# ----------------------------------------------------------

requisicao GET "/api/cursos?nome=Web" ""

# [ERRO] Espera HTTP 200
verificar "Pesquisar cursos por nome" 200


# ----------------------------------------------------------
# [ERRO] TESTE 06 - VALIDAR CADASTRO INCOMPLETO
# ----------------------------------------------------------

requisicao POST "/api/cursos" '{"nome":"Curso incompleto"}'

# [ERRO] Espera HTTP 400
verificar "Validar cadastro de curso" 400


# ----------------------------------------------------------
# [FLUXO] TESTE 07 - ATUALIZAR CURSO
# ----------------------------------------------------------

requisicao PUT "/api/cursos/$CURSO_ID" '{
    "nome": "Desenvolvimento Web Full Stack",
    "descricao": "Curso completo",
    "carga_horaria": 120,
    "categoria": "Programacao",
    "instrutor": "Carlos Silva"
}'

# [ERRO] Espera HTTP 200
verificar "Atualizar curso" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 08 - ATUALIZAR PARCIALMENTE
# ----------------------------------------------------------

requisicao PATCH "/api/cursos/$CURSO_ID" \
    '{"nome":"Curso Atualizado via PATCH"}'

# [ERRO] Espera HTTP 200
verificar "Atualizar parcialmente curso" 200


# ----------------------------------------------------------
# [ERRO] TESTE 09 - VALIDAR CARGA HORARIA NEGATIVA
# ----------------------------------------------------------

requisicao PUT "/api/cursos/$CURSO_ID" \
    '{"carga_horaria":-10}'

# [ERRO] Espera HTTP 400
verificar "Validar atualizacao de curso" 400


# ==========================================================
# [FLUXO] 6. INICIO DOS TESTES DE MATRICULAS
# ==========================================================

echo "========== TESTES DE MATRICULAS ==========" | tee -a "$LOG"


# ----------------------------------------------------------
# [FLUXO] TESTE 10 - CADASTRAR MATRICULA
# ----------------------------------------------------------

# [FLUXO] Envia os dados da matricula
requisicao POST "/api/matriculas" "{
    \"aluno\":\"Juliana Garrido\",
    \"email\":\"juliana@email.com\",
    \"curso_id\":$CURSO_ID
}"

# [ERRO] Espera HTTP 201
verificar "Cadastrar matricula" 201


# ----------------------------------------------------------
# [TRANSF] EXTRAIR IDENTIFICADOR DA MATRICULA
# ----------------------------------------------------------

# [TRANSF] Extrai o ID da resposta JSON
MATRICULA_ID=$(jq -r '.matricula.id // empty' "$RESPOSTA")

# [ERRO] Verifica se o ID foi encontrado
if [ -z "$MATRICULA_ID" ]; then

    # [ERRO] Interrompe em caso de falha
    echo "ERRO: Nao foi possivel cadastrar a matricula." | tee -a "$LOG"

    exit 1
fi


# ----------------------------------------------------------
# [FLUXO] TESTE 11 - LISTAR MATRICULAS
# ----------------------------------------------------------

requisicao GET "/api/matriculas" ""

# [ERRO] Espera HTTP 200
verificar "Listar matriculas" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 12 - BUSCAR MATRICULA POR ID
# ----------------------------------------------------------

requisicao GET "/api/matriculas/$MATRICULA_ID" ""

# [ERRO] Espera HTTP 200
verificar "Buscar matricula por ID" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 13 - FILTRAR POR ALUNO
# ----------------------------------------------------------

requisicao GET "/api/matriculas?aluno=Juliana" ""

# [ERRO] Espera HTTP 200
verificar "Filtrar por aluno" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 14 - FILTRAR POR CURSO
# ----------------------------------------------------------

requisicao GET "/api/matriculas?curso_id=$CURSO_ID" ""

# [ERRO] Espera HTTP 200
verificar "Filtrar por curso" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 15 - FILTRAR POR STATUS
# ----------------------------------------------------------

requisicao GET "/api/matriculas?status=ativa" ""

# [ERRO] Espera HTTP 200
verificar "Filtrar por status" 200


# ----------------------------------------------------------
# [ERRO] TESTE 16 - VALIDAR MATRICULA INVALIDA
# ----------------------------------------------------------

requisicao POST "/api/matriculas" '{
    "aluno":"Aluno Invalido",
    "email":"emailinvalido",
    "curso_id":999
}'

# [ERRO] Espera HTTP 400
verificar "Validar cadastro de matricula" 400


# ----------------------------------------------------------
# [FLUXO] TESTE 17 - ATUALIZAR MATRICULA
# ----------------------------------------------------------

requisicao PUT "/api/matriculas/$MATRICULA_ID" \
    '{"status":"concluida"}'

# [ERRO] Espera HTTP 200
verificar "Atualizar matricula" 200


# ----------------------------------------------------------
# [FLUXO] TESTE 18 - ATUALIZAR PARCIALMENTE MATRICULA
# ----------------------------------------------------------

requisicao PATCH "/api/matriculas/$MATRICULA_ID" \
    '{"status":"ativa"}'

# [ERRO] Espera HTTP 200
verificar "Atualizar parcialmente matricula" 200


# ----------------------------------------------------------
# [ERRO] TESTE 19 - VALIDAR STATUS INVALIDO
# ----------------------------------------------------------

requisicao PUT "/api/matriculas/$MATRICULA_ID" \
    '{"status":"invalida"}'

# [ERRO] Espera HTTP 400
verificar "Validar atualizacao de matricula" 400


# ----------------------------------------------------------
# [FLUXO] TESTE 20 - EXCLUIR MATRICULA
# ----------------------------------------------------------

requisicao DELETE "/api/matriculas/$MATRICULA_ID" ""

# [ERRO] Espera HTTP 200
verificar "Excluir matricula" 200


# ----------------------------------------------------------
# [ERRO] TESTE 21 - VERIFICAR MATRICULA EXCLUIDA
# ----------------------------------------------------------

requisicao GET "/api/matriculas/$MATRICULA_ID" ""

# [ERRO] Espera HTTP 404
verificar "Verificar matricula excluida" 404


# ==========================================================
# [FLUXO] 7. TESTES FINAIS DE CURSOS
# ==========================================================

echo "========== TESTES FINAIS ==========" | tee -a "$LOG"


# ----------------------------------------------------------
# [FLUXO] TESTE 22 - EXCLUIR CURSO
# ----------------------------------------------------------

requisicao DELETE "/api/cursos/$CURSO_ID" ""

# [ERRO] Espera HTTP 200
verificar "Excluir curso" 200


# ----------------------------------------------------------
# [ERRO] TESTE 23 - VERIFICAR CURSO EXCLUIDO
# ----------------------------------------------------------

requisicao GET "/api/cursos/$CURSO_ID" ""

# [ERRO] Espera HTTP 404
verificar "Verificar curso excluido" 404


# ----------------------------------------------------------
# [ERRO] TESTE 24 - VERIFICAR ROTA INEXISTENTE
# ----------------------------------------------------------

requisicao GET "/api/rota-inexistente" ""

# [ERRO] Espera HTTP 404
verificar "Verificar rota inexistente" 404


# ==========================================================
# [TRANSF] 8. CONSOLIDACAO DOS RESULTADOS
# ==========================================================

# [FLUXO] Exibe e registra o relatorio final
echo "==========================================" | tee -a "$LOG"

# [TRANSF] Apresenta total de testes executados
echo "TOTAL: $TOTAL" | tee -a "$LOG"

# [TRANSF] Apresenta quantidade de aprovados
echo "APROVADOS: $APROVADOS" | tee -a "$LOG"

# [TRANSF] Apresenta quantidade de reprovados
echo "REPROVADOS: $REPROVADOS" | tee -a "$LOG"

echo "==========================================" | tee -a "$LOG"


# ==========================================================
# [FLUXO] 9. LIMPEZA DO AMBIENTE
# ==========================================================

# [FLUXO] Remove o arquivo temporario de resposta
rm -f "$RESPOSTA"


# ==========================================================
# [ERRO] 10. RESULTADO FINAL DA AUTOMACAO
# ==========================================================

# [ERRO] Verifica se todos os testes foram aprovados
if [ "$REPROVADOS" -eq 0 ]; then

    # [FLUXO] Registra sucesso da execucao
    echo "RESULTADO: TODOS OS TESTES APROVADOS" | tee -a "$LOG"

    # [FLUXO] Retorna codigo de sucesso
    exit 0

else

    # [ERRO] Registra existencia de falhas
    echo "RESULTADO: EXISTEM FALHAS" | tee -a "$LOG"

    # [ERRO] Retorna codigo de falha
    exit 1

fi

# ==========================================================
# [FLUXO] FIM DO SCRIPT DE AUTOMACAO
# ==========================================================

