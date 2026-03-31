const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');

class VideoTranscoder {
  async processVideo(inputPath, outputDir, videoId) {
    if (!fs.existsSync(outputDir)) {
      fs.mkdirSync(outputDir, { recursive: true });
    }

    const res360 = path.join(outputDir, '360p');
    const res720 = path.join(outputDir, '720p');
    const res1080 = path.join(outputDir, '1080p');
    [res360, res720, res1080].forEach(dir => fs.mkdirSync(dir, { recursive: true }));

    const masterPlaylistPath = path.join(outputDir, 'master.m3u8');

    const hlsArgs = [
      '-y', // Overwrite
      '-i', inputPath,
      '-filter_complex', '[0:v]split=3[v1][v2][v3];[v1]scale=640:360:flags=fast_bilinear[360p];[v2]scale=1280:720:flags=fast_bilinear[720p];[v3]scale=1920:1080:flags=fast_bilinear[1080p]',
      '-map', '[360p]', '-map', '[720p]', '-map', '[1080p]', '-map', '0:a?',
      '-c:v', 'libx264', '-preset', 'veryfast', '-profile:v', 'high', '-level:v', '4.1',
      '-b:v:0', '1000k', '-b:v:1', '4000k', '-b:v:2', '8000k',
      '-c:a', 'aac', '-b:a', '128k',
      '-f', 'hls', '-hls_time', '10', '-hls_playlist_type', 'vod',
      '-hls_flags', 'independent_segments', '-hls_segment_type', 'mpegts',
      '-master_pl_name', 'master.m3u8',
      '-var_stream_map', 'v:0,a:0 v:1,a:0 v:2,a:0',
      '-hls_segment_filename', path.join(outputDir, '%v', 'segment_%03d.ts'),
      path.join(outputDir, '%v', 'playlist.m3u8')
    ];

    return new Promise((resolve, reject) => {
      console.log(`[Transcoder] Starting HLS encoding for video ${videoId}...`);
      
      // We must change working directory to outputDir so master.m3u8 is placed there correctly
      const process = spawn('ffmpeg', hlsArgs, { cwd: outputDir });

      process.stderr.on('data', (data) => {
        // console.log(data.toString());
      });

      process.on('close', (code) => {
        if (code === 0) {
          console.log(`[Transcoder] Finished HLS generation for video ${videoId}`);
          
          // Rename the generated 0, 1, 2 to 360p, 720p, 1080p
          try {
            if(fs.existsSync(path.join(outputDir, '0'))) fs.renameSync(path.join(outputDir, '0'), res360);
            if(fs.existsSync(path.join(outputDir, '1'))) fs.renameSync(path.join(outputDir, '1'), res720);
            if(fs.existsSync(path.join(outputDir, '2'))) fs.renameSync(path.join(outputDir, '2'), res1080);
            
            // Re-write the master.m3u8 paths since the folder names changed
            if (fs.existsSync(masterPlaylistPath)) {
              let master = fs.readFileSync(masterPlaylistPath, 'utf8');
              master = master.replace(/0\/playlist\.m3u8/g, '360p/playlist.m3u8');
              master = master.replace(/1\/playlist\.m3u8/g, '720p/playlist.m3u8');
              master = master.replace(/2\/playlist\.m3u8/g, '1080p/playlist.m3u8');
              fs.writeFileSync(masterPlaylistPath, master);
            }
          } catch(e) {
            console.error('[Transcoder] Error renaming output directories', e);
          }

          resolve(true);
        } else {
          console.error(`[Transcoder] Failed with code ${code}`);
          reject(new Error(`FFmpeg exited with code ${code}`));
        }
      });
    });
  }
}

module.exports = new VideoTranscoder();
