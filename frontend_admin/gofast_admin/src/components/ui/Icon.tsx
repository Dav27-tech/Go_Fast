import type { ReactNode } from 'react'

export type IconName = 'grid' | 'users' | 'steering' | 'car' | 'route' | 'wallet' | 'chart' | 'settings' | 'bell' | 'search' | 'menu' | 'logout'

const paths: Record<IconName, ReactNode> = {
  grid: <><rect x="3" y="3" width="7" height="7" rx="1" /><rect x="14" y="3" width="7" height="7" rx="1" /><rect x="3" y="14" width="7" height="7" rx="1" /><rect x="14" y="14" width="7" height="7" rx="1" /></>,
  users: <><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" /><circle cx="9" cy="7" r="4" /><path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75" /></>,
  steering: <><circle cx="12" cy="12" r="9" /><circle cx="12" cy="12" r="2" /><path d="M12 10V3M10.2 13.2 4.8 17M13.8 13.2l5.4 3.8" /></>,
  car: <><path d="M5 17H3v-5l2-5h14l2 5v5h-2M5 17v2M19 17v2M5 12h14" /><circle cx="7" cy="14" r="1" /><circle cx="17" cy="14" r="1" /></>,
  route: <><circle cx="6" cy="19" r="2" /><circle cx="18" cy="5" r="2" /><path d="M8 19h3a3 3 0 0 0 3-3V8a3 3 0 0 1 3-3h-1" /></>,
  wallet: <><path d="M3 6h16a2 2 0 0 1 2 2v10H5a2 2 0 0 1-2-2V6ZM3 6V5a2 2 0 0 1 2-2h12v3M16 11h5v4h-5a2 2 0 0 1 0-4Z" /></>,
  chart: <><path d="M3 3v18h18M7 16l4-5 3 3 5-7" /></>,
  settings: <><circle cx="12" cy="12" r="3" /><path d="M19.4 15a2 2 0 0 0 .33 2.2l.06.06-1.42 1.42-.06-.06a2 2 0 0 0-2.2-.33 2 2 0 0 0-1.1 1.81V20h-2v-.08a2 2 0 0 0-1.1-1.81 2 2 0 0 0-2.2.33l-.06.06-1.42-1.42.06-.06a2 2 0 0 0 .33-2.2A2 2 0 0 0 7 13.7H6.8v-2H7a2 2 0 0 0 1.81-1.1 2 2 0 0 0-.33-2.2l-.06-.06L9.84 6.9l.06.06a2 2 0 0 0 2.2.33A2 2 0 0 0 13.2 5.5V5.3h2v.2a2 2 0 0 0 1.1 1.79 2 2 0 0 0 2.2-.33l.06-.06 1.42 1.42-.06.06a2 2 0 0 0-.33 2.2A2 2 0 0 0 21.4 11.7h.2v2h-.2A2 2 0 0 0 19.4 15Z" /></>,
  bell: <><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4" /></>,
  search: <><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></>,
  menu: <path d="M4 6h16M4 12h16M4 18h16" />,
  logout: <><path d="M10 17l5-5-5-5M15 12H3M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" /></>,
}

export function Icon({ name, size = 20 }: { name: IconName; size?: number }) {
  return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{paths[name]}</svg>
}
