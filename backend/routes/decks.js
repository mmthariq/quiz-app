const express = require('express');
const pool = require('../database.js');
const router = express.Router();

// Middleware to simulate user authentication (replace with actual auth later)
// For now, we might expect user_id in the body or as a query param for some routes
// Or, for simplicity in this step, some operations might not be user-specific yet.

// CREATE a new deck
router.post('/', async (req, res) => {
    const { title, description, user_id } = req.body; // Assume user_id is passed for now
    if (!title || !user_id) {
        return res.status(400).json({ message: "Title and user_id are required." });
    }

    try {
        const sql = 'INSERT INTO decks (title, description, user_id, created_at, updated_at) VALUES ($1, $2, $3, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP) RETURNING *';
        const result = await pool.query(sql, [title, description, user_id]);
        res.status(201).json(result.rows[0]);
    } catch (err) {
        console.error("Error creating deck:", err.message);
        return res.status(500).json({ message: "Could not create deck." });
    }
});

// READ all decks (optionally filter by user_id if provided as query param)
router.get('/', async (req, res) => {
    const { userId } = req.query;
    let sql = "SELECT * FROM decks";
    let params = [];

    if (userId) {
        sql += " WHERE user_id = $1";
        params.push(userId);
    }

    try {
        const result = await pool.query(sql, params);
        res.json(result.rows);
    } catch (err) {
        console.error("Error fetching decks:", err.message);
        return res.status(500).json({ message: "Could not retrieve decks." });
    }
});

// READ a single deck by ID
router.get('/:id', async (req, res) => {
    const { id } = req.params;
    
    try {
        const sql = "SELECT * FROM decks WHERE id = $1";
        const result = await pool.query(sql, [id]);
        
        if (result.rows.length === 0) {
            return res.status(404).json({ message: "Deck not found." });
        }
        
        res.json(result.rows[0]);
    } catch (err) {
        console.error("Error fetching deck:", err.message);
        return res.status(500).json({ message: "Could not retrieve deck." });
    }
});

// UPDATE a deck by ID
router.put('/:id', async (req, res) => {
    const { id } = req.params;
    const { title, description } = req.body;

    if (!title && !description) {
        return res.status(400).json({ message: "Nothing to update. Provide title or description." });
    }

    try {
        // Build the SQL query dynamically based on provided fields
        let fieldsToUpdate = [];
        let params = [id];  // id will be the last parameter
        let paramCounter = 1;
        
        if (title) {
            fieldsToUpdate.push(`title = $${paramCounter++}`);
            params.unshift(title);  // Add to beginning of array
        }
        
        if (description) {
            fieldsToUpdate.push(`description = $${paramCounter++}`);
            params.unshift(description);  // Add to beginning of array
        }
        
        fieldsToUpdate.push("updated_at = CURRENT_TIMESTAMP");

        const sql = `UPDATE decks SET ${fieldsToUpdate.join(', ')} WHERE id = $${paramCounter} RETURNING *`;
        const result = await pool.query(sql, params);
        
        if (result.rowCount === 0) {
            return res.status(404).json({ message: "Deck not found or no changes made." });
        }
        
        res.json({ 
            message: "Deck updated successfully.", 
            id: id, 
            changes: result.rowCount,
            deck: result.rows[0]
        });
    } catch (err) {
        console.error("Error updating deck:", err.message);
        return res.status(500).json({ message: "Could not update deck." });
    }
});

// DELETE a deck by ID
router.delete('/:id', async (req, res) => {
    const { id } = req.params;
    // Note: Associated cards will be deleted automatically due to ON DELETE CASCADE in DB schema
    
    try {
        const sql = 'DELETE FROM decks WHERE id = $1';
        const result = await pool.query(sql, [id]);
        
        if (result.rowCount === 0) {
            return res.status(404).json({ message: "Deck not found." });
        }
        
        res.json({ message: "Deck deleted successfully.", changes: result.rowCount });
    } catch (err) {
        console.error("Error deleting deck:", err.message);
        return res.status(500).json({ message: "Could not delete deck." });
    }
});

module.exports = router;