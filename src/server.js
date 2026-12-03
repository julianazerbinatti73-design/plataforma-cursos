
// [FLUXO] Recebendo dados da API
const express = require("express");

const cursosRoutes = require("./routes/cursosRoutes");
const matriculasRoutes = require("./routes/matriculasRoutes");
const dashboardRoutes = require("./routes/dashboardRoutes");

const app = express();

const PORT = 3018;

app.use(express.json());

app.get("/", (req, res) => {
    res.status(200).json({
        mensagem: "API Plataforma de Cursos funcionando.",
        versao: "1.0.0"
    });
});

// [FLUXO] Disponibilizando as rotas da aplicação
app.use("/api/cursos", cursosRoutes);
app.use("/api/matriculas", matriculasRoutes);
app.use("/api/v1/dashboard", dashboardRoutes);

// [ERRO] Tratando endpoints inexistentes
app.use((req, res) => {
    res.status(404).json({
        erro: "Endpoint nao encontrado."
    });
});

// [FLUXO] Iniciando o servidor
app.listen(PORT, "0.0.0.0", () => {
    console.log(`[FLUXO] Servidor rodando na porta ${PORT}`);
});

