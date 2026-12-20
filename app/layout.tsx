import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Tether",
  description:
    "Turn the concepts you didn't know in a coffee chat into ones you can confidently discuss in your next one.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
