
#!/bin/bash

# [FLUXO] Configurando a API
API="http://localhost:3018/api/v1/dashboard"

# [ERRO] Verificando dependências
if ! command -v curl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
    echo "[ERRO] Instale curl e jq antes de executar."
    exit 1
fi

# [FLUXO] Consultando os dados do dashboard
echo "[FLUXO] Buscando dados da API..."

DADOS=$(curl -fsS "$API")

if [ $? -ne 0 ]; then
    echo "[ERRO] Não foi possível acessar o dashboard."
    exit 1
fi

# [TRANSF] Criando gráfico de barras no próprio Bash
gerar_grafico() {
    TITULO="$1"
    CONSULTA="$2"

    echo ""
    echo "=================================================="
    echo "$TITULO"
    echo "=================================================="

    mapfile -t LINHAS < <(echo "$DADOS" | jq -r "$CONSULTA")

    if [ ${#LINHAS[@]} -eq 0 ]; then
        echo "[ERRO] Não existem dados para este gráfico."
        return
    fi

    MAIOR=0

    for LINHA in "${LINHAS[@]}"; do
        IFS=$'\t' read -r NOME VALOR <<< "$LINHA"

        if [ "$VALOR" -gt "$MAIOR" ]; then
            MAIOR=$VALOR
        fi
    done

    for LINHA in "${LINHAS[@]}"; do
        IFS=$'\t' read -r NOME VALOR <<< "$LINHA"

        if [ "$MAIOR" -gt 0 ]; then
            TAMANHO=$((VALOR * 35 / MAIOR))
        else
            TAMANHO=0
        fi

        BARRA=$(printf '%*s' "$TAMANHO" '' | tr ' ' '#')

        printf "%-25s | %-35s %s\n" "$NOME" "$BARRA" "$VALOR"
    done
}

# [FLUXO] Gerando as visualizações
gerar_grafico \
    "1. CURSOS POR CATEGORIA" \
    '.graficos.cursos_por_categoria[] | [.categoria, .total] | @tsv'

gerar_grafico \
    "2. CARGA HORÁRIA POR CATEGORIA" \
    '.graficos.carga_horaria_por_categoria[] | [.categoria, .total_horas] | @tsv'

gerar_grafico \
    "3. CURSOS ATIVOS E INATIVOS" \
    '.graficos.cursos_por_status[] | [.status, .total] | @tsv'

gerar_grafico \
    "4. MATRÍCULAS POR STATUS" \
    '.graficos.matriculas_por_status[] | [.status, .total] | @tsv'

gerar_grafico \
    "5. MATRÍCULAS POR CURSO" \
    '.graficos.matriculas_por_curso[] | [.curso, .total] | @tsv'

gerar_grafico \
    "6. EVOLUÇÃO MENSAL DAS MATRÍCULAS" \
    '.graficos.matriculas_por_mes[] | [.mes, .total] | @tsv'

gerar_grafico \
    "7. MATRÍCULAS ATIVAS POR CURSO" \
    '.graficos.status_por_curso[] | [.curso, .ativas] | @tsv'

gerar_grafico \
    "8. MATRÍCULAS CANCELADAS POR CURSO" \
    '.graficos.status_por_curso[] | [.curso, .canceladas] | @tsv'

gerar_grafico \
    "9. MATRÍCULAS CONCLUÍDAS POR CURSO" \
    '.graficos.status_por_curso[] | [.curso, .concluidas] | @tsv'

# [SUCESSO] Finalizando a execução
echo ""
echo "[SUCESSO] Gráficos em Bash finalizados."

