
#!/bin/bash

# [FLUXO] Definindo arquivo de origem
CSV_IN="dataset_analitico.csv"
LARGURA_MAX=35

echo ""
echo "============================================================"
echo "                 DASHBOARD ANALITICO DE CURSOS"
echo "                       MINI-PIPELINE ETL"
echo "============================================================"

# [ERRO] Verificando existência do dataset
if [[ ! -f "$CSV_IN" ]]; then
    echo "[ERRO] Dataset não encontrado."
    exit 1
fi

# [ERRO] Verificando existência de registros
if [[ $(wc -l < "$CSV_IN") -le 1 ]]; then
    echo "[ERRO] Não existem cursos para análise."
    exit 1
fi

# [TRANSF] Inicializando estruturas de contagem
declare -A CONTAGEM
declare -a CATEGORIAS
TOTAL=0

# [TRANSF] Lendo CSV e agrupando cursos por categoria
while IFS=, read -r id nome descricao carga categoria instrutor ativo; do
    id="${id//\"/}"
    categoria="${categoria//\"/}"
    categoria="${categoria//$'\r'/}"

    # [TRANSF] Ignorando cabeçalho
    [[ "$id" == "ID" ]] && continue

    if [[ -z "${CONTAGEM[$categoria]+existe}" ]]; then
        CATEGORIAS+=("$categoria")
        CONTAGEM["$categoria"]=0
    fi

    ((CONTAGEM["$categoria"]++))
    ((TOTAL++))
done < "$CSV_IN"

# [ERRO] Validando registros encontrados
if [[ $TOTAL -eq 0 ]]; then
    echo "[ERRO] Nenhum registro válido encontrado."
    exit 1
fi

# [TRANSF] Identificando maior quantidade
MAIOR=0

for categoria in "${CATEGORIAS[@]}"; do
    if (( CONTAGEM["$categoria"] > MAIOR )); then
        MAIOR=${CONTAGEM["$categoria"]}
    fi
done

# [FLUXO] Exibindo indicadores gerais
echo ""
echo "INDICADORES GERAIS"
echo "------------------------------------------------------------"
printf "Total de cursos:       %d\n" "$TOTAL"
printf "Categorias analisadas: %d\n" "${#CATEGORIAS[@]}"

# [TRANSF] Construindo gráfico de barras
echo ""
echo "DISTRIBUICAO DE CURSOS POR CATEGORIA"
echo "------------------------------------------------------------"

for categoria in "${CATEGORIAS[@]}"; do
    quantidade=${CONTAGEM["$categoria"]}
    tamanho=$((quantidade * LARGURA_MAX / MAIOR))

    if (( tamanho < 1 )); then
        tamanho=1
    fi

    printf -v BARRA '%*s' "$tamanho" ''
    BARRA="${BARRA// /#}"

    printf "%-20s | %-35s | %d curso(s)\n" "$categoria" "$BARRA" "$quantidade"
done

# [FLUXO] Identificando origem dos dados
echo "------------------------------------------------------------"
echo "Fonte dos dados: $CSV_IN"
echo "Escala: quantidade de cursos por categoria"
echo "============================================================"

# [SUCESSO] Finalizando análise
echo "[SUCESSO] Gráfico gerado com sucesso."

