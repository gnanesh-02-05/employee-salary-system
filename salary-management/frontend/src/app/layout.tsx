import type { Metadata } from "next";
import "./globals.css";
import Providers from "./providers";
import { Navigation } from "@/components/Navigation";

export const metadata: Metadata = {
  title: "Salary Management System",
  description: "Employee salary management tool for HR managers",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>
        <Providers>
          <Navigation />
          <main style={{ padding: '1rem' }}>
            {children}
          </main>
        </Providers>
      </body>
    </html>
  );
}