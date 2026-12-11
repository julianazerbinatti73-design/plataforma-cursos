
const readline = require("readline/promises");
const { stdin, stdout } = require("process");
const { spawnSync } = require("child_process");

const rl = readline.createInterface({ input: stdin, output: stdout });
const API = "http://localhost:3018/api";

async function requisicao(endpoint, metodo = "GET", dados = null) {
    try {
        const resposta = await fetch(API + endpoint, {
            method: metodo,
            headers: { "Content-Type": "application/json" },
            body: dados ? JSON.stringify(dados) : undefined
        });

        const resultado = await resposta.json();
        console.log("\n", JSON.stringify(resultado, null, 2));
    } catch (erro) {
        console.log("\nErro ao conectar com a API.");
    }
}

async function cadastrarCurso() {
    console.log("\n--- CADASTRO DE CURSO ---");

    const nome = await rl.question("Nome: ");
    const descricao = await rl.question("Descrição: ");
    const carga_horaria = Number(await rl.question("Carga horária: "));
    const categoria = await rl.question("Categoria: ");
    const instrutor = await rl.question("Instrutor: ");

    await requisicao("/cursos", "POST", {
        nome, descricao, carga_horaria, categoria, instrutor
    });
}

async function listarCursos() {
    await requisicao("/cursos");
}

async function listarMatriculas() {
    await requisicao("/matriculas");
}

async function cadastrarMatricula() {
    console.log("\n--- CADASTRO DE MATRÍCULA ---");

    await listarCursos();

    const aluno = await rl.question("\nNome do aluno: ");
    const email = await rl.question("E-mail: ");
    const curso_id = Number(await rl.question("ID do curso: "));

    await requisicao("/matriculas", "POST", {
        aluno, email, curso_id
    });
}

async function excluirMatricula() {
    console.log("\n--- EXCLUIR MATRÍCULA ---");

    try {
        const resposta = await fetch(API + "/matriculas");
        const matriculas = await resposta.json();

        if (!resposta.ok || matriculas.length === 0) {
            console.log("Não existem matrículas para excluir.");
            return;
        }

        matriculas.forEach(matricula => {
            console.log(`ID: ${matricula.id} | Aluno: ${matricula.aluno} | Curso ID: ${matricula.curso_id}`);
        });

        const id = Number(await rl.question("\nID da matrícula: "));
        const selecionada = matriculas.find(item => item.id === id);

        if (!selecionada) {
            console.log("Matrícula não encontrada.");
            return;
        }

        const confirmar = await rl.question(`Excluir matrícula de ${selecionada.aluno}? (s/n): `);

        if (confirmar.toLowerCase() !== "s") {
            console.log("Exclusão cancelada.");
            return;
        }

        await requisicao(`/matriculas/${id}`, "DELETE");

    } catch (erro) {
        console.log("Erro ao excluir matrícula.");
    }
}

async function excluirCurso() {
    console.log("\n--- EXCLUIR CURSO ---");

    try {
        const resposta = await fetch(API + "/cursos");
        const cursos = await resposta.json();

        if (!resposta.ok || cursos.length === 0) {
            console.log("Não existem cursos para excluir.");
            return;
        }

        cursos.forEach(curso => {
            console.log(`ID: ${curso.id} | Curso: ${curso.nome}`);
        });

        const id = Number(await rl.question("\nID do curso: "));
        const selecionado = cursos.find(item => item.id === id);

        if (!selecionado) {
            console.log("Curso não encontrado.");
            return;
        }

        const confirmar = await rl.question(`Excluir o curso ${selecionado.nome}? (s/n): `);

        if (confirmar.toLowerCase() !== "s") {
            console.log("Exclusão cancelada.");
            return;
        }

        await requisicao(`/cursos/${id}`, "DELETE");

    } catch (erro) {
        console.log("Erro ao excluir curso.");
    }
}

function gerarGrafico(tipo) {
    console.log("\nGerando gráfico...\n");

    const resultado = spawnSync(
        "python3",
        ["graficos_coloridos.py", tipo],
        { stdio: "inherit" }
    );

    if (resultado.error) {
        console.log("Erro ao executar o gráfico:", resultado.error.message);
    }
}

async function menu() {
    let opcao;

    do {
        console.log(`
========================================
          PLATAFORMA DE CURSOS
========================================
1 - Cadastrar curso
2 - Cadastrar matrícula
3 - Listar cursos
4 - Listar matrículas
----------------------------------------
5 - Gráfico de cursos
6 - Gráfico de matrículas
7 - Gráfico conjunto
----------------------------------------
8 - Excluir matrícula
9 - Excluir curso
----------------------------------------
0 - Sair
========================================
`);

        opcao = await rl.question("Escolha uma opção: ");

        switch (opcao) {
            case "1":
                await cadastrarCurso();
                break;
            case "2":
                await cadastrarMatricula();
                break;
            case "3":
                await listarCursos();
                break;
            case "4":
                await listarMatriculas();
                break;
            case "5":
                gerarGrafico("cursos");
                break;
            case "6":
                gerarGrafico("matriculas");
                break;
            case "7":
                gerarGrafico("conjunto");
                break;
            case "8":
                await excluirMatricula();
                break;
            case "9":
                await excluirCurso();
                break;
            case "0":
                console.log("\nMenu encerrado.");
                break;
            default:
                console.log("\nOpção inválida.");
        }

        if (opcao !== "0") {
            await rl.question("\nPressione ENTER para continuar...");
        }

    } while (opcao !== "0");

    rl.close();
}

menu();

