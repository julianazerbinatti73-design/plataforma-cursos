
# [FLUXO] Importando as bibliotecas
import requests
import matplotlib.pyplot as plt
import os
import sys

# [FLUXO] Configurando a API
API = "http://localhost:3018/api/v1/dashboard"

# [FLUXO] Consultando os dados
print("[FLUXO] Buscando dados da Plataforma de Cursos...")

try:
    resposta = requests.get(API, timeout=10)
    resposta.raise_for_status()
    dados = resposta.json()

except requests.RequestException as erro:
    print(f"[ERRO] Não foi possível acessar a API: {erro}")
    sys.exit(1)

# [TRANSF] Organizando os gráficos
graficos = dados["graficos"]

configuracoes = [
    {
        "titulo": "CURSOS POR CATEGORIA",
        "chave": "cursos_por_categoria",
        "nome": "categoria",
        "valor": "total"
    },
    {
        "titulo": "CARGA HORÁRIA POR CATEGORIA",
        "chave": "carga_horaria_por_categoria",
        "nome": "categoria",
        "valor": "total_horas"
    },
    {
        "titulo": "CURSOS POR STATUS",
        "chave": "cursos_por_status",
        "nome": "status",
        "valor": "total"
    },
    {
        "titulo": "MATRÍCULAS POR STATUS",
        "chave": "matriculas_por_status",
        "nome": "status",
        "valor": "total"
    },
    {
        "titulo": "MATRÍCULAS POR CURSO",
        "chave": "matriculas_por_curso",
        "nome": "curso",
        "valor": "total"
    },
    {
        "titulo": "EVOLUÇÃO MENSAL DAS MATRÍCULAS",
        "chave": "matriculas_por_mes",
        "nome": "mes",
        "valor": "total"
    }
]

# [FLUXO] Criando a pasta de imagens
os.makedirs("graficos", exist_ok=True)

# [TRANSF] Gerando cada gráfico
for configuracao in configuracoes:
    registros = graficos.get(configuracao["chave"], [])

    if not registros:
        print(
            f"[ERRO] {configuracao['titulo']}: "
            "não existem dados para visualizar."
        )
        continue

    nomes = [
        str(item[configuracao["nome"]])
        for item in registros
    ]

    valores = [
        float(item[configuracao["valor"]])
        for item in registros
    ]

    # [TRANSF] Montando o gráfico de barras
    altura = max(4, len(nomes) * 0.7)

    fig, ax = plt.subplots(figsize=(11, altura))

    barras = ax.barh(nomes, valores)

    ax.set_title(
        configuracao["titulo"],
        fontsize=15,
        fontweight="bold",
        pad=18
    )

    ax.set_xlabel("Quantidade / Valor")
    ax.invert_yaxis()
    ax.grid(axis="x", linestyle="--", alpha=0.3)
    ax.set_axisbelow(True)

    # [TRANSF] Exibindo os valores nas barras
    maior = max(valores, default=0)

    for barra, valor in zip(barras, valores):
        ax.text(
            valor + (maior * 0.02 if maior else 0.05),
            barra.get_y() + barra.get_height() / 2,
            f"{valor:g}",
            va="center",
            fontsize=10
        )

    plt.tight_layout()

    # [FLUXO] Salvando a imagem
    nome_arquivo = (
        configuracao["chave"] + ".png"
    )

    caminho = os.path.join("graficos", nome_arquivo)

    plt.savefig(caminho, dpi=150, bbox_inches="tight")

    print(f"[SUCESSO] Gráfico salvo: {caminho}")

    # [FLUXO] Exibindo no terminal
    plt.show()
    plt.close(fig)

# [SUCESSO] Finalizando o processo
print("[SUCESSO] Visualização finalizada.")

