
const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
    host: process.env.DB_HOST || 'postgres',
    port: Number(process.env.DB_PORT || 5432),
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME || 'employee_db',

    connectionTimeoutMillis: 5000,
    idleTimeoutMillis: 30000,
    max: 10,

    // Disable SSL for PostgreSQL inside Kubernetes
    ssl: false
});

pool.on('error', (err) => {
    console.error('Database connection error:', err.message);
});

const testDatabaseConnection = async () => {
    try {
        const result = await pool.query('SELECT NOW()');
        console.log('PostgreSQL connected successfully');
        console.log('Database time:', result.rows[0].now);
    } catch (error) {
        console.error('PostgreSQL connection failed:', error.message);
    }
};

testDatabaseConnection();

module.exports = pool;
