#!/bin/bash

# [FLUXO] Definindo origem e destino dos dados
API_URL="http://localhost:3018/api/cursos"
CSV_OUT="dataset_analitico.csv"

echo "[FLUXO] Extraindo dados brutos da API..."

# [FLUXO] Consultando a API
DADOS_JSON=$(curl -sS --fail "$API_URL")
STATUS=$?

# [ERRO] Verificando falha na comunicação
if [ $STATUS -ne 0 ] || [ -z "$DADOS_JSON" ]; then
    echo "[ERRO] Falha na extração: API offline ou inacessível."
    exit 1
fi

# [ERRO] Verificando se o JSON é válido
if ! echo "$DADOS_JSON" | jq empty 2>/dev/null; then
    echo "[ERRO] Resposta da API não contém JSON válido."
    exit 1
fi

# [ERRO] Verificando se existem registros
if [ "$(echo "$DADOS_JSON" | jq 'length')" -eq 0 ]; then
    echo "[ERRO] Falha na extração: API sem cursos cadastrados."
    exit 1
fi

# [TRANSF] Convertendo JSON para CSV
echo "[TRANSF] Transformando JSON em CSV..."

echo "$DADOS_JSON" | jq -r '
(["ID","NOME","DESCRICAO","CARGA_HORARIA","CATEGORIA","INSTRUTOR","ATIVO"] | @csv),
(.[] | [.id, .nome, .descricao, .carga_horaria, .categoria, .instrutor, .ativo] | @csv)
' > "$CSV_OUT"

# [ERRO] Verificando se a transformação foi concluída
if [ $? -ne 0 ]; then
    echo "[ERRO] Falha na transformação dos dados."
    exit 1
fi

# [SUCESSO] Exibindo o dataset gerado
echo "[SUCESSO] Dataset gerado em $CSV_OUT:"
cat "$CSV_OUT"
