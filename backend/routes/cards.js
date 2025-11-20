const express = require('express');
const pool = require('../database.js');
const router = express.Router();

// CREATE a new card in a specific deck
router.post('/', async (req, res) => {
    const { deck_id, question, answer } = req.body;
    if (!deck_id || !question || !answer) {
        return res.status(400).json({ message: "deck_id, question, and answer are required." });
    }

    try {
        // Optional: Check if deck exists
        const checkDeckResult = await pool.query("SELECT id FROM decks WHERE id = $1", [deck_id]);
        
        if (checkDeckResult.rows.length === 0) {
            return res.status(404).json({ message: "Deck not found. Cannot add card." });
        }

        const sql = 'INSERT INTO cards (deck_id, question, answer, created_at, updated_at) VALUES ($1, $2, $3, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP) RETURNING *';
        const result = await pool.query(sql, [deck_id, question, answer]);
        
        res.status(201).json(result.rows[0]);
    } catch (err) {
        console.error("Error creating card:", err.message);
        return res.status(500).json({ message: "Could not create card." });
    }
});

// READ all cards for a specific deck
router.get('/deck/:deckId', async (req, res) => {
    const { deckId } = req.params;
    
    try {
        const sql = "SELECT * FROM cards WHERE deck_id = $1";
        const result = await pool.query(sql, [deckId]);
        
        res.json(result.rows);
    } catch (err) {
        console.error("Error fetching cards for deck:", err.message);
        return res.status(500).json({ message: "Could not retrieve cards." });
    }
});

// READ a single card by its ID
router.get('/:id', async (req, res) => {
    const { id } = req.params;
    
    try {
        const sql = "SELECT * FROM cards WHERE id = $1";
        const result = await pool.query(sql, [id]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({ message: "Card not found." });
        }
        
        res.json(result.rows[0]);
    } catch (err) {
        console.error("Error fetching card:", err.message);
        return res.status(500).json({ message: "Could not retrieve card." });
    }
});

// UPDATE a card by ID
router.put('/:id', async (req, res) => {
    const { id } = req.params;
    const { question, answer } = req.body;

    if (!question && !answer) {
        return res.status(400).json({ message: "Nothing to update. Provide question or answer." });
    }

    try {
        let fieldsToUpdate = [];
        let params = [id];  // id will be the last parameter
        let paramCounter = 1;
        
        if (question) {
            fieldsToUpdate.push(`question = $${paramCounter++}`);
            params.unshift(question);  // Add to beginning of array
        }
        
        if (answer) {
            fieldsToUpdate.push(`answer = $${paramCounter++}`);
            params.unshift(answer);  // Add to beginning of array
        }
        
        fieldsToUpdate.push("updated_at = CURRENT_TIMESTAMP");

        const sql = `UPDATE cards SET ${fieldsToUpdate.join(', ')} WHERE id = $${paramCounter} RETURNING *`;
        const result = await pool.query(sql, params);
        
        if (result.rowCount === 0) {
            return res.status(404).json({ message: "Card not found or no changes made." });
        }
        
        res.json({ 
            message: "Card updated successfully.", 
            id: id, 
            changes: result.rowCount,
            card: result.rows[0]
        });
    } catch (err) {
        console.error("Error updating card:", err.message);
        return res.status(500).json({ message: "Could not update card." });
    }
});

// DELETE a card by ID
router.delete('/:id', async (req, res) => {
    const { id } = req.params;
    
    try {
        const sql = 'DELETE FROM cards WHERE id = $1';
        const result = await pool.query(sql, [id]);
        
        if (result.rowCount === 0) {
            return res.status(404).json({ message: "Card not found." });
        }
        
        res.json({ message: "Card deleted successfully.", changes: result.rowCount });
    } catch (err) {
        console.error("Error deleting card:", err.message);
        return res.status(500).json({ message: "Could not delete card." });
    }
});

module.exports = router;