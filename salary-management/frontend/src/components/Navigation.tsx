'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Users, BarChart3 } from 'lucide-react';

export function Navigation() {
  const pathname = usePathname();
  
  const navItems = [
    { href: '/', label: 'Employees', icon: Users },
    { href: '/insights', label: 'Salary Insights', icon: BarChart3 },
  ];

  return (
    <nav style={{
      borderBottom: '1px solid var(--border)',
      background: 'var(--card)',
      padding: '0.75rem 1rem'
    }}>
      <div className="container flex items-center justify-between">
        <Link href="/" style={{ fontSize: '1.25rem', fontWeight: 700 }}>
          Salary Management
        </Link>
        <div className="flex gap-4">
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive = pathname === item.href;
            return (
              <Link
                key={item.href}
                href={item.href}
                className="flex gap-2 items-center"
                style={{
                  color: isActive ? 'var(--primary)' : 'var(--foreground)',
                  fontWeight: isActive ? 600 : 400,
                }}
              >
                <Icon size={18} />
                {item.label}
              </Link>
            );
          })}
        </div>
      </div>
    </nav>
  );
}