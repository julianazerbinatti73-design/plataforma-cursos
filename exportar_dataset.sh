
#!/bin/bash

# [FLUXO] Definindo origem e destino dos dados
API_BASE="http://localhost:3018"
API_CURSOS="$API_BASE/api/cursos"
API_MATRICULAS="$API_BASE/api/matriculas"

CSV_CURSOS="cursos.csv"
CSV_MATRICULAS="matriculas.csv"
CSV_OUT="dataset_analitico.csv"

# [FLUXO] Verificando ferramentas necessárias
for FERRAMENTA in curl jq; do
    if ! command -v "$FERRAMENTA" >/dev/null 2>&1; then
        echo "[ERRO] Ferramenta não encontrada: $FERRAMENTA"
        exit 1
    fi
done

# [FLUXO] Extraindo dados brutos dos cursos
echo "[FLUXO] Extraindo dados dos cursos..."

if ! DADOS_CURSOS=$(curl -sS --fail "$API_CURSOS"); then
    echo "[ERRO] Falha na comunicação com a API de cursos."
    exit 1
fi

# [FLUXO] Extraindo dados brutos das matrículas
echo "[FLUXO] Extraindo dados das matrículas..."

if ! DADOS_MATRICULAS=$(curl -sS --fail "$API_MATRICULAS"); then
    echo "[ERRO] Falha na comunicação com a API de matrículas."
    exit 1
fi

# [ERRO] Verificando se as respostas contêm JSON válido
if ! echo "$DADOS_CURSOS" | jq empty 2>/dev/null; then
    echo "[ERRO] Resposta de cursos não contém JSON válido."
    exit 1
fi

if ! echo "$DADOS_MATRICULAS" | jq empty 2>/dev/null; then
    echo "[ERRO] Resposta de matrículas não contém JSON válido."
    exit 1
fi

# [ERRO] Verificando se as respostas são listas
if ! echo "$DADOS_CURSOS" | jq -e 'type == "array"' >/dev/null; then
    echo "[ERRO] A resposta de cursos não é uma lista."
    exit 1
fi

if ! echo "$DADOS_MATRICULAS" | jq -e 'type == "array"' >/dev/null; then
    echo "[ERRO] A resposta de matrículas não é uma lista."
    exit 1
fi

# [ERRO] Verificando se existem registros
if [ "$(echo "$DADOS_CURSOS" | jq 'length')" -eq 0 ]; then
    echo "[ERRO] Não existem cursos cadastrados."
    exit 1
fi

# [TRANSF] Convertendo os cursos de JSON para CSV
echo "[TRANSF] Transformando cursos em CSV..."

if ! echo "$DADOS_CURSOS" | jq -r '
(["ID","NOME","DESCRICAO","CARGA_HORARIA","CATEGORIA","INSTRUTOR","ATIVO"] | @csv),
(.[] | [.id, .nome, .descricao, .carga_horaria, .categoria, .instrutor, .ativo] | @csv)
' > "$CSV_CURSOS"; then
    echo "[ERRO] Falha na transformação dos cursos."
    exit 1
fi

# [TRANSF] Convertendo as matrículas de JSON para CSV
echo "[TRANSF] Transformando matrículas em CSV..."

if ! echo "$DADOS_MATRICULAS" | jq -r '
(["ID","ALUNO","EMAIL","CURSO_ID","DATA_MATRICULA","STATUS"] | @csv),
(.[] | [.id, .aluno, .email, .curso_id, .data_matricula, .status] | @csv)
' > "$CSV_MATRICULAS"; then
    echo "[ERRO] Falha na transformação das matrículas."
    exit 1
fi

# [TRANSF] Relacionando cursos e matrículas
echo "[TRANSF] Gerando dataset analítico integrado..."

if ! jq -n -r \
    --argjson cursos "$DADOS_CURSOS" \
    --argjson matriculas "$DADOS_MATRICULAS" '

    (["ID","NOME","CATEGORIA","CARGA_HORARIA",
    "INSTRUTOR","ATIVO","TOTAL_MATRICULAS",
    "MATRICULAS_ATIVAS","MATRICULAS_CANCELADAS",
    "MATRICULAS_CONCLUIDAS"] | @csv),

    ($cursos[] |
        . as $curso |
        ($matriculas | map(select((.curso_id | tostring) == ($curso.id | tostring)))) as $relacionadas |
        [
            $curso.id,
            $curso.nome,
            $curso.categoria,
            $curso.carga_horaria,
            $curso.instrutor,
            $curso.ativo,
            ($relacionadas | length),
            ($relacionadas | map(select((.status // "" | ascii_downcase) == "ativa")) | length),
            ($relacionadas | map(select((.status // "" | ascii_downcase) == "cancelada")) | length),
            ($relacionadas | map(select((.status // "" | ascii_downcase) == "concluida")) | length)
        ] | @csv
    )
' > "$CSV_OUT"; then
    echo "[ERRO] Falha na geração do dataset analítico."
    exit 1
fi

# [ERRO] Verificando se os arquivos foram gerados
for ARQUIVO in "$CSV_CURSOS" "$CSV_MATRICULAS" "$CSV_OUT"; do
    if [ ! -s "$ARQUIVO" ]; then
        echo "[ERRO] Arquivo vazio ou não gerado: $ARQUIVO"
        exit 1
    fi
done

# [FLUXO] Exibindo o resultado da extração
echo "[FLUXO] Extração e transformação concluídas!"

echo "Total de cursos: $(echo "$DADOS_CURSOS" | jq 'length')"
echo "Total de matrículas: $(echo "$DADOS_MATRICULAS" | jq 'length')"

echo "[SUCESSO] Arquivos CSV gerados:"
echo "$CSV_CURSOS"
echo "$CSV_MATRICULAS"
echo "$CSV_OUT"

