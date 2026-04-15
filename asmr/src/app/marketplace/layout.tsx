import type { Metadata } from 'next';
import Sidebar from '@/components/layout/sidebar';
import BottomNav from '@/components/layout/bottom-nav';
import VideoPlayerModal from '@/components/video-player-modal';

export const metadata: Metadata = {
  title: 'ASMR Karnataka — Discover Amazing Places & Videos',
  description: 'Explore curated places, trending videos, local crafts, hidden gems, and more across all 31 districts of Karnataka.',
};

export default function MarketplaceLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="flex h-screen bg-page text-body">
      <Sidebar />
      <main className="flex-1 overflow-y-auto pb-20 md:pb-0">
        {children}
      </main>
      <BottomNav />
      <VideoPlayerModal />
    </div>
  );
}
