const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { db } = require('../config/firebase');

const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'KARNATAKA_TOURISM_SECRET_2026';

router.post('/register', async (req, res) => {
  const { name, username, email, password } = req.body;
  const finalUsername = username || name;
  
  if (!finalUsername || !email || !password) {
    return res.status(400).json({ error: 'All fields are required' });
  }

  try {
    const usersRef = db.collection('users');
    const snapshot = await usersRef.where('email', '==', email).get();
    if (!snapshot.empty) return res.status(400).json({ error: 'Email already registered' });

    const hashedPassword = await bcrypt.hash(password, 10);
    const docRef = await usersRef.add({
      username: finalUsername,
      email,
      password: hashedPassword,
      avatarUrl: `https://i.pravatar.cc/150?u=${encodeURIComponent(finalUsername)}`,
      createdAt: new Date().toISOString()
    });

    const token = jwt.sign({ id: docRef.id, email }, JWT_SECRET, { expiresIn: '7d' });
    res.json({ token, user: { id: docRef.id, username: finalUsername, email, avatarUrl: `https://i.pravatar.cc/150?u=${encodeURIComponent(finalUsername)}` } });
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({ error: 'Server error during registration' });
  }
});

router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  try {
    const usersRef = db.collection('users');
    const snapshot = await usersRef.where('email', '==', email).limit(1).get();
    if (snapshot.empty) return res.status(401).json({ error: 'Invalid email or password' });

    const userDoc = snapshot.docs[0];
    const user = userDoc.data();

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) return res.status(401).json({ error: 'Invalid email or password' });

    const token = jwt.sign({ id: userDoc.id, email: user.email }, JWT_SECRET, { expiresIn: '7d' });
    res.json({ token, user: { id: userDoc.id, username: user.username, email: user.email, avatarUrl: user.avatarUrl } });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: error.message || 'Server error during login' });
  }
});

module.exports = router;
