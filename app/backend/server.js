const express = require('express');
const cors = require('cors');
const { pool, initDb } = require('./db');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Health check (verifies both Express API and PostgreSQL)
app.get(['/health', '/api/health'], async (req, res) => {
  // try {
  //   await pool.query('SELECT 1');
  //   res.status(200).json({
  //     status: 'ok',
  //     database: 'connected',
  //     shop: 'Fuchka Express',
  //     owner: 'Md. Rubaiyat Rahim',
  //   });
  // } catch (err) {
  //   res.status(500).json({
  //     status: 'error',
  //     database: 'disconnected',
  //     error: err.message,
  //   });
  // }
  res.status(500).json({ status: 'broken', message: 'Simulated failure for rollback test' });
});

// Read orders from PostgreSQL
app.get(['/api/orders', '/orders'], async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, customer_name, flavor, quantity, created_at FROM orders ORDER BY id DESC LIMIT 20'
    );
    res.status(200).json(result.rows);
  } catch (err) {
    console.error('Error fetching orders:', err);
    res.status(500).json({ error: 'Failed to fetch orders' });
  }
});

// Write a new order to PostgreSQL
app.post(['/api/orders', '/orders'], async (req, res) => {
  const { customer_name, flavor, quantity } = req.body || {};

  if (!customer_name || !flavor) {
    return res.status(400).json({ error: 'customer_name and flavor are required' });
  }

  const qty = parseInt(quantity, 10) || 1;

  try {
    const result = await pool.query(
      'INSERT INTO orders (customer_name, flavor, quantity) VALUES ($1, $2, $3) RETURNING *',
      [customer_name.trim(), flavor.trim(), qty]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error('Error creating order:', err);
    res.status(500).json({ error: 'Failed to save order' });
  }
});

initDb()
  .then(() => {
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`Fuchka Express API listening on port ${PORT}`);
    });
  })
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
