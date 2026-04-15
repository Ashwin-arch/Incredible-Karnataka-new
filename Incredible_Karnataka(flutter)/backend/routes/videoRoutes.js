const express = require('express');
const multer = require('multer');
const streamifier = require('streamifier');
const { db, admin, bucket } = require('../config/firebase');
const authMiddleware = require('../middleware/auth');
const queueService = require('../services/queueService');
const fs = require('fs');
const path = require('path');

const router = express.Router();

// Setup disk storage instead of memory so FFmpeg can access it
const diskStorage = multer.diskStorage({
    destination: (req, file, cb) => {
        const dir = path.join(__dirname, '../uploads/temp_videos');
        if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
        cb(null, dir);
    },
    filename: (req, file, cb) => {
        cb(null, Date.now() + '-' + file.originalname.replace(/\s+/g, '_'));
    }
});
const uploadDisk = multer({ storage: diskStorage });

router.post('/upload', authMiddleware, uploadDisk.fields([{ name: 'video', maxCount: 1 }, { name: 'thumbnail', maxCount: 1 }]), async (req, res) => {
    try {
        const { title, description, category, tags } = req.body;
        const videoFile = req.files['video'] ? req.files['video'][0] : null;
        const thumbnailFile = req.files['thumbnail'] ? req.files['thumbnail'][0] : null;

        if (!videoFile) return res.status(400).json({ error: 'Video file is required' });

        // Upload Thumbnail to Firebase Storage immediately
        let thumbnailUrl = '';
        if (thumbnailFile) {
            const destination = `thumbnails/${Date.now()}_${thumbnailFile.originalname.replace(/\\s+/g, '_')}`;
            await bucket.upload(thumbnailFile.path, {
                destination: destination,
                metadata: {
                    contentType: thumbnailFile.mimetype
                }
            });
            // Public URL via Firebase Storage rules (if enabled) or alt=media
            thumbnailUrl = `https://firebasestorage.googleapis.com/v0/b/${bucket.name}/o/${encodeURIComponent(destination)}?alt=media`;
            
            // Clean up temporary thumbnail
            fs.unlinkSync(thumbnailFile.path);
        }

        // Initialize video doc in Firestore with STATUS: PROCESSING
        const newVideo = {
            title: title || 'Untitled Video',
            description: description || '',
            category: category || 'Miscellaneous',
            tags: tags || '',
            videoUrl: '', // Will be updated by queueService
            status: 'PROCESSING', // New Fundamental Architecture Design
            thumbnailUrl: thumbnailUrl,
            uploaderId: req.user.id,
            views: 0,
            likes: [],
            createdAt: new Date().toISOString()
        };

        const docRef = await db.collection('videos').add(newVideo);

        // Dispatch video to local transcoder queue
        queueService.addVideoToQueue({
            videoId: docRef.id,
            inputPath: videoFile.path
        });

        res.status(202).json({ 
            message: 'Video upload accepted and is processing in background.', 
            video: { id: docRef.id, ...newVideo } 
        });
    } catch (error) {
        console.error('Upload Error:', error);
        res.status(500).json({ error: 'Failed to upload video' });
    }
});

router.get('/', async (req, res) => {
    try {
        // Fetch all videos so the frontend can display 'PROCESSING' statuses to the user
        const videosSnapshot = await db.collection('videos')
            .orderBy('createdAt', 'desc')
            .get();
            
        const videos = [];
        
        for (const doc of videosSnapshot.docs) {
            const videoData = doc.data();
            
            let author = 'Anonymous';
            if (videoData.uploaderId) {
                const userDoc = await db.collection('users').doc(videoData.uploaderId).get();
                if (userDoc.exists) {
                    author = userDoc.data().username;
                }
            }
            
            videos.push({
                id: doc.id,
                ...videoData,
                author
            });
        }
        res.json(videos);
    } catch (error) {
        console.error('Fetch videos error:', error);
        res.status(500).json({ error: 'Failed to fetch videos' });
    }
});

router.get('/:id/stream', async (req, res) => {
    try {
        const videoDoc = await db.collection('videos').doc(req.params.id).get();
        if (!videoDoc.exists) return res.status(404).json({ error: 'Video not found' });
        
        // Return JSON with the streamUrl since frontend can handle HLS direct playback
        const url = videoDoc.data().videoUrl;
        
        // If it starts with /hls, prefix the backend URL
        if(url && url.startsWith('/hls')) {
            const fullUrl = `http://127.0.0.1:3001${url}`;
            return res.redirect(fullUrl);
        }
        
        res.redirect(videoDoc.data().videoUrl);
    } catch (error) {
        res.status(500).json({ error: 'Streaming error' });
    }
});

router.put('/:id/like', authMiddleware, async (req, res) => {
    try {
        const videoRef = db.collection('videos').doc(req.params.id);
        const videoDoc = await videoRef.get();
        if (!videoDoc.exists) return res.status(404).json({ error: 'Video not found' });
        
        const videoData = videoDoc.data();
        let likes = videoData.likes || [];
        
        if (likes.includes(req.user.id)) {
            likes = likes.filter(id => id !== req.user.id);
        } else {
            likes.push(req.user.id);
        }
        
        await videoRef.update({ likes });
        res.json({ id: videoDoc.id, ...videoData, likes });
    } catch (error) {
        res.status(500).json({ error: 'Error liking video' });
    }
});

router.post('/:id/comments', authMiddleware, async (req, res) => {
    try {
        const { text } = req.body;
        const videoDoc = await db.collection('videos').doc(req.params.id).get();
        if (!videoDoc.exists) return res.status(404).json({ error: 'Video not found' });
        
        const commentRef = await db.collection('comments').add({
            videoId: req.params.id,
            userId: req.user.id,
            text,
            createdAt: new Date().toISOString()
        });
        
        res.json({ id: commentRef.id, videoId: req.params.id, userId: req.user.id, text });
    } catch (error) {
        res.status(500).json({ error: 'Error commenting' });
    }
});

router.post('/:id/view', async (req, res) => {
    try {
        const videoRef = db.collection('videos').doc(req.params.id);
        const videoDoc = await videoRef.get();
        if (!videoDoc.exists) return res.status(404).json({ error: 'Video not found' });

        await videoRef.update({
            views: admin.firestore.FieldValue.increment(1)
        });
        res.json({ success: true });
    } catch (error) {
        res.status(500).json({ error: 'Error recording view' });
    }
});

module.exports = router;
