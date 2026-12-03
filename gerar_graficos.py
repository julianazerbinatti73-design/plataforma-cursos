
import csv
import matplotlib.pyplot as plt

from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

# [FLUXO] Definindo diretório de armazenamento dos gráficos
PASTA = Path("graficos")

# [FLUXO] Criando diretório caso não exista
PASTA.mkdir(exist_ok=True)

# [FLUXO] Definindo arquivos CSV utilizados
ARQUIVOS = [
    "cursos.csv",
    "matriculas.csv",
    "dataset_analitico.csv"
]

# [ERRO] Verificando existência dos arquivos
for ARQUIVO in ARQUIVOS:
    if not Path(ARQUIVO).exists():
        print(f"[ERRO] Arquivo não encontrado: {ARQUIVO}")
        raise SystemExit(1)

# [FLUXO] Criando função para leitura dos CSV
def ler_csv(NOME):
    try:
        with open(NOME, encoding="utf-8-sig", newline="") as ARQUIVO:
            return list(csv.DictReader(ARQUIVO))
    except Exception as ERRO:
        print(f"[ERRO] Falha na leitura de {NOME}: {ERRO}")
        raise SystemExit(1)

# [TRANSF] Carregando os dados dos arquivos
CURSOS = ler_csv("cursos.csv")
MATRICULAS = ler_csv("matriculas.csv")
DATASET = ler_csv("dataset_analitico.csv")

# [FLUXO] Criando função para salvar gráficos
def salvar_grafico(TITULO, NOME, ROTULOS, VALORES, TIPO="bar", EIXO="Quantidade"):

    # [FLUXO] Configurando tamanho do gráfico
    plt.figure(figsize=(10, 6))

    # [ERRO] Verificando disponibilidade de dados
    if not VALORES or sum(VALORES) == 0:
        plt.text(
            0.5, 0.5,
            "Sem dados disponíveis",
            ha="center",
            va="center"
        )
        plt.axis("off")

    # [TRANSF] Criando gráfico de pizza
    elif TIPO == "pie":
        plt.pie(
            VALORES,
            labels=ROTULOS,
            autopct="%1.1f%%",
            startangle=90
        )
        plt.axis("equal")

    # [TRANSF] Criando gráfico de barras horizontais
    elif TIPO == "horizontal":
        PARES = sorted(
            zip(ROTULOS, VALORES),
            key=lambda ITEM: ITEM[1]
        )

        ROTULOS_ORDENADOS, VALORES_ORDENADOS = zip(*PARES)

        BARRAS = plt.barh(
            ROTULOS_ORDENADOS,
            VALORES_ORDENADOS
        )

        plt.bar_label(BARRAS, padding=3)
        plt.xlabel(EIXO)

    # [TRANSF] Criando gráfico de barras
    elif TIPO == "bar":
        BARRAS = plt.bar(ROTULOS, VALORES)

        plt.bar_label(BARRAS, padding=3)
        plt.xticks(rotation=25, ha="right")
        plt.ylabel(EIXO)
        plt.grid(axis="y", alpha=0.25)

    # [TRANSF] Criando gráfico de linhas
    elif TIPO == "line":
        plt.plot(
            ROTULOS,
            VALORES,
            marker="o"
        )

        plt.xticks(rotation=25, ha="right")
        plt.ylabel(EIXO)
        plt.grid(alpha=0.25)

    # [FLUXO] Configurando título e salvando imagem
    plt.title(TITULO)
    plt.tight_layout()
    plt.savefig(PASTA / NOME, dpi=160)
    plt.close()

    print(f"[FLUXO] Gráfico gerado: {NOME}")


# ==================================================
# [TRANSF] GRÁFICO 1 - CURSOS POR CATEGORIA
# ==================================================

CATEGORIAS = Counter(
    CURSO.get("CATEGORIA") or "Sem categoria"
    for CURSO in CURSOS
)

salvar_grafico(
    "Quantidade de Cursos por Categoria",
    "01_cursos_por_categoria.png",
    list(CATEGORIAS.keys()),
    list(CATEGORIAS.values())
)


# ==================================================
# [TRANSF] GRÁFICO 2 - CARGA HORÁRIA POR CATEGORIA
# ==================================================

CARGAS = defaultdict(int)

for CURSO in CURSOS:
    CATEGORIA = CURSO.get("CATEGORIA") or "Sem categoria"

    try:
        CARGAS[CATEGORIA] += int(
            CURSO.get("CARGA_HORARIA") or 0
        )
    except ValueError:
        print("[ERRO] Carga horária inválida.")

salvar_grafico(
    "Carga Horária por Categoria",
    "02_carga_horaria_por_categoria.png",
    list(CARGAS.keys()),
    list(CARGAS.values()),
    EIXO="Horas"
)


# ==================================================
# [TRANSF] GRÁFICO 3 - SITUAÇÃO DOS CURSOS
# ==================================================

SITUACAO = Counter(
    "Ativo" if CURSO.get("ATIVO", "").lower() == "true"
    else "Inativo"
    for CURSO in CURSOS
)

salvar_grafico(
    "Situação dos Cursos",
    "03_situacao_dos_cursos.png",
    list(SITUACAO.keys()),
    list(SITUACAO.values()),
    "pie"
)


# ==================================================
# [TRANSF] GRÁFICO 4 - MATRÍCULAS POR STATUS
# ==================================================

STATUS = Counter(
    (MATRICULA.get("STATUS") or "Sem status").capitalize()
    for MATRICULA in MATRICULAS
)

salvar_grafico(
    "Matrículas por Status",
    "04_matriculas_por_status.png",
    list(STATUS.keys()),
    list(STATUS.values()),
    "pie"
)


# ==================================================
# [TRANSF] GRÁFICO 5 - MATRÍCULAS POR CURSO
# ==================================================

NOMES = {
    CURSO.get("ID"): CURSO.get("NOME") or "Curso"
    for CURSO in CURSOS
}

MATRICULAS_CURSO = Counter(
    NOMES.get(
        MATRICULA.get("CURSO_ID"),
        "Curso desconhecido"
    )
    for MATRICULA in MATRICULAS
)

salvar_grafico(
    "Quantidade de Matrículas por Curso",
    "05_matriculas_por_curso.png",
    list(MATRICULAS_CURSO.keys()),
    list(MATRICULAS_CURSO.values()),
    "horizontal"
)


# ==================================================
# [TRANSF] GRÁFICO 6 - EVOLUÇÃO MENSAL
# ==================================================

POR_MES = Counter()

for MATRICULA in MATRICULAS:
    DATA = (MATRICULA.get("DATA_MATRICULA") or "")[:7]

    # [ERRO] Validando formato da data
    try:
        datetime.strptime(DATA, "%Y-%m")
        POR_MES[DATA] += 1

    except ValueError:
        if DATA:
            print(f"[ERRO] Data inválida: {DATA}")

MESES = sorted(POR_MES.keys())

salvar_grafico(
    "Evolução Mensal das Matrículas",
    "06_evolucao_mensal_matriculas.png",
    MESES,
    [POR_MES[MES] for MES in MESES],
    "line"
)


# ==================================================
# [TRANSF] GRÁFICO 7 - STATUS POR CURSO
# ==================================================

NOMES_CURSOS = [
    DADOS.get("NOME") or "Curso"
    for DADOS in DATASET
]

ATIVAS = [
    int(DADOS.get("MATRICULAS_ATIVAS") or 0)
    for DADOS in DATASET
]

CANCELADAS = [
    int(DADOS.get("MATRICULAS_CANCELADAS") or 0)
    for DADOS in DATASET
]

CONCLUIDAS = [
    int(DADOS.get("MATRICULAS_CONCLUIDAS") or 0)
    for DADOS in DATASET
]

# [FLUXO] Configurando gráfico comparativo
plt.figure(figsize=(11, 6))

# [ERRO] Verificando disponibilidade de registros
if DATASET:

    POSICOES = list(range(len(DATASET)))
    LARGURA = 0.25

    # [TRANSF] Comparando status das matrículas
    plt.bar(
        [P - LARGURA for P in POSICOES],
        ATIVAS,
        LARGURA,
        label="Ativas"
    )

    plt.bar(
        POSICOES,
        CANCELADAS,
        LARGURA,
        label="Canceladas"
    )

    plt.bar(
        [P + LARGURA for P in POSICOES],
        CONCLUIDAS,
        LARGURA,
        label="Concluídas"
    )

    plt.xticks(
        POSICOES,
        NOMES_CURSOS,
        rotation=25,
        ha="right"
    )

    plt.ylabel("Quantidade")
    plt.legend()
    plt.grid(axis="y", alpha=0.25)

else:
    plt.text(
        0.5, 0.5,
        "Sem dados disponíveis",
        ha="center",
        va="center"
    )
    plt.axis("off")

# [FLUXO] Salvando gráfico comparativo
plt.title("Status das Matrículas por Curso")
plt.tight_layout()
plt.savefig(
    PASTA / "07_status_matriculas_por_curso.png",
    dpi=160
)
plt.close()

print("[FLUXO] Gráfico 7 gerado!")


# ==================================================
# [TRANSF] GERANDO INDICADORES GERAIS
# ==================================================

TOTAL_CURSOS = len(CURSOS)
TOTAL_MATRICULAS = len(MATRICULAS)

CARGA_TOTAL = sum(
    int(CURSO.get("CARGA_HORARIA") or 0)
    for CURSO in CURSOS
)

# [FLUXO] Salvando resumo analítico
with open(
    PASTA / "indicadores_gerais.txt",
    "w",
    encoding="utf-8"
) as ARQUIVO:

    ARQUIVO.write(f"Total de cursos: {TOTAL_CURSOS}\n")
    ARQUIVO.write(f"Total de matrículas: {TOTAL_MATRICULAS}\n")
    ARQUIVO.write(f"Carga horária total: {CARGA_TOTAL} horas\n")

# [FLUXO] Finalizando geração dos gráficos
print("[FLUXO] Todos os gráficos foram gerados!")

