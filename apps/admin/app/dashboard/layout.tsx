"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import Sidebar from "@/components/Sidebar";
import { SidebarProvider, useSidebar } from "@/components/SidebarContext";
import { LogOut } from "lucide-react";
import clsx from "clsx";
import { authFetch, isAdminUser } from "@/lib/api";
import { clearTokens, getTokens, getUser } from "@/lib/auth";

function DashboardShell({ children }: { children: React.ReactNode }) {
  const { collapsed } = useSidebar();

  return (
    <div>
      <Sidebar />
      <main
        className={clsx(
          "min-h-screen p-5 pt-20 transition-[margin] duration-200 lg:p-8",
          collapsed ? "lg:ml-[72px]" : "lg:ml-64",
        )}
      >
        <div className="mx-auto max-w-7xl">{children}</div>
      </main>
    </div>
  );
}

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [ready, setReady] = useState(false);

  useEffect(() => {
    const tokens = getTokens();
    const user = getUser<{ roles?: string[] }>();
    if (!tokens?.accessToken || !isAdminUser(user)) {
      clearTokens();
      router.replace("/login");
      return;
    }
    setReady(true);
  }, [router]);

  async function signOut() {
    try {
      await authFetch("/auth/logout", { method: "POST" });
    } catch {
      /* ignore */
    }
    clearTokens();
    router.push("/login");
  }

  if (!ready) {
    return (
      <div className="grid min-h-screen place-items-center text-sm text-[#667b80]">
        Checking authorization…
      </div>
    );
  }

  return (
    <SidebarProvider>
      <DashboardShell>{children}</DashboardShell>
      <button
        onClick={signOut}
        className="fixed bottom-5 right-5 z-20 inline-flex items-center gap-2 rounded-md border border-[#c9d8da] bg-white px-3 py-2 text-xs font-semibold text-[#16434a] shadow-sm hover:bg-[#eef5f5]"
      >
        <LogOut size={15} /> Sign out
      </button>
    </SidebarProvider>
  );
}
