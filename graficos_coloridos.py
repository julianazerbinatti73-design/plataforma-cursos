
# [FLUXO] Importando bibliotecas
import requests
import sys

from rich.console import Console
from rich.panel import Panel
from rich.table import Table
from rich.text import Text
from rich import box

console = Console()

# [FLUXO] Consultando a API
API = "http://localhost:3018/api/v1/dashboard"

console.print("\n[bold cyan]PLATAFORMA DE CURSOS[/bold cyan]")
console.print("[dim]DASHBOARD ANALÍTICO - ETL[/dim]\n")

try:
    resposta = requests.get(API, timeout=10)
    resposta.raise_for_status()
    dados = resposta.json()

except requests.RequestException as erro:
    console.print(f"[bold red][ERRO][/bold red] {erro}")
    sys.exit(1)

# [TRANSF] Extraindo os dados
totais = dados["totais"]
graficos = dados["graficos"]

# [FLUXO] Exibindo indicadores
indicadores = Table(
    title="RESUMO GERAL",
    box=box.ROUNDED,
    expand=True
)

indicadores.add_column("INDICADOR", style="cyan")
indicadores.add_column("QUANTIDADE", justify="center", style="bold green")

indicadores.add_row("Cursos cadastrados", str(totais["cursos"]))
indicadores.add_row("Matrículas realizadas", str(totais["matriculas"]))

console.print(indicadores)

# [TRANSF] Criando gráficos horizontais coloridos
def grafico_barras(titulo, registros, campo_nome, campo_valor, cor="cyan"):
    console.print()

    if not registros:
        console.print(
            Panel(
                "[yellow]Nenhum registro disponível para este gráfico.[/yellow]",
                title=f"[bold]{titulo}[/bold]",
                border_style="yellow"
            )
        )
        return

    maior = max(float(item[campo_valor]) for item in registros)

    tabela = Table(
        title=f"[bold white]{titulo}[/bold white]",
        box=box.ROUNDED,
        expand=True,
        border_style=cor
    )

    tabela.add_column("CATEGORIA", style="white", ratio=2)
    tabela.add_column("GRÁFICO", ratio=5)
    tabela.add_column("VALOR", justify="right", style="bold white")

    for item in registros:
        nome = str(item[campo_nome])
        valor = float(item[campo_valor])

        tamanho = int(valor / maior * 30) if maior > 0 else 0

        barra = Text("█" * tamanho, style=f"bold {cor}")

        tabela.add_row(
            nome,
            barra,
            f"{valor:g}"
        )

    console.print(tabela)

# [FLUXO] Gerando os gráficos
grafico_barras(
    "01 - CURSOS POR CATEGORIA",
    graficos["cursos_por_categoria"],
    "categoria",
    "total",
    "cyan"
)

grafico_barras(
    "02 - CARGA HORÁRIA POR CATEGORIA",
    graficos["carga_horaria_por_categoria"],
    "categoria",
    "total_horas",
    "magenta"
)

grafico_barras(
    "03 - CURSOS POR STATUS",
    graficos["cursos_por_status"],
    "status",
    "total",
    "green"
)

grafico_barras(
    "04 - MATRÍCULAS POR STATUS",
    graficos["matriculas_por_status"],
    "status",
    "total",
    "yellow"
)

grafico_barras(
    "05 - MATRÍCULAS POR CURSO",
    graficos["matriculas_por_curso"],
    "curso",
    "total",
    "blue"
)

grafico_barras(
    "06 - EVOLUÇÃO MENSAL DAS MATRÍCULAS",
    graficos["matriculas_por_mes"],
    "mes",
    "total",
    "bright_cyan"
)

# [TRANSF] Exibindo status das matrículas por curso
grafico_barras(
    "07 - MATRÍCULAS ATIVAS POR CURSO",
    graficos["status_por_curso"],
    "curso",
    "ativas",
    "green"
)

grafico_barras(
    "08 - MATRÍCULAS CANCELADAS POR CURSO",
    graficos["status_por_curso"],
    "curso",
    "canceladas",
    "red"
)

grafico_barras(
    "09 - MATRÍCULAS CONCLUÍDAS POR CURSO",
    graficos["status_por_curso"],
    "curso",
    "concluidas",
    "magenta"
)

# [SUCESSO] Finalizando
console.print(
    Panel(
        "[bold green]VISUALIZAÇÃO FINALIZADA COM SUCESSO[/bold green]",
        border_style="green"
    )
)

