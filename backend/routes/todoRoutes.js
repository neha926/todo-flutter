
const express = require('express');
const mongoose = require('mongoose');
const Todo = require('../models/Todo');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// Login required for all Todo APIs
router.use(authMiddleware);

// GET: All user's todos
router.get('/', async (req, res) => {
  try {
    const { status, priority, page = 1, limit = 10 } = req.query;

    const filter = { userId: req.user.id };

    if (status) filter.status = status;
    if (priority) filter.priority = priority;

    const todos = await Todo.find(filter)
      .sort({ createdAt: -1 })
      .skip((Number(page) - 1) * Number(limit))
      .limit(Number(limit));

    const total = await Todo.countDocuments(filter);

    res.status(200).json({
      total,
      page: Number(page),
      todos
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// POST: Create Todo
router.post('/', async (req, res) => {
  try {
    const { title, description, status, priority, dueDate } = req.body;

    if (!title || !title.trim()) {
      return res.status(400).json({
        message: 'Title is required'
      });
    }

    const todo = await Todo.create({
      title,
      description,
      status,
      priority,
      dueDate,
      userId: req.user.id
    });

    res.status(201).json({
      message: 'Todo created successfully',
      todo
    });
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
});

// PUT: Update Todo
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({ message: 'Invalid Todo ID' });
    }

    const allowedFields = [
      'title',
      'description',
      'status',
      'priority',
      'dueDate'
    ];

    const updates = {};

    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        updates[field] = req.body[field];
      }
    }

    const todo = await Todo.findOneAndUpdate(
      { _id: id, userId: req.user.id },
      updates,
      { new: true, runValidators: true }
    );

    if (!todo) {
      return res.status(404).json({
        message: 'Todo not found'
      });
    }

    res.status(200).json({
      message: 'Todo updated successfully',
      todo
    });
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
});

// DELETE: Delete Todo
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({ message: 'Invalid Todo ID' });
    }

    const todo = await Todo.findOneAndDelete({
      _id: id,
      userId: req.user.id
    });

    if (!todo) {
      return res.status(404).json({
        message: 'Todo not found'
      });
    }

    res.status(200).json({
      message: 'Todo deleted successfully'
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;
