const transcoder = require('./transcoderService');
const { db, bucket } = require('../config/firebase');
const path = require('path');
const fs = require('fs');

async function uploadDirectoryToFirebase(dirPath, basePath) {
  const items = fs.readdirSync(dirPath);
  for (const item of items) {
    const fullPath = path.join(dirPath, item);
    const destPath = `${basePath}/${item}`;
    if (fs.statSync(fullPath).isDirectory()) {
      await uploadDirectoryToFirebase(fullPath, destPath);
    } else {
      await bucket.upload(fullPath, {
        destination: destPath,
        metadata: {
          cacheControl: 'public, max-age=31536000'
        }
      });
      await bucket.file(destPath).makePublic();
    }
  }
}

class QueueService {
  constructor() {
    this.queue = [];
    this.isProcessing = false;
  }

  // Push job explicitly mimicking the SQS Consumer flow
  async addVideoToQueue(job) {
    console.log(`[Queue] Added job for video ${job.videoId} to the queue`);
    this.queue.push(job);
    this.processQueue();
  }

  async processQueue() {
    if (this.isProcessing || this.queue.length === 0) return;
    
    this.isProcessing = true;
    const job = this.queue.shift();

    try {
      console.log(`[Queue] Processing video ${job.videoId}`);
      
      const outputDir = path.join(__dirname, '../uploads/hls', job.videoId);
      
      // 1. Transcode Video into HLS 360p, 720p, 1080p
      await transcoder.processVideo(job.inputPath, outputDir, job.videoId);

      // 2. Upload to Firebase Storage
      console.log(`[Queue] Uploading transcoded HLS files to Firebase for video ${job.videoId}`);
      const firebaseBasePath = `videos/${job.videoId}`;
      await uploadDirectoryToFirebase(outputDir, firebaseBasePath);

      // 3. Update Database to point to Firebase HLS stream 
      const videoRef = db.collection('videos').doc(job.videoId);
      await videoRef.update({
        videoUrl: `https://storage.googleapis.com/${bucket.name}/${firebaseBasePath}/master.m3u8`,
        status: 'READY'
      });
      console.log(`[Queue] Successfully published video ${job.videoId} to Firebase Storage`);

      // 4. Cleanup raw input file AND local transcoded directory
      if (fs.existsSync(job.inputPath)) {
        fs.unlinkSync(job.inputPath);
      }
      if (fs.existsSync(outputDir)) {
        fs.rmSync(outputDir, { recursive: true, force: true });
      }
    } catch (error) {
      console.error(`[Queue] Error processing job for video ${job.videoId}:`, error);
      const videoRef = db.collection('videos').doc(job.videoId);
      await videoRef.update({ status: 'FAILED' });
    } finally {
      this.isProcessing = false;
      this.processQueue(); // Process next item
    }
  }
}

module.exports = new QueueService();
