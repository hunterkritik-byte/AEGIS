import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "AEGIS — See the signal. Stay in control.",
  description: "A practical security toolkit for device inspection, evidence-led threat analysis, and safer response workflows.",
  applicationName: "AEGIS",
  openGraph: {
    title: "AEGIS — See the signal. Stay in control.",
    description: "Device inspection, threat analysis, and safer response workflows.",
    type: "website"
  },
  robots: { index: true, follow: true }
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
