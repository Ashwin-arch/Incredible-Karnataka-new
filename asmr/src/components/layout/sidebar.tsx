'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion } from 'framer-motion';
import { useAppStore } from '@/store';
import { cn } from '@/lib/utils';

const sidebarLinks = [
  { href: '/marketplace', label: 'Explore', icon: '🏠' },
  { href: '/marketplace/search', label: 'Search', icon: '🔍' },
  { href: '/marketplace/category/food', label: 'Food', icon: '🍛' },
  { href: '/marketplace/category/stay', label: 'Stay', icon: '🏡' },
  { href: '/marketplace/category/shops', label: 'Crafts', icon: '🛍️' },
  { href: '/marketplace/category/hidden-gems', label: 'Hidden Gems', icon: '💎' },
  { href: '/marketplace/saved', label: 'Saved', icon: '💾' },
  { href: '/marketplace/map', label: 'Map View', icon: '🗺️' },
];

export default function Sidebar() {
  const pathname = usePathname();
  const isDarkMode = useAppStore((s) => s.isDarkMode);
  const toggleDarkMode = useAppStore((s) => s.toggleDarkMode);

  return (
    <aside className="hidden md:flex md:w-64 lg:w-72 flex-col border-r border-divider bg-sidebar-bg backdrop-blur-xl">
      {/* Logo */}
      <div className="flex items-center gap-3 px-6 py-6">
        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-violet-600 to-fuchsia-600 text-lg font-bold text-white shadow-lg shadow-violet-500/25">
          A
        </div>
        <div>
          <h1 className="text-lg font-bold tracking-tight text-heading">ASMR</h1>
          <p className="text-[10px] font-medium uppercase tracking-widest text-subtle">
            Karnataka
          </p>
        </div>
      </div>

      {/* Navigation */}
      <nav className="flex-1 space-y-1 px-3 py-4">
        {sidebarLinks.map((link) => {
          const isActive = pathname === link.href ||
            (link.href !== '/marketplace' && pathname.startsWith(link.href));
          const isHome = link.href === '/marketplace' && pathname === '/marketplace';
          const active = isActive || isHome;

          return (
            <Link
              key={link.href}
              href={link.href}
              className={cn(
                'relative flex items-center gap-3 rounded-xl px-4 py-2.5 text-sm font-medium transition-all',
                active
                  ? 'text-heading'
                  : 'text-muted hover:bg-surface-hover hover:text-heading'
              )}
            >
              {active && (
                <motion.div
                  layoutId="sidebarIndicator"
                  className="absolute inset-0 rounded-xl bg-violet-600/10 border border-violet-500/20"
                  transition={{ type: 'spring', stiffness: 350, damping: 30 }}
                />
              )}
              <span className="relative z-10 text-base">{link.icon}</span>
              <span className="relative z-10">{link.label}</span>
            </Link>
          );
        })}
      </nav>

      {/* Dark mode toggle */}
      <div className="border-t border-divider px-4 py-4">
        <button
          onClick={toggleDarkMode}
          className="flex w-full items-center gap-3 rounded-xl px-4 py-2.5 text-sm font-medium text-muted transition-colors hover:bg-surface-hover hover:text-heading"
        >
          <span className="text-base">{isDarkMode ? '☀️' : '🌙'}</span>
          <span>{isDarkMode ? 'Light Mode' : 'Dark Mode'}</span>
        </button>
      </div>
    </aside>
  );
}
