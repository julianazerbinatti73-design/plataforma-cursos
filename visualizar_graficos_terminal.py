
import csv
import os
from collections import Counter, defaultdict
from datetime import datetime

# [FLUXO] Caminhos dos arquivos gerados pelo ETL
ARQUIVO_CURSOS = "cursos.csv"
ARQUIVO_MATRICULAS = "matriculas.csv"


# [FLUXO] Carregando os dados dos arquivos CSV
def carregar_csv(arquivo):
    if not os.path.exists(arquivo):
        print(f"[ERRO] Arquivo não encontrado: {arquivo}")
        return []

    try:
        with open(arquivo, "r", encoding="utf-8-sig", newline="") as arquivo_csv:
            return list(csv.DictReader(arquivo_csv))
    except Exception as erro:
        print(f"[ERRO] Não foi possível ler {arquivo}: {erro}")
        return []


# [TRANSF] Convertendo valores numéricos
def numero(valor):
    try:
        return float(valor or 0)
    except ValueError:
        return 0


# [TRANSF] Padronizando valores booleanos
def situacao_ativa(valor):
    return str(valor).strip().lower() in ["true", "1", "sim", "ativo"]


# [FLUXO] Exibindo gráficos de barras no terminal
def grafico(titulo, dados, unidade=""):
    print("\n" + "=" * 65)
    print(titulo.upper())
    print("=" * 65)

    if not dados:
        print("[ERRO] Não existem dados para este gráfico.")
        return

    maior_valor = max(dados.values())

    for nome, valor in dados.items():
        if maior_valor > 0:
            tamanho = int((valor / maior_valor) * 35)
        else:
            tamanho = 0

        barra = "█" * tamanho
        print(f"{str(nome):30} | {barra} {valor:g}{unidade}")


# [FLUXO] Carregando cursos e matrículas
print("[FLUXO] Carregando os dados do ETL...")

cursos = carregar_csv(ARQUIVO_CURSOS)
matriculas = carregar_csv(ARQUIVO_MATRICULAS)

if not cursos and not matriculas:
    print("[ERRO] Não existem dados para gerar os gráficos.")
    print("[FLUXO] Verifique se a API está funcionando e execute exportar_dataset.sh.")
    exit()

# [TRANSF] Criando índice dos cursos pelo ID
cursos_por_id = {
    str(curso.get("ID", "")).strip(): curso
    for curso in cursos
}

# ==========================================================
# GRÁFICO 1 - CURSOS POR CATEGORIA
# ==========================================================

cursos_categoria = Counter()

for curso in cursos:
    categoria = curso.get("CATEGORIA", "Sem categoria")
    cursos_categoria[categoria] += 1

grafico("1. Cursos por categoria", cursos_categoria, " cursos")


# ==========================================================
# GRÁFICO 2 - CARGA HORÁRIA POR CATEGORIA
# ==========================================================

carga_categoria = defaultdict(float)

for curso in cursos:
    categoria = curso.get("CATEGORIA", "Sem categoria")
    carga = numero(curso.get("CARGA_HORARIA"))
    carga_categoria[categoria] += carga

grafico("2. Carga horária total por categoria", carga_categoria, " horas")


# ==========================================================
# GRÁFICO 3 - CURSOS ATIVOS E INATIVOS
# ==========================================================

situacao_cursos = Counter()

for curso in cursos:
    if situacao_ativa(curso.get("ATIVO", "")):
        situacao_cursos["Ativos"] += 1
    else:
        situacao_cursos["Inativos"] += 1

grafico("3. Cursos ativos e inativos", situacao_cursos, " cursos")


# ==========================================================
# GRÁFICO 4 - MATRÍCULAS POR STATUS
# ==========================================================

matriculas_status = Counter()

for matricula in matriculas:
    status = matricula.get("STATUS", "Sem status").strip().capitalize()
    matriculas_status[status] += 1

grafico("4. Matrículas por status", matriculas_status, " matrículas")


# ==========================================================
# GRÁFICO 5 - MATRÍCULAS POR CURSO
# ==========================================================

matriculas_curso = Counter()

for matricula in matriculas:
    curso_id = str(matricula.get("CURSO_ID", "")).strip()
    curso = cursos_por_id.get(curso_id)

    if curso:
        nome = curso.get("NOME", f"Curso {curso_id}")
    else:
        nome = f"Curso {curso_id or 'não identificado'}"

    matriculas_curso[nome] += 1

grafico("5. Matrículas por curso", matriculas_curso, " matrículas")


# ==========================================================
# GRÁFICO 6 - EVOLUÇÃO MENSAL DAS MATRÍCULAS
# ==========================================================

matriculas_mes = Counter()

for matricula in matriculas:
    data = matricula.get("DATA_MATRICULA", "").strip()

    try:
        data_convertida = datetime.fromisoformat(data.replace("Z", "+00:00"))
        mes = data_convertida.strftime("%m/%Y")
        matriculas_mes[mes] += 1
    except ValueError:
        print(f"[ERRO] Data inválida na matrícula: {data}")

grafico("6. Evolução mensal das matrículas", matriculas_mes, " matrículas")


# ==========================================================
# GRÁFICO 7 - STATUS DAS MATRÍCULAS POR CURSO
# ==========================================================

status_por_curso = defaultdict(Counter)

for matricula in matriculas:
    curso_id = str(matricula.get("CURSO_ID", "")).strip()
    curso = cursos_por_id.get(curso_id)

    if curso:
        nome = curso.get("NOME", f"Curso {curso_id}")
    else:
        nome = f"Curso {curso_id or 'não identificado'}"

    status = matricula.get("STATUS", "Sem status").strip().capitalize()
    status_por_curso[nome][status] += 1

print("\n" + "=" * 65)
print("7. STATUS DAS MATRÍCULAS POR CURSO")
print("=" * 65)

if not status_por_curso:
    print("[ERRO] Não existem matrículas para comparar.")
else:
    for nome, status in status_por_curso.items():
        print(f"\nCurso: {nome}")

        for situacao in ["Ativa", "Cancelada", "Concluida", "Concluída"]:
            quantidade = status.get(situacao, 0)
            print(f"  {situacao:15} | {'█' * quantidade} {quantidade}")

        outros = {
            chave: valor
            for chave, valor in status.items()
            if chave not in ["Ativa", "Cancelada", "Concluida", "Concluída"]
        }

        for situacao, quantidade in outros.items():
            print(f"  {situacao:15} | {'█' * quantidade} {quantidade}")


# [SUCESSO] Finalização da visualização
print("\n" + "=" * 65)
print("[SUCESSO] OS 7 GRÁFICOS FORAM PROCESSADOS!")
print("[FLUXO] Visualização baseada nos arquivos CSV do projeto.")
print("=" * 65)

