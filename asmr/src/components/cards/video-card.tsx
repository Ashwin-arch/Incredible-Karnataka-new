'use client';

import { motion } from 'framer-motion';
import Image from 'next/image';
import { Video } from '@/lib/types';
import { formatNumber, formatDuration, timeAgo } from '@/lib/utils';
import { useSaveItem } from '@/hooks';
import { useAppStore } from '@/store';
import { cn } from '@/lib/utils';

interface VideoCardProps { video: Video; variant?: 'default' | 'horizontal' | 'minimal'; index?: number; }

export default function VideoCard({ video, variant = 'default', index = 0 }: VideoCardProps) {
  const { setPlayingVideo } = useAppStore();
  const { isSaved, toggleSave } = useSaveItem(video.id);
  const handleSave = (e: React.MouseEvent) => { e.preventDefault(); e.stopPropagation(); toggleSave(); };

  if (variant === 'horizontal') {
    return (
      <motion.div initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} transition={{ delay: index * 0.08, duration: 0.4 }} className="w-[280px] shrink-0 snap-start">
        <div 
          role="button"
          onClick={() => setPlayingVideo(video)}
          className="group cursor-pointer block text-left overflow-hidden rounded-2xl border border-divider bg-card transition-all hover:border-divider-strong hover:bg-card-hover"
        >
          <div className="relative aspect-video overflow-hidden">
            <Image src={video.thumbnail} alt={video.title} fill className="object-cover transition-transform duration-500 group-hover:scale-110" sizes="280px" />
            <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent" />
            <div className="absolute inset-0 flex items-center justify-center opacity-0 transition-opacity duration-300 group-hover:opacity-100">
              <div className="flex h-12 w-12 items-center justify-center rounded-full bg-white/20 backdrop-blur-md"><svg className="ml-0.5 h-5 w-5 text-white" viewBox="0 0 24 24" fill="currentColor"><polygon points="5,3 19,12 5,21" /></svg></div>
            </div>
            <span className="absolute bottom-2 right-2 rounded-md bg-black/70 px-1.5 py-0.5 text-[10px] font-medium text-white backdrop-blur-sm">{formatDuration(video.duration)}</span>
            <button onClick={handleSave} className="absolute right-2 top-2 flex h-7 w-7 items-center justify-center rounded-full bg-black/40 text-white backdrop-blur-md opacity-0 transition-all group-hover:opacity-100">
              <svg className="h-3 w-3" viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
            </button>
          </div>
          <div className="p-3">
            <div className="flex items-start gap-2.5">
              <Image src={video.userAvatar} alt={video.userName} width={28} height={28} className="rounded-full ring-2 ring-divider" />
              <div className="min-w-0 flex-1">
                <h4 className="line-clamp-2 text-sm font-medium leading-tight text-heading">{video.title}</h4>
                <p className="mt-1 text-[11px] text-muted">{video.userName} · {formatNumber(video.views)} views · {timeAgo(video.createdAt)}</p>
              </div>
            </div>
          </div>
        </div>
      </motion.div>
    );
  }

  if (variant === 'minimal') {
    return (
      <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: index * 0.05 }}>
        <div 
          role="button"
          onClick={() => setPlayingVideo(video)}
          className="group flex cursor-pointer text-left items-center gap-3 rounded-xl p-2 transition-colors hover:bg-surface-hover"
        >
          <div className="relative h-12 w-20 shrink-0 overflow-hidden rounded-lg">
            <Image src={video.thumbnail} alt={video.title} fill className="object-cover" sizes="80px" />
            <span className="absolute bottom-0.5 right-0.5 rounded bg-black/70 px-1 text-[8px] text-white">{formatDuration(video.duration)}</span>
          </div>
          <div className="min-w-0 flex-1">
            <p className="truncate text-sm text-heading">{video.title}</p>
            <p className="text-[11px] text-muted">{formatNumber(video.views)} views</p>
          </div>
        </div>
      </motion.div>
    );
  }

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: index * 0.08, duration: 0.5 }}>
      <div 
        role="button"
        onClick={() => setPlayingVideo(video)}
        className="group block cursor-pointer text-left overflow-hidden rounded-2xl border border-divider bg-card transition-all hover:border-divider-strong hover:bg-card-hover"
      >
        <div className="relative aspect-video overflow-hidden">
          <Image src={video.thumbnail} alt={video.title} fill className="object-cover transition-transform duration-500 group-hover:scale-110" sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw" />
          <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent" />
          <div className="absolute inset-0 flex items-center justify-center opacity-0 transition-opacity duration-300 group-hover:opacity-100">
            <div className="flex h-14 w-14 items-center justify-center rounded-full bg-white/20 backdrop-blur-md"><svg className="ml-1 h-6 w-6 text-white" viewBox="0 0 24 24" fill="currentColor"><polygon points="5,3 19,12 5,21" /></svg></div>
          </div>
          <span className="absolute bottom-3 right-3 rounded-md bg-black/70 px-2 py-0.5 text-xs font-medium text-white backdrop-blur-sm">{formatDuration(video.duration)}</span>
        </div>
        <div className="p-4">
          <div className="flex items-start gap-3">
            <Image src={video.userAvatar} alt={video.userName} width={36} height={36} className="rounded-full ring-2 ring-divider" />
            <div className="min-w-0 flex-1">
              <h4 className="line-clamp-2 text-sm font-semibold text-heading">{video.title}</h4>
              <p className="mt-1 text-xs text-muted">{video.userName}</p>
              <p className="mt-0.5 text-[11px] text-subtle">{formatNumber(video.views)} views · {timeAgo(video.createdAt)}</p>
            </div>
            <button onClick={handleSave} className={cn('mt-1 transition-colors z-10', isSaved ? 'text-violet-500' : 'text-subtle hover:text-muted')}>
              <svg className="h-4 w-4" viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
            </button>
          </div>
        </div>
      </div>
    </motion.div>
  );
}
