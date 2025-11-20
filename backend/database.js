const { Pool } = require('pg');

// PostgreSQL connection configuration
const pool = new Pool({
    user: 'apotek_user',      
    host: 'localhost',     
    database: 'quizapp_db',   
    password: '12345678',  
    port: 5432,            
});

// Test connection
pool.connect((err, client, done) => {
    if (err) {
        console.error('Error connecting to PostgreSQL database:', err);
    } else {
        console.log('Connected to the PostgreSQL database');
        
        // Create tables
        const createTables = async () => {
            const client = await pool.connect();
            try {
                await client.query('BEGIN');

                // Create users table
                await client.query(`
                    CREATE TABLE IF NOT EXISTS users (
                        id SERIAL PRIMARY KEY,
                        username TEXT UNIQUE,
                        email TEXT UNIQUE,
                        password_hash TEXT,
                        role TEXT DEFAULT 'student',
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                    )
                `);
                console.log("Users table created or already exists.");

                // Create decks table
                await client.query(`
                    CREATE TABLE IF NOT EXISTS decks (
                        id SERIAL PRIMARY KEY,
                        user_id INTEGER,
                        title TEXT NOT NULL,
                        description TEXT,
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
                    )
                `);
                console.log("Decks table created or already exists.");

                // Create cards table
                await client.query(`
                    CREATE TABLE IF NOT EXISTS cards (
                        id SERIAL PRIMARY KEY,
                        deck_id INTEGER NOT NULL,
                        question TEXT NOT NULL,
                        answer TEXT NOT NULL,
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        FOREIGN KEY (deck_id) REFERENCES decks (id) ON DELETE CASCADE
                    )
                `);
                console.log("Cards table created or already exists.");

                // Create quiz_attempts table
                await client.query(`
                    CREATE TABLE IF NOT EXISTS quiz_attempts (
                        id SERIAL PRIMARY KEY,
                        user_id INTEGER NOT NULL,
                        deck_id INTEGER NOT NULL,
                        score INTEGER NOT NULL,
                        total_questions INTEGER NOT NULL,
                        answers_details TEXT,
                        completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
                        FOREIGN KEY (deck_id) REFERENCES decks (id) ON DELETE CASCADE
                    )
                `);
                console.log("Quiz_attempts table created or already exists.");

                await client.query('COMMIT');
            } catch (e) {
                await client.query('ROLLBACK');
                console.error("Error creating tables:", e);
            } finally {
                client.release();
            }
        };

        createTables();
    }
    done();
});

module.exports = pool;