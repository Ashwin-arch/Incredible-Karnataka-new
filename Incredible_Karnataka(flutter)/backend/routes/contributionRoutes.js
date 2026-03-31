const express = require('express');
const multer = require('multer');
const streamifier = require('streamifier');
const cloudinary = require('../config/cloudinary');
const { db, admin } = require('../config/firebase');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

const storage = multer.memoryStorage();
const upload = multer({ storage: storage });

// Helper to upload to Cloudinary via buffer
const uploadToCloudinary = (buffer, folder, resourceType = 'image') => {
    return new Promise((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
            { folder: folder, resource_type: resourceType },
            (error, result) => {
                if (error) return reject(error);
                resolve(result);
            }
        );
        streamifier.createReadStream(buffer).pipe(stream);
    });
};

// 1. Upload Photo Contribution
router.post('/photo', authMiddleware, upload.single('photo'), async (req, res) => {
    try {
        const { placeId } = req.body;
        if (!placeId) return res.status(400).json({ error: 'placeId is required' });
        if (!req.file) return res.status(400).json({ error: 'Photo file is required' });

        const uploadResult = await uploadToCloudinary(req.file.buffer, 'karnataka_contributions', 'image');

        const newContribution = {
            placeId,
            userId: req.user.id,
            type: 'photo',
            imageUrl: uploadResult.secure_url,
            createdAt: new Date().toISOString(),
        };

        const docRef = await db.collection('contributions').add(newContribution);
        res.status(201).json({ message: 'Photo uploaded successfully', contribution: { id: docRef.id, ...newContribution } });
    } catch (error) {
        console.error('Photo Contribution Error:', error);
        res.status(500).json({ error: 'Failed to upload photo contribution' });
    }
});

// 2. Upload Video Contribution
router.post('/video', authMiddleware, upload.single('video'), async (req, res) => {
    try {
        const { placeId } = req.body;
        if (!placeId) return res.status(400).json({ error: 'placeId is required' });
        if (!req.file) return res.status(400).json({ error: 'Video file is required' });

        const uploadResult = await uploadToCloudinary(req.file.buffer, 'karnataka_contributions', 'video');

        const newContribution = {
            placeId,
            userId: req.user.id,
            type: 'video',
            videoUrl: uploadResult.secure_url,
            createdAt: new Date().toISOString(),
        };

        const docRef = await db.collection('contributions').add(newContribution);
        res.status(201).json({ message: 'Video uploaded successfully', contribution: { id: docRef.id, ...newContribution } });
    } catch (error) {
        console.error('Video Contribution Error:', error);
        res.status(500).json({ error: 'Failed to upload video contribution' });
    }
});

// 3. Write a Review
router.post('/review', authMiddleware, async (req, res) => {
    try {
        const { placeId, rating, reviewText } = req.body;
        if (!placeId || !rating || !reviewText) {
            return res.status(400).json({ error: 'placeId, rating, and reviewText are required' });
        }

        const newContribution = {
            placeId,
            userId: req.user.id,
            type: 'review',
            rating: Number(rating),
            reviewText,
            createdAt: new Date().toISOString(),
        };

        const docRef = await db.collection('contributions').add(newContribution);
        res.status(201).json({ message: 'Review submitted successfully', contribution: { id: docRef.id, ...newContribution } });
    } catch (error) {
        console.error('Review Contribution Error:', error);
        res.status(500).json({ error: 'Failed to submit review' });
    }
});

// 4. Update Place Description (Suggest description)
router.post('/description', authMiddleware, async (req, res) => {
    try {
        const { placeId, descriptionText } = req.body;
        if (!placeId || !descriptionText) {
            return res.status(400).json({ error: 'placeId and descriptionText are required' });
        }

        const newContribution = {
            placeId,
            userId: req.user.id,
            type: 'description',
            descriptionText,
            status: 'pending', // Could be moderated later
            createdAt: new Date().toISOString(),
        };

        const docRef = await db.collection('contributions').add(newContribution);
        res.status(201).json({ message: 'Description suggestion submitted', contribution: { id: docRef.id, ...newContribution } });
    } catch (error) {
        console.error('Description Contribution Error:', error);
        res.status(500).json({ error: 'Failed to submit description' });
    }
});

// 5. Get Contributions for a Place
router.get('/place/:placeId', async (req, res) => {
    try {
        const { placeId } = req.params;
        const snapshot = await db.collection('contributions')
            .where('placeId', '==', placeId)
            .get();

        const contributions = [];
        for (const doc of snapshot.docs) {
            const data = doc.data();
            let author = 'Anonymous';
            if (data.userId) {
                const userDoc = await db.collection('users').doc(data.userId).get();
                if (userDoc.exists) author = userDoc.data().username || 'Anonymous';
            }
            contributions.push({ id: doc.id, ...data, author });
        }
        
        // Sort in memory to avoid Firestore index requirements
        contributions.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

        res.json(contributions);
    } catch (error) {
        console.error('Fetch Contributions Error:', error);
        res.status(500).json({ error: 'Failed to fetch contributions for the place' });
    }
});

// 6. Get Contributions for Current User
router.get('/user', authMiddleware, async (req, res) => {
    try {
        const snapshot = await db.collection('contributions')
            .where('userId', '==', req.user.id)
            .get();

        const contributions = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
        
        // Sort in memory
        contributions.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
        
        res.json(contributions);
    } catch (error) {
        console.error('Fetch User Contributions Error:', error);
        res.status(500).json({ error: 'Failed to fetch user contributions' });
    }
});

// 7. Update Own Contribution (Text-based updating)
router.put('/:id', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;
        const ref = db.collection('contributions').doc(id);
        const doc = await ref.get();

        if (!doc.exists) return res.status(404).json({ error: 'Contribution not found' });
        if (doc.data().userId !== req.user.id) {
            return res.status(403).json({ error: 'Unauthorized: You can only update your own contributions' });
        }

        const updates = { ...req.body, updatedAt: new Date().toISOString() };
        // Clean out fields they shouldn't update manually
        delete updates.userId;
        delete updates.type;
        delete updates.placeId;
        delete updates.id;

        await ref.update(updates);
        res.json({ message: 'Contribution updated successfully', id });
    } catch (error) {
        console.error('Update Contribution Error:', error);
        res.status(500).json({ error: 'Failed to update contribution' });
    }
});

// 8. Delete Own Contribution
router.delete('/:id', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;
        const ref = db.collection('contributions').doc(id);
        const doc = await ref.get();

        if (!doc.exists) return res.status(404).json({ error: 'Contribution not found' });
        if (doc.data().userId !== req.user.id) {
            return res.status(403).json({ error: 'Unauthorized: You can only delete your own contributions' });
        }

        await ref.delete();
        res.json({ message: 'Contribution deleted successfully' });
    } catch (error) {
        console.error('Delete Contribution Error:', error);
        res.status(500).json({ error: 'Failed to delete contribution' });
    }
});

module.exports = router;
