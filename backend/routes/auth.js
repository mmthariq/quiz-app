const express = require('express');
const bcrypt = require('bcryptjs');
const pool = require('../database.js'); // Now importing the PostgreSQL pool
const router = express.Router();

// User Registration
router.post('/register', async (req, res) => {
    const { username, email, password, role } = req.body;

    if (!username || !email || !password) {
        return res.status(400).json({ message: "Username, email, and password are required." });
    }

    // Basic email validation
    if (!/\S+@\S+\.\S+/.test(email)) {
        return res.status(400).json({ message: "Invalid email format." });
    }

    try {
        // Check if username or email already exists
        const checkUserQuery = "SELECT * FROM users WHERE username = $1 OR email = $2";
        const checkResult = await pool.query(checkUserQuery, [username, email]);
        
        if (checkResult.rows.length > 0) {
            return res.status(400).json({ message: "Username or email already exists." });
        }

        // Hash the password
        const salt = await bcrypt.genSalt(10);
        const password_hash = await bcrypt.hash(password, salt);

        const userRole = role || 'student'; // Default to 'student' if role is not provided
        
        // Insert new user
        const insertQuery = `INSERT INTO users (username, email, password_hash, role) 
                            VALUES ($1, $2, $3, $4) RETURNING id`;
        const result = await pool.query(insertQuery, [username, email, password_hash, userRole]);
        
        res.status(201).json({ 
            message: "User registered successfully.", 
            userId: result.rows[0].id,
            username: username,
            email: email,
            role: userRole
        });
    } catch (err) {
        console.error("Database error during registration:", err.message);
        res.status(500).json({ message: "Server error during registration." });
    }
});

// User Login
router.post('/login', async (req, res) => {
    const { emailOrUsername, password } = req.body;

    if (!emailOrUsername || !password) {
        return res.status(400).json({ message: "Email/Username and password are required." });
    }

    try {
        const query = "SELECT * FROM users WHERE email = $1 OR username = $1";
        const result = await pool.query(query, [emailOrUsername]);
        
        const user = result.rows[0];
        
        if (!user) {
            return res.status(401).json({ message: "Invalid credentials. User not found." });
        }

        // Compare password
        const isMatch = await bcrypt.compare(password, user.password_hash);
        if (!isMatch) {
            return res.status(401).json({ message: "Invalid credentials. Password incorrect." });
        }

        // Passwords match
        res.status(200).json({
            message: "Login successful.",
            user: {
                id: user.id,
                username: user.username,
                email: user.email,
                role: user.role
            }
            // token: "JWT_TOKEN_HERE" // Placeholder for JWT
        });
    } catch (err) {
        console.error("Database error during login:", err.message);
        res.status(500).json({ message: "Server error during login." });
    }
});

module.exports = router;