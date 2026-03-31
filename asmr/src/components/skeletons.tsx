'use client';
import { cn } from '@/lib/utils';

function Shimmer({ className }: { className?: string }) {
  return <div className={cn('animate-pulse rounded-xl bg-surface', className)} style={{ animation: 'shimmer 1.5s ease-in-out infinite' }} />;
}

export function PlaceCardSkeleton() {
  return (<div className="overflow-hidden rounded-2xl border border-divider bg-card"><Shimmer className="aspect-[4/3] rounded-none" /><div className="p-4 space-y-3"><Shimmer className="h-4 w-3/4" /><Shimmer className="h-3 w-1/2" /><Shimmer className="h-3 w-full" /><div className="flex gap-2 pt-1"><Shimmer className="h-3 w-16" /><Shimmer className="h-3 w-16" /><Shimmer className="h-3 w-16" /></div></div></div>);
}

export function VideoCardSkeleton({ horizontal = false }: { horizontal?: boolean }) {
  if (horizontal) return (<div className="w-[280px] shrink-0 overflow-hidden rounded-2xl border border-divider bg-card"><Shimmer className="aspect-video rounded-none" /><div className="p-3 flex gap-2.5"><Shimmer className="h-7 w-7 shrink-0 rounded-full" /><div className="flex-1 space-y-2"><Shimmer className="h-3 w-full" /><Shimmer className="h-3 w-2/3" /></div></div></div>);
  return (<div className="overflow-hidden rounded-2xl border border-divider bg-card"><Shimmer className="aspect-video rounded-none" /><div className="p-4 flex gap-3"><Shimmer className="h-9 w-9 shrink-0 rounded-full" /><div className="flex-1 space-y-2"><Shimmer className="h-4 w-full" /><Shimmer className="h-3 w-1/2" /><Shimmer className="h-3 w-2/3" /></div></div></div>);
}

export function CollectionCardSkeleton() {
  return <div className="overflow-hidden rounded-2xl border border-divider bg-card"><Shimmer className="aspect-[16/10] rounded-none" /></div>;
}

export function CategoryCardSkeleton() {
  return <div className="rounded-2xl border border-divider bg-card p-5 space-y-3"><Shimmer className="h-8 w-8 rounded-lg" /><Shimmer className="h-4 w-2/3" /><Shimmer className="h-3 w-full" /><Shimmer className="h-3 w-1/3" /></div>;
}

export function FeaturedSkeleton() {
  return <div className="h-[400px] md:h-[480px] w-full overflow-hidden rounded-3xl"><Shimmer className="h-full w-full rounded-3xl" /></div>;
}
