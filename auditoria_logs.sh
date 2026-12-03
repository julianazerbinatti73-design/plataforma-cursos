
#!/bin/bash

# [FLUXO] Definindo arquivo de origem e destino
LOG="resultado_execucao.log"
RELATORIO="auditoria_logs.txt"

# [ERRO] Verificando se o arquivo de log existe
if [ ! -f "$LOG" ]; then
    echo "[ERRO] Arquivo de log não encontrado: $LOG"
    exit 1
fi

# [FLUXO] Iniciando auditoria dos registros
echo "[FLUXO] Analisando logs dos testes..."

# [TRANSF] Contabilizando ocorrências HTTP 400
ERROS_400=$(grep -Ec '400' "$LOG" || true)

# [TRANSF] Contabilizando ocorrências HTTP 404
ERROS_404=$(grep -Ec '404' "$LOG" || true)

# [TRANSF] Contabilizando mensagens de erro
ERROS_GERAIS=$(grep -Eic 'erro|falha|reprovado' "$LOG" || true)

# [TRANSF] Contabilizando total de linhas analisadas
TOTAL_LINHAS=$(wc -l < "$LOG")

# [FLUXO] Gerando relatório de auditoria
{
    echo "======================================"
    echo "AUDITORIA - PLATAFORMA DE CURSOS"
    echo "======================================"
    echo "Linhas analisadas: $TOTAL_LINHAS"
    echo "Erros HTTP 400: $ERROS_400"
    echo "Erros HTTP 404: $ERROS_404"
    echo "Mensagens de erro: $ERROS_GERAIS"
    echo ""
    echo "DETALHAMENTO DOS ERROS:"
    grep -Ein '400|404|erro|falha|reprovado' "$LOG" || true
} > "$RELATORIO"

# [ERRO] Verificando geração do relatório
if [ ! -s "$RELATORIO" ]; then
    echo "[ERRO] Falha na geração do relatório."
    exit 1
fi

# [FLUXO] Exibindo relatório no terminal
cat "$RELATORIO"

echo "[FLUXO] Auditoria concluída com sucesso!"

