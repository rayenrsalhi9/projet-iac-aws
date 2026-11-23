const express = require("express");
const os = require("os");
const { Pool } = require("pg");

const app = express();
const port = parseInt(process.env.PORT || "3000", 10);

const pool = new Pool({
  host: process.env.DB_HOST,
  port: parseInt(process.env.DB_PORT || "5432", 10),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  ssl: { rejectUnauthorized: false },
  max: 5,
  connectionTimeoutMillis: 5000,
});

const SEED = [
  ["Laptop Pro 15", "PC portable", 1299.0],
  ["Laptop Gamer X", "PC portable", 1799.0],
  ["Souris sans fil", "Souris", 29.9],
  ["Souris gaming RGB", "Souris", 49.9],
  ["Clavier mecanique", "Clavier", 89.0],
  ["Clavier sans fil", "Clavier", 45.0],
  ["Ecran 27 pouces", "Ecran", 249.0],
  ["SSD 1 To", "Stockage", 79.0],
];

// Prepare la base au demarrage (plusieurs essais, la base peut etre lente)
async function initDb() {
  for (let attempt = 1; attempt <= 30; attempt++) {
    try {
      await pool.query(
        "CREATE TABLE IF NOT EXISTS products (id SERIAL PRIMARY KEY, name TEXT UNIQUE NOT NULL, category TEXT NOT NULL, price NUMERIC(10,2) NOT NULL)"
      );
      for (const p of SEED) {
        await pool.query(
          "INSERT INTO products (name, category, price) VALUES ($1, $2, $3) ON CONFLICT (name) DO NOTHING",
          p
        );
      }
      console.log("Base prete");
      return;
    } catch (e) {
      console.error("Tentative " + attempt + " echouee : " + e.message);
      await new Promise((r) => setTimeout(r, 5000));
    }
  }
}

// Question du maitre d'hotel : "tu vas bien ?" (ne depend pas de la base)
app.get("/health", (req, res) => res.status(200).send("ok"));

app.get("/api/products", async (req, res) => {
  try {
    const r = await pool.query("SELECT id, name, category, price FROM products ORDER BY id");
    res.json(r.rows);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Occupe le processeur : sert au test de charge
app.get("/api/cpu", (req, res) => {
  const ms = Math.min(parseInt(req.query.ms || "100", 10), 500);
  const end = Date.now() + ms;
  while (Date.now() < end) {}
  res.json({ busy_ms: ms, server: os.hostname() });
});

app.get("/", async (req, res) => {
  try {
    const r = await pool.query("SELECT name, category, price FROM products ORDER BY id");
    const rows = r.rows
      .map((p) => "<tr><td>" + p.name + "</td><td>" + p.category + "</td><td>" + p.price + " TND</td></tr>")
      .join("");
    res.send(
      "<html><body style='font-family:sans-serif'>" +
        "<h1>Boutique informatique</h1>" +
        "<p>Servi par : <b>" + os.hostname() + "</b></p>" +
        "<table border='1' cellpadding='6'><tr><th>Produit</th><th>Categorie</th><th>Prix</th></tr>" +
        rows +
        "</table></body></html>"
    );
  } catch (e) {
    res.status(500).send("Erreur base de donnees : " + e.message);
  }
});

app.listen(port, () => console.log("Ecoute sur le port " + port));
initDb();
