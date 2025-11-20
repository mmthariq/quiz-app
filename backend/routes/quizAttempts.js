const express = require('express');
const pool = require('../database.js');
const router = express.Router();

// CREATE a new quiz attempt
router.post('/', async (req, res) => {
    const { user_id, deck_id, score, total_questions, answers_details } = req.body;

    if (user_id === undefined || deck_id === undefined || score === undefined || total_questions === undefined) {
        return res.status(400).json({ message: "user_id, deck_id, score, and total_questions are required." });
    }

    try {
        // Optional: Check if user and deck exist
        const userResult = await pool.query("SELECT id FROM users WHERE id = $1", [user_id]);
        if (userResult.rows.length === 0) {
            return res.status(404).json({ message: "User not found." });
        }

        const deckResult = await pool.query("SELECT id FROM decks WHERE id = $1", [deck_id]);
        if (deckResult.rows.length === 0) {
            return res.status(404).json({ message: "Deck not found." });
        }

        // Ensure answers_details is stored as a string (JSON.stringify if it's an object)
        const answersDetailsString = typeof answers_details === 'object' ? JSON.stringify(answers_details) : answers_details;

        const sql = `INSERT INTO quiz_attempts (user_id, deck_id, score, total_questions, answers_details, completed_at)
                     VALUES ($1, $2, $3, $4, $5, CURRENT_TIMESTAMP) RETURNING *`;
        
        const result = await pool.query(sql, [user_id, deck_id, score, total_questions, answersDetailsString]);
        
        res.status(201).json(result.rows[0]);
    } catch (err) {
        console.error("Error creating quiz attempt:", err.message);
        return res.status(500).json({ message: "Could not create quiz attempt." });
    }
});

// READ all quiz attempts for a specific user
router.get('/user/:userId', async (req, res) => {
    const { userId } = req.params;
    
    try {
        const sql = "SELECT qa.*, d.title as deck_title FROM quiz_attempts qa JOIN decks d ON qa.deck_id = d.id WHERE qa.user_id = $1 ORDER BY qa.completed_at DESC";
        const result = await pool.query(sql, [userId]);
        
        // Parse answers_details back to JSON if it was stored as a string
        const attempts = result.rows.map(attempt => ({
            ...attempt,
            answers_details: attempt.answers_details ? JSON.parse(attempt.answers_details) : null
        }));
        
        res.json(attempts);
    } catch (err) {
        console.error("Error fetching quiz attempts for user:", err.message);
        return res.status(500).json({ message: "Could not retrieve quiz attempts." });
    }
});

// READ all quiz attempts (e.g., for an admin or general overview)
// Consider adding pagination for this in a real application
router.get('/', async (req, res) => {
    try {
        const sql = "SELECT qa.*, u.username as user_username, d.title as deck_title FROM quiz_attempts qa JOIN users u ON qa.user_id = u.id JOIN decks d ON qa.deck_id = d.id ORDER BY qa.completed_at DESC";
        const result = await pool.query(sql);
        
        const attempts = result.rows.map(attempt => ({
            ...attempt,
            answers_details: attempt.answers_details ? JSON.parse(attempt.answers_details) : null
        }));
        
        res.json(attempts);
    } catch (err) {
        console.error("Error fetching all quiz attempts:", err.message);
        return res.status(500).json({ message: "Could not retrieve quiz attempts." });
    }
});

// READ a single quiz attempt by its ID
router.get('/:id', async (req, res) => {
    const { id } = req.params;
    
    try {
        const sql = "SELECT qa.*, u.username as user_username, d.title as deck_title FROM quiz_attempts qa JOIN users u ON qa.user_id = u.id JOIN decks d ON qa.deck_id = d.id WHERE qa.id = $1";
        const result = await pool.query(sql, [id]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({ message: "Quiz attempt not found." });
        }
        
        const attempt = {
            ...result.rows[0],
            answers_details: result.rows[0].answers_details ? JSON.parse(result.rows[0].answers_details) : null
        };
        
        res.json(attempt);
    } catch (err) {
        console.error("Error fetching quiz attempt:", err.message);
        return res.status(500).json({ message: "Could not retrieve quiz attempt." });
    }
});

// Note: Update and Delete for quiz_attempts might not be common,
// but can be added if needed following similar patterns.

module.exports = router;