
const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 5432),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,

    // Connection settings
    connectionTimeoutMillis: 5000,
    idleTimeoutMillis: 30000,
    max: 10,

    // Enable SSL for AWS RDS
    ssl: process.env.DB_SSL === 'true'
        ? {
            rejectUnauthorized: true,
            ca: process.env.DB_CA_CERT
        }
        : false
});

// Connection error handling
pool.on('error', (err) => {
    console.error('Database connection error:', err.message);
});

// Test database connection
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
