import type { Metadata } from 'next'; import './style.css';
export const metadata: Metadata = { title: 'MarketSphere | Marketplace', description: 'Discover products from independent sellers.' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
