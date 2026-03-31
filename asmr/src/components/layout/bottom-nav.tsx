'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion } from 'framer-motion';
import { cn } from '@/lib/utils';

const navItems = [
  { href: '/marketplace', label: 'Explore', icon: ExploreIcon },
  { href: '/marketplace/search', label: 'Search', icon: SearchIcon },
  { href: '/marketplace/saved', label: 'Saved', icon: SavedIcon },
  { href: '/marketplace/map', label: 'Map', icon: MapIcon },
];

export default function BottomNav() {
  const pathname = usePathname();

  return (
    <nav className="fixed bottom-0 left-0 right-0 z-50 md:hidden">
      <div className="mx-3 mb-3">
        <div className="flex items-center justify-around rounded-2xl border border-divider bg-nav-bg px-2 py-2 shadow-2xl backdrop-blur-xl">
          {navItems.map((item) => {
            const isActive = pathname === item.href ||
              (item.href !== '/marketplace' && pathname.startsWith(item.href));
            const isHome = item.href === '/marketplace' && pathname === '/marketplace';
            const active = isActive || isHome;

            return (
              <Link
                key={item.href}
                href={item.href}
                className="relative flex flex-col items-center px-3 py-1.5"
              >
                {active && (
                  <motion.div
                    layoutId="bottomNavIndicator"
                    className="absolute inset-0 rounded-xl bg-violet-600/15"
                    transition={{ type: 'spring', stiffness: 400, damping: 30 }}
                  />
                )}
                <item.icon
                  className={cn(
                    'relative z-10 h-5 w-5 transition-colors',
                    active ? 'text-violet-600 dark:text-violet-400' : 'text-muted'
                  )}
                />
                <span
                  className={cn(
                    'relative z-10 mt-0.5 text-[10px] font-medium transition-colors',
                    active ? 'text-violet-600 dark:text-violet-400' : 'text-muted'
                  )}
                >
                  {item.label}
                </span>
              </Link>
            );
          })}
        </div>
      </div>
    </nav>
  );
}

function ExploreIcon({ className }: { className?: string }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.8}>
      <path d="M3 9l9-7 9 7v11a2 2 0 01-2 2H5a2 2 0 01-2-2z" />
      <polyline points="9,22 9,12 15,12 15,22" />
    </svg>
  );
}

function SearchIcon({ className }: { className?: string }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.8}>
      <circle cx="11" cy="11" r="8" />
      <path d="M21 21l-4.35-4.35" />
    </svg>
  );
}

function SavedIcon({ className }: { className?: string }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.8}>
      <path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" />
    </svg>
  );
}

function MapIcon({ className }: { className?: string }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.8}>
      <polygon points="1,6 1,22 8,18 16,22 23,18 23,2 16,6 8,2" />
      <line x1="8" y1="2" x2="8" y2="18" />
      <line x1="16" y1="6" x2="16" y2="22" />
    </svg>
  );
}
