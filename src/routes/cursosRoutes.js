// [FLUXO] Recebendo dados da API
const express = require("express");
const router = express.Router();

const cursosController = require("../controllers/cursosController");

// [ERRO] Validando falhas da aplicação
const validarCurso = require("../middlewares/validarCurso");

// [TRANSF] Tratando os dados recebidos
router.get("/", cursosController.listarCursos);
router.get("/:id", cursosController.buscarCurso);
router.post("/", validarCurso, cursosController.cadastrarCurso);
router.put("/:id", cursosController.atualizarCurso);
router.patch("/:id", cursosController.atualizarParcialCurso);
router.delete("/:id", cursosController.excluirCurso);

module.exports = router;
