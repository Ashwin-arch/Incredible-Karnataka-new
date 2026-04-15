'use client';

import { useEffect, useRef } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { useAppStore } from '@/store';
import Image from 'next/image';
import Link from 'next/link';
import { formatNumber, timeAgo } from '@/lib/utils';
import { useSaveItem, useShare } from '@/hooks';
import { cn } from '@/lib/utils';

export default function VideoPlayerModal() {
  const { playingVideo: video, setPlayingVideo } = useAppStore();
  const { isSaved, toggleSave } = useSaveItem(video?.id || '');
  const { share, copied } = useShare();
  const videoRef = useRef<HTMLVideoElement>(null);

  useEffect(() => {
    // Handle Esc key to close
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setPlayingVideo(null);
    };
    if (video) {
        window.addEventListener('keydown', handleKeyDown);
        // Prevent body scrolling
        document.body.style.overflow = 'hidden';
    }
    return () => {
      window.removeEventListener('keydown', handleKeyDown);
      document.body.style.overflow = '';
    };
  }, [video, setPlayingVideo]);

  if (!video) return null;

  // Use a reliable placeholder video if the mock URL is invalid
  const videoSrc = video.videoUrl === '#' || !video.videoUrl 
    ? 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4' 
    : video.videoUrl;

  return (
    <AnimatePresence>
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        className="fixed inset-0 z-[100] flex items-center justify-center bg-black/95 backdrop-blur-md"
        onClick={() => setPlayingVideo(null)}
      >
        <button 
          onClick={() => setPlayingVideo(null)}
          className="absolute right-4 top-4 z-[110] flex h-12 w-12 items-center justify-center rounded-full bg-white/10 text-white backdrop-blur-md transition-colors hover:bg-white/20"
        >
          <svg className="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>

        <motion.div
          initial={{ scale: 0.95, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          exit={{ scale: 0.95, opacity: 0 }}
          onClick={(e) => e.stopPropagation()}
          className="relative flex h-full w-full max-w-7xl flex-col bg-black md:h-[85vh] md:flex-row md:rounded-3xl md:overflow-hidden md:border md:border-white/10"
        >
          {/* Video Section */}
          <div className="relative flex-1 bg-black flex items-center justify-center">
            <video
              ref={videoRef}
              src={videoSrc}
              poster={video.thumbnail}
              controls
              autoPlay
              className="max-h-full w-full object-contain"
            />
          </div>

          {/* Details Sidebar */}
          <div className="flex w-full flex-col border-l border-white/10 bg-gray-900 md:w-80 lg:w-96 text-white pb-safe overflow-y-auto">
            <div className="flex-1 p-6">
              <div className="flex items-start gap-4 mb-6">
                <Image src={video.userAvatar} alt={video.userName} width={48} height={48} className="rounded-full ring-2 ring-white/20" />
                <div className="min-w-0 flex-1">
                  <h4 className="font-semibold text-lg">{video.userName}</h4>
                  <p className="text-sm text-gray-400">{formatNumber(video.views)} views</p>
                </div>
              </div>

              <h2 className="text-xl font-bold leading-tight mb-2">{video.title}</h2>
              <p className="text-sm text-gray-300 mb-4">{video.description}</p>
              
              <div className="flex flex-wrap gap-2 mb-6">
                {video.tags?.map((tag: string) => (
                  <span key={tag} className="rounded-full bg-white/10 px-3 py-1 text-xs font-medium text-gray-300">
                    #{tag}
                  </span>
                ))}
              </div>

              <div className="mb-8 flex gap-3">
                <button onClick={(e) => { e.preventDefault(); toggleSave(); }} className={cn('flex flex-1 items-center justify-center gap-2 rounded-xl py-3 text-sm font-semibold transition-colors', isSaved ? 'bg-violet-600 text-white' : 'bg-white/10 text-white hover:bg-white/20')}>
                  <svg className="h-5 w-5" viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
                  {isSaved ? 'Saved' : 'Save'}
                </button>
                <button onClick={() => share(video.title, window.location.href)} className="flex flex-1 items-center justify-center gap-2 rounded-xl bg-white/10 py-3 text-sm font-semibold text-white transition-colors hover:bg-white/20">
                  {copied ? '✓' : <svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><path d="M4 12v8a2 2 0 002 2h12a2 2 0 002-2v-8" /><polyline points="16,6 12,2 8,6" /><line x1="12" y1="2" x2="12" y2="15" /></svg>}
                  Share
                </button>
              </div>

            </div>
            
            <div className="bg-gray-800/50 p-6 border-t border-white/10 mt-auto">
              <p className="text-xs text-gray-400 mb-2 uppercase tracking-wider font-semibold">Location in Video</p>
              <div className="flex items-center justify-between">
                <span className="font-medium">{video.placeName || 'Unknown Place'}</span>
                <Link
                  href={`/marketplace/place/${video.placeId}`}
                  onClick={() => setPlayingVideo(null)}
                  className="rounded-lg bg-violet-600 px-4 py-2 text-xs font-semibold text-white transition-colors hover:bg-violet-500"
                >
                  Visit Place
                </Link>
              </div>
            </div>
          </div>
        </motion.div>
      </motion.div>
    </AnimatePresence>
  );
}
