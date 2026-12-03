
#!/bin/bash

# [FLUXO] Configurando a API e os arquivos
API="http://localhost:3018/api/v1/dashboard"
PASTA="graficos_termgraph"

# [ERRO] Verificando dependências
for COMANDO in curl jq termgraph; do
    if ! command -v "$COMANDO" >/dev/null 2>&1; then
        echo "[ERRO] Dependência não encontrada: $COMANDO"
        exit 1
    fi
done

# [FLUXO] Criando pasta para os dados
mkdir -p "$PASTA"

# [FLUXO] Consultando o dashboard
echo "[FLUXO] Extraindo dados da API..."

DADOS=$(curl -fsS "$API")

if [ $? -ne 0 ]; then
    echo "[ERRO] Não foi possível acessar a API."
    exit 1
fi

# [TRANSF] Convertendo os dados para o formato Termgraph
criar_arquivo() {
    ARQUIVO="$1"
    CONSULTA="$2"

    echo "$DADOS" | jq -r "$CONSULTA" > "$PASTA/$ARQUIVO"

    if [ ! -s "$PASTA/$ARQUIVO" ]; then
        echo "[ERRO] Sem dados para $ARQUIVO"
        return 1
    fi
}

# [TRANSF] Preparando os sete conjuntos de dados
criar_arquivo "cursos_categoria.dat" \
    '.graficos.cursos_por_categoria[] | "\(.categoria | gsub("[[:space:]]+";"_")) \(.total)"'

criar_arquivo "carga_categoria.dat" \
    '.graficos.carga_horaria_por_categoria[] | "\(.categoria | gsub("[[:space:]]+";"_")) \(.total_horas)"'

criar_arquivo "cursos_status.dat" \
    '.graficos.cursos_por_status[] | "\(.status) \(.total)"'

criar_arquivo "matriculas_status.dat" \
    '.graficos.matriculas_por_status[] | "\(.status) \(.total)"'

criar_arquivo "matriculas_curso.dat" \
    '.graficos.matriculas_por_curso[] | "\(.curso | gsub("[[:space:]]+";"_")) \(.total)"'

criar_arquivo "matriculas_mes.dat" \
    '.graficos.matriculas_por_mes[] | "\(.mes) \(.total)"'

criar_arquivo "matriculas_ativas_curso.dat" \
    '.graficos.status_por_curso[] | "\(.curso | gsub("[[:space:]]+";"_")) \(.ativas)"'

criar_arquivo "matriculas_canceladas_curso.dat" \
    '.graficos.status_por_curso[] | "\(.curso | gsub("[[:space:]]+";"_")) \(.canceladas)"'

criar_arquivo "matriculas_concluidas_curso.dat" \
    '.graficos.status_por_curso[] | "\(.curso | gsub("[[:space:]]+";"_")) \(.concluidas)"'

# [FLUXO] Exibindo os gráficos com Termgraph
exibir_grafico() {
    ARQUIVO="$1"
    TITULO="$2"

    if [ -s "$PASTA/$ARQUIVO" ]; then
        echo ""
        echo "=================================================="
        echo "$TITULO"
        echo "=================================================="

        termgraph "$PASTA/$ARQUIVO" --title "$TITULO" --width 50
    else
        echo "[ERRO] Não existem dados para $TITULO."
    fi
}

exibir_grafico "cursos_categoria.dat" "1. Cursos por categoria"
exibir_grafico "carga_categoria.dat" "2. Carga horária por categoria"
exibir_grafico "cursos_status.dat" "3. Cursos ativos e inativos"
exibir_grafico "matriculas_status.dat" "4. Matrículas por status"
exibir_grafico "matriculas_curso.dat" "5. Matrículas por curso"
exibir_grafico "matriculas_mes.dat" "6. Evolução mensal das matrículas"
exibir_grafico "matriculas_ativas_curso.dat" "7. Matrículas ativas por curso"
exibir_grafico "matriculas_canceladas_curso.dat" "8. Matrículas canceladas por curso"
exibir_grafico "matriculas_concluidas_curso.dat" "9. Matrículas concluídas por curso"

# [SUCESSO] Finalizando a execução
echo ""
echo "[SUCESSO] Gráficos Termgraph finalizados."

