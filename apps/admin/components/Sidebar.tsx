"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  BarChart3,
  BellRing,
  ClipboardList,
  FileWarning,
  LayoutDashboard,
  Menu,
  Package,
  PanelLeftClose,
  PanelLeftOpen,
  ScrollText,
  Siren,
  Users,
  X,
} from "lucide-react";
import clsx from "clsx";
import { useSidebar } from "./SidebarContext";

const nav = [
  { href: "/dashboard", label: "Dashboard", icon: LayoutDashboard },
  { href: "/dashboard/alerts", label: "Alerts", icon: BellRing },
  { href: "/dashboard/reports", label: "Reports", icon: FileWarning },
  { href: "/dashboard/users", label: "Users", icon: Users },
  { href: "/dashboard/resources", label: "Resources", icon: Package },
  { href: "/dashboard/sos", label: "SOS", icon: Siren },
  { href: "/dashboard/analytics", label: "Analytics", icon: BarChart3 },
  { href: "/dashboard/audit", label: "Audit", icon: ScrollText },
];

export default function Sidebar() {
  const { collapsed, mobileOpen, setMobileOpen, toggleCollapsed } = useSidebar();
  const pathname = usePathname();

  function isActive(href: string) {
    if (href === "/dashboard") return pathname === href;
    return pathname === href || pathname.startsWith(`${href}/`);
  }

  const menu = (compact: boolean) => (
    <nav className="space-y-1">
      {nav.map(({ href, label, icon: Icon }) => (
        <Link
          onClick={() => setMobileOpen(false)}
          key={href}
          href={href}
          title={label}
          className={clsx(
            "flex items-center rounded-md text-sm font-semibold transition",
            compact ? "justify-center px-2 py-2.5" : "gap-3 px-3 py-2.5",
            isActive(href)
              ? "bg-[#146f70] text-white"
              : "text-[#bfd5d6] hover:bg-[#134e53] hover:text-white",
          )}
        >
          <Icon size={18} className="shrink-0" />
          {!compact && <span>{label}</span>}
        </Link>
      ))}
    </nav>
  );

  return (
    <>
      <button
        onClick={() => setMobileOpen(true)}
        className="fixed left-4 top-4 z-30 rounded-md bg-[#073d43] p-2 text-white lg:hidden"
        aria-label="Open navigation"
      >
        <Menu size={21} />
      </button>

      <aside
        className={clsx(
          "fixed inset-y-0 left-0 z-40 hidden bg-[#073d43] p-4 transition-all duration-200 lg:flex lg:flex-col",
          collapsed ? "w-[72px]" : "w-64",
        )}
      >
        <div className={clsx("mb-6 flex items-center text-white", collapsed ? "justify-center" : "gap-3")}>
          {!collapsed && (
            <div className="min-w-0 flex-1">
              <p className="font-bold">EthioAlert</p>
              <p className="text-xs text-[#9fc0c2]">Operations Console</p>
            </div>
          )}
          <button
            type="button"
            onClick={toggleCollapsed}
            className="rounded-md p-2 text-[#bfd5d6] hover:bg-[#134e53] hover:text-white"
            aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
            title={collapsed ? "Expand menu" : "Collapse menu"}
          >
            {collapsed ? <PanelLeftOpen size={18} /> : <PanelLeftClose size={18} />}
          </button>
        </div>
        {collapsed && (
          <button
            type="button"
            onClick={toggleCollapsed}
            className="mb-4 grid place-items-center rounded-md bg-[#146f70] p-2.5 text-white"
            aria-label="Expand sidebar"
            title="Expand menu"
          >
            <Menu size={18} />
          </button>
        )}
        {menu(collapsed)}
        {!collapsed && (
          <div className="mt-auto border-t border-[#1a5b60] pt-4 text-xs text-[#9fc0c2]">
            Emergency coordination system
          </div>
        )}
      </aside>

      {mobileOpen && (
        <>
          <button
            onClick={() => setMobileOpen(false)}
            className="fixed inset-0 z-30 bg-black/40 lg:hidden"
            aria-label="Close navigation"
          />
          <aside className="fixed inset-y-0 left-0 z-40 w-64 bg-[#073d43] p-5 lg:hidden">
            <button onClick={() => setMobileOpen(false)} className="absolute right-4 top-4 text-white" aria-label="Close">
              <X />
            </button>
            <div className="mb-9 flex items-center gap-3 text-white">
              <ClipboardList size={22} />
              <span className="text-lg font-bold">EthioAlert</span>
            </div>
            {menu(false)}
          </aside>
        </>
      )}
    </>
  );
}
