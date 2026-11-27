// [FLUXO] Recebendo dados da API
const express = require("express");
const router = express.Router();

const matriculasController = require("../controllers/matriculasController");

// [ERRO] Validando falhas da aplicação
const validarMatricula = require("../middlewares/validarMatricula");

// [TRANSF] Tratando os dados recebidos
router.get("/", matriculasController.listarMatriculas);
router.get("/:id", matriculasController.buscarMatricula);
router.post("/", validarMatricula, matriculasController.cadastrarMatricula);
router.put("/:id", matriculasController.atualizarMatricula);
router.patch("/:id", matriculasController.atualizarMatricula);
router.delete("/:id", matriculasController.excluirMatricula);

module.exports = router;
