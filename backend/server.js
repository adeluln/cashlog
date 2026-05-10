// backend/server.js
const express = require('express');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// ============================================================
// IN-MEMORY "DATABASE" (gunakan PostgreSQL/MySQL untuk produksi)
// ============================================================
let transactions = [];
let syncLogs = [];

// Seed sample data
const seedData = () => {
  const now = new Date();
  transactions = [
    {
      id: 'srv_001',
      title: 'Gaji Bulanan Server',
      amount: 8500000,
      type: 'income',
      category: 'Gaji',
      date: new Date(now.getFullYear(), now.getMonth(), 1).toISOString(),
      note: 'Data dari server',
      created_at: new Date().toISOString(),
    },
    {
      id: 'srv_002',
      title: 'Tagihan Internet',
      amount: 300000,
      type: 'expense',
      category: 'Tagihan',
      date: new Date(now.getFullYear(), now.getMonth(), 5).toISOString(),
      note: null,
      created_at: new Date().toISOString(),
    },
  ];
};

seedData();

// ============================================================
// MIDDLEWARE: Logger
// ============================================================
app.use((req, res, next) => {
  const timestamp = new Date().toISOString();
  console.log(`[${timestamp}] ${req.method} ${req.path}`);
  next();
});

// ============================================================
// HEALTH CHECK
// ============================================================
app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    message: 'CashLog API server berjalan',
    timestamp: new Date().toISOString(),
    version: '1.0.0',
  });
});

// ============================================================
// TRANSACTIONS - GET ALL
// ============================================================
app.get('/api/transactions', (req, res) => {
  try {
    const { type, month, year, limit } = req.query;
    let result = [...transactions];

    if (type) {
      result = result.filter((t) => t.type === type);
    }

    if (month && year) {
      result = result.filter((t) => {
        const date = new Date(t.date);
        return (
          date.getMonth() + 1 === parseInt(month) &&
          date.getFullYear() === parseInt(year)
        );
      });
    }

    if (limit) {
      result = result.slice(0, parseInt(limit));
    }

    // Sort by date desc
    result.sort((a, b) => new Date(b.date) - new Date(a.date));

    res.json({
      success: true,
      data: result,
      total: result.length,
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Gagal mengambil data transaksi' });
  }
});

// ============================================================
// TRANSACTIONS - GET ONE
// ============================================================
app.get('/api/transactions/:id', (req, res) => {
  const txn = transactions.find((t) => t.id === req.params.id);
  if (!txn) {
    return res.status(404).json({ success: false, message: 'Transaksi tidak ditemukan' });
  }
  res.json({ success: true, data: txn });
});

// ============================================================
// TRANSACTIONS - CREATE ONE
// ============================================================
app.post('/api/transactions', (req, res) => {
  try {
    const { title, amount, type, category, date, note } = req.body;

    if (!title || !amount || !type || !category || !date) {
      return res.status(400).json({
        success: false,
        message: 'Field wajib: title, amount, type, category, date',
      });
    }

    if (!['income', 'expense'].includes(type)) {
      return res.status(400).json({
        success: false,
        message: 'type harus income atau expense',
      });
    }

    if (isNaN(amount) || amount <= 0) {
      return res.status(400).json({
        success: false,
        message: 'amount harus angka positif',
      });
    }

    const newTransaction = {
      id: req.body.id || uuidv4(),
      title,
      amount: parseFloat(amount),
      type,
      category,
      date,
      note: note || null,
      created_at: new Date().toISOString(),
    };

    // Cek apakah sudah ada (idempotent)
    const existingIndex = transactions.findIndex((t) => t.id === newTransaction.id);
    if (existingIndex >= 0) {
      transactions[existingIndex] = newTransaction;
    } else {
      transactions.push(newTransaction);
    }

    res.status(201).json({
      success: true,
      data: newTransaction,
      message: 'Transaksi berhasil disimpan',
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Gagal menyimpan transaksi' });
  }
});

// ============================================================
// TRANSACTIONS - UPDATE
// ============================================================
app.put('/api/transactions/:id', (req, res) => {
  const index = transactions.findIndex((t) => t.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ success: false, message: 'Transaksi tidak ditemukan' });
  }

  transactions[index] = {
    ...transactions[index],
    ...req.body,
    id: req.params.id,
    updated_at: new Date().toISOString(),
  };

  res.json({ success: true, data: transactions[index] });
});

// ============================================================
// TRANSACTIONS - DELETE
// ============================================================
app.delete('/api/transactions/:id', (req, res) => {
  const index = transactions.findIndex((t) => t.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ success: false, message: 'Transaksi tidak ditemukan' });
  }
  transactions.splice(index, 1);
  res.json({ success: true, message: 'Transaksi berhasil dihapus' });
});

// ============================================================
// SYNC - Batch upload dari aplikasi mobile
// ============================================================
app.post('/api/transactions/sync', (req, res) => {
  try {
    const { transactions: incoming, synced_at } = req.body;

    if (!Array.isArray(incoming)) {
      return res.status(400).json({
        success: false,
        message: 'Field transactions harus berupa array',
      });
    }

    let created = 0;
    let updated = 0;

    for (const txn of incoming) {
      if (!txn.id || !txn.title || !txn.amount || !txn.type) continue;

      const existingIndex = transactions.findIndex((t) => t.id === txn.id);
      if (existingIndex >= 0) {
        transactions[existingIndex] = { ...txn, updated_at: new Date().toISOString() };
        updated++;
      } else {
        transactions.push({ ...txn, created_at: new Date().toISOString() });
        created++;
      }
    }

    // Log sync activity
    syncLogs.push({
      id: uuidv4(),
      synced_at: synced_at || new Date().toISOString(),
      created,
      updated,
      total: incoming.length,
    });

    res.json({
      success: true,
      message: `Sinkronisasi berhasil: ${created} dibuat, ${updated} diperbarui`,
      created,
      updated,
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Sinkronisasi gagal' });
  }
});

// ============================================================
// SUMMARY - Rekap bulanan
// ============================================================
app.get('/api/summary', (req, res) => {
  try {
    const { year, month } = req.query;

    let filtered = [...transactions];
    if (year && month) {
      filtered = filtered.filter((t) => {
        const d = new Date(t.date);
        return d.getFullYear() === parseInt(year) && d.getMonth() + 1 === parseInt(month);
      });
    }

    const totalIncome = filtered
      .filter((t) => t.type === 'income')
      .reduce((sum, t) => sum + t.amount, 0);

    const totalExpense = filtered
      .filter((t) => t.type === 'expense')
      .reduce((sum, t) => sum + t.amount, 0);

    // Rekap per kategori
    const byCategory = {};
    for (const t of filtered) {
      const key = `${t.category}_${t.type}`;
      if (!byCategory[key]) {
        byCategory[key] = { category: t.category, type: t.type, total: 0, count: 0 };
      }
      byCategory[key].total += t.amount;
      byCategory[key].count++;
    }

    res.json({
      success: true,
      data: {
        year: parseInt(year) || new Date().getFullYear(),
        month: parseInt(month) || new Date().getMonth() + 1,
        total_income: totalIncome,
        total_expense: totalExpense,
        balance: totalIncome - totalExpense,
        transaction_count: filtered.length,
        by_category: Object.values(byCategory),
      },
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Gagal mengambil ringkasan' });
  }
});

// ============================================================
// SYNC LOGS
// ============================================================
app.get('/api/sync-logs', (req, res) => {
  res.json({ success: true, data: syncLogs.slice(-20) });
});

// ============================================================
// 404 Handler
// ============================================================
app.use((req, res) => {
  res.status(404).json({ success: false, message: `Route ${req.path} tidak ditemukan` });
});

// ============================================================
// Error Handler
// ============================================================
app.use((err, req, res, next) => {
  console.error('Server error:', err);
  res.status(500).json({ success: false, message: 'Internal server error' });
});

// ============================================================
// START SERVER
// ============================================================
app.listen(PORT, () => {
  console.log('');
  console.log('  CashLog REST API Server');
  console.log(`  Berjalan di http://localhost:${PORT}`);
  console.log('');
  console.log('  Endpoint tersedia:');
  console.log(`  GET    /api/health`);
  console.log(`  GET    /api/transactions`);
  console.log(`  POST   /api/transactions`);
  console.log(`  PUT    /api/transactions/:id`);
  console.log(`  DELETE /api/transactions/:id`);
  console.log(`  POST   /api/transactions/sync`);
  console.log(`  GET    /api/summary?year=&month=`);
  console.log(`  GET    /api/sync-logs`);
  console.log('');
});

module.exports = app;
