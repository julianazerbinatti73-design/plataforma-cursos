
#!/bin/bash

# [FLUXO] Iniciando o pipeline ETL
echo "======================================"
echo "PIPELINE ETL - PLATAFORMA DE CURSOS"
echo "======================================"

# [ERRO] Verificando se a API está acessível
if ! curl -sS --fail http://localhost:3018/api/cursos >/dev/null; then
    echo "[ERRO] API indisponível. Inicie o servidor primeiro."
    exit 1
fi

# [FLUXO] Executando extração e transformação
echo "[FLUXO] Iniciando exportação dos dados..."
./exportar_dataset.sh

# [TRANSF] Executando auditoria dos logs
echo "[TRANSF] Iniciando auditoria..."
./auditoria_logs.sh

# [ERRO] Verificando biblioteca de gráficos
if ! python3 -c "import matplotlib" >/dev/null 2>&1; then
    echo "[ERRO] Matplotlib não está instalado."
    exit 1
fi

# [TRANSF] Gerando gráficos analíticos
echo "[TRANSF] Gerando gráficos..."
python3 gerar_graficos.py

# [FLUXO] Finalizando pipeline
echo "======================================"
echo "[FLUXO] PIPELINE FINALIZADO!"
echo "======================================"

