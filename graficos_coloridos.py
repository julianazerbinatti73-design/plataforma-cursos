
import sys
import json
import urllib.request
import plotext as plt

API = "http://localhost:3018/api"

def buscar(endpoint):
    with urllib.request.urlopen(API + endpoint) as resposta:
        return json.loads(resposta.read().decode("utf-8"))

try:
    cursos = buscar("/cursos")
    matriculas = buscar("/matriculas")
except Exception:
    print("Erro: não foi possível acessar a API.")
    sys.exit(1)

opcao = sys.argv[1] if len(sys.argv) > 1 else ""

categorias = {}
for curso in cursos:
    categoria = curso["categoria"]
    categorias[categoria] = categorias.get(categoria, 0) + 1

matriculas_por_curso = {}
for matricula in matriculas:
    curso_id = matricula["curso_id"]
    matriculas_por_curso[curso_id] = matriculas_por_curso.get(curso_id, 0) + 1

def mostrar(titulo, nomes, valores):
    if not nomes:
        print("Não existem dados para gerar este gráfico.")
        return

    cores = ["red", "green", "blue", "yellow", "magenta", "cyan"]
    marcadores = [
        plt.marker("full", pixel=cores[i % len(cores)])
        for i in range(len(nomes))
    ]

    fig = plt.figure
    fig.clear()
    fig.plot_size(50, 12)
    fig.theme("clear")

    barras = fig.bar(nomes, valores, marker=marcadores, width=0.45)
    fig.draw(barras)

    fig.title(titulo)
    fig.label("Cursos / Categorias", axis="x")
    fig.label("Quantidade", axis="y")

    maior = max(valores)
    fig.ruler("y").lim(0, max(1, maior))
    fig.ruler("y").ticks(list(range(1, maior + 1)))

    fig.show()

if opcao == "cursos":
    mostrar(
        "CURSOS POR CATEGORIA",
        list(categorias.keys()),
        list(categorias.values())
    )

elif opcao == "matriculas":
    nomes = []
    valores = []

    for curso in cursos:
        nomes.append(curso["nome"])
        valores.append(matriculas_por_curso.get(curso["id"], 0))

    mostrar("MATRICULAS POR CURSO", nomes, valores)

elif opcao == "conjunto":
    mostrar(
        "CURSOS X MATRICULAS",
        ["Cursos", "Matriculas"],
        [len(cursos), len(matriculas)]
    )

else:
    print("Opção de gráfico inválida.")

