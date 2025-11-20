const express = require('express');
const cors = require('cors');
const db = require('./database.js'); // Import database setup

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json()); // Middleware to parse JSON bodies

// Import routes
const authRoutes = require('./routes/auth.js');
const deckRoutes = require('./routes/decks.js');
const cardRoutes = require('./routes/cards.js');
const quizAttemptRoutes = require('./routes/quizAttempts.js');

// Use routes
app.use('/api/auth', authRoutes);
app.use('/api/decks', deckRoutes);
app.use('/api/cards', cardRoutes);
app.use('/api/attempts', quizAttemptRoutes);

app.get('/', (req, res) => {
  res.send('Quiz App Backend is running!');
});

app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});