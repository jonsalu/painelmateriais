

const express = require('express');
const oracledb = require('oracledb');
const os = require('os');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

const app = express();

const oracleClientLibDir = process.env.ORACLE_CLIENT_LIB_DIR
if (oracleClientLibDir) {
  try {
    oracledb.initOracleClient({ libDir: oracleClientLibDir })
    console.log(`[INIT] Oracle Client carregado de ${oracleClientLibDir}`)
  } catch (error) {
    console.warn('[INIT] Nao foi possivel iniciar o Oracle Client:', error.message)
  }
}

async function getConnection() {
  return oracledb.getConnection({
    user: process.env.ORACLE_USER,
    password: process.env.ORACLE_PASSWORD,
    connectionString: process.env.ORACLE_CONNECTION_STRING,
  })
}


app.get('/', (req, res) => {
  res.send('API funcionando');
});

// Rota de teste para consultar o banco Oracle usando o script SQL
app.get('/materiais', async (req, res) => {
  let connection;
  try {
    // Lê o script SQL do arquivo
    const sqlPath = path.join(__dirname, 'sql', 'materiais.sql');
    const sql = fs.readFileSync(sqlPath, 'utf8');

    connection = await getConnection();
    const result = await connection.execute(sql, [], { outFormat: oracledb.OUT_FORMAT_OBJECT });
    res.json(result.rows);
  } catch (error) {
    console.error('Erro ao consultar materiais:', error);
    res.status(500).json({ error: error.message });
  } finally {
    if (connection) {
      try { await connection.close(); } catch (e) { /* ignore */ }
    }
  }
});


//inicialização do servidor
function getNetworkUrl(host, port) {
  const interfaces = os.networkInterfaces()
  for (const addresses of Object.values(interfaces)) {
    for (const address of addresses || []) {
      if (address.family === 'IPv4' && !address.internal)
        return `http://${address.address}:${port}`
    }
  }
  return `http://${host}:${port}`
}

app.listen(3333, () => {
  console.log('Servidor rodando na porta 3333');
});