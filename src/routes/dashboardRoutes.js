
// [FLUXO] Recebendo os dados armazenados pela API
const express = require("express");
const cursos = require("../data/cursos");
const matriculas = require("../data/matriculas");

const router = express.Router();

// [TRANSF] Organizando os dados para o dashboard
router.get("/", (req, res) => {
    try {
        const cursosPorCategoria = {};
        const cargaPorCategoria = {};
        const cursosPorStatus = {
            Ativos: 0,
            Inativos: 0
        };

        const matriculasPorStatus = {
            Ativas: 0,
            Canceladas: 0,
            Concluidas: 0
        };

        const matriculasPorCurso = {};
        const matriculasPorMes = {};
        const statusPorCurso = {};

        // [TRANSF] Analisando os cursos
        cursos.forEach(curso => {
            const categoria = curso.categoria || "Sem categoria";
            const nomeCurso = curso.nome || `Curso ${curso.id}`;

            cursosPorCategoria[categoria] =
                (cursosPorCategoria[categoria] || 0) + 1;

            cargaPorCategoria[categoria] =
                (cargaPorCategoria[categoria] || 0) +
                Number(curso.carga_horaria || 0);

            if (curso.ativo === true) {
                cursosPorStatus.Ativos++;
            } else {
                cursosPorStatus.Inativos++;
            }

            matriculasPorCurso[nomeCurso] = 0;

            statusPorCurso[nomeCurso] = {
                ativas: 0,
                canceladas: 0,
                concluidas: 0
            };
        });

        // [TRANSF] Analisando as matrículas
        matriculas.forEach(matricula => {
            const curso = cursos.find(
                item => item.id === Number(matricula.curso_id)
            );

            const nomeCurso = curso
                ? curso.nome
                : `Curso ${matricula.curso_id}`;

            const status = String(matricula.status || "")
                .toLowerCase();

            matriculasPorCurso[nomeCurso] =
                (matriculasPorCurso[nomeCurso] || 0) + 1;

            if (status === "ativa") {
                matriculasPorStatus.Ativas++;
                statusPorCurso[nomeCurso] ??= {
                    ativas: 0,
                    canceladas: 0,
                    concluidas: 0
                };
                statusPorCurso[nomeCurso].ativas++;
            } else if (status === "cancelada") {
                matriculasPorStatus.Canceladas++;
                statusPorCurso[nomeCurso] ??= {
                    ativas: 0,
                    canceladas: 0,
                    concluidas: 0
                };
                statusPorCurso[nomeCurso].canceladas++;
            } else if (status === "concluida") {
                matriculasPorStatus.Concluidas++;
                statusPorCurso[nomeCurso] ??= {
                    ativas: 0,
                    canceladas: 0,
                    concluidas: 0
                };
                statusPorCurso[nomeCurso].concluidas++;
            }

            // [TRANSF] Agrupando matrículas por mês
            const data = new Date(matricula.data_matricula);

            if (!Number.isNaN(data.getTime())) {
                const mes = data.toISOString().slice(0, 7);

                matriculasPorMes[mes] =
                    (matriculasPorMes[mes] || 0) + 1;
            }
        });

        // [TRANSF] Preparando os dados para o dashboard
        const dashboard = {
            gerado_em: new Date().toISOString(),

            totais: {
                cursos: cursos.length,
                matriculas: matriculas.length
            },

            graficos: {
                cursos_por_categoria: Object.entries(cursosPorCategoria)
                    .map(([categoria, total]) => ({
                        categoria,
                        total
                    })),

                carga_horaria_por_categoria: Object.entries(cargaPorCategoria)
                    .map(([categoria, total_horas]) => ({
                        categoria,
                        total_horas
                    })),

                cursos_por_status: Object.entries(cursosPorStatus)
                    .map(([status, total]) => ({
                        status,
                        total
                    })),

                matriculas_por_status: Object.entries(matriculasPorStatus)
                    .map(([status, total]) => ({
                        status,
                        total
                    })),

                matriculas_por_curso: Object.entries(matriculasPorCurso)
                    .map(([curso, total]) => ({
                        curso,
                        total
                    })),

                matriculas_por_mes: Object.entries(matriculasPorMes)
                    .sort(([mesA], [mesB]) => mesA.localeCompare(mesB))
                    .map(([mes, total]) => ({
                        mes,
                        total
                    })),

                status_por_curso: Object.entries(statusPorCurso)
                    .map(([curso, status]) => ({
                        curso,
                        ...status
                    }))
            }
        };

        return res.status(200).json(dashboard);

    } catch (erro) {
        // [ERRO] Tratando falhas na geração do dashboard
        console.error("[ERRO] Falha ao gerar dashboard:", erro);

        return res.status(500).json({
            erro: "Nao foi possivel gerar o dashboard."
        });
    }
});

// [TRANSF] Exportando as rotas
module.exports = router;

