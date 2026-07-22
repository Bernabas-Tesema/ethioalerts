"use client";
import { ReactNode } from "react";

export type TableColumn<T> = { key: keyof T | string; label: string; render?: (row: T) => ReactNode };
export default function DataTable<T extends Record<string, unknown>>({ columns, rows, empty = "No records are available." }: { columns: TableColumn<T>[]; rows: T[]; empty?: string }) {
  return <div className="panel overflow-hidden"><div className="overflow-x-auto"><table className="w-full min-w-[680px] text-left text-sm"><thead className="border-b border-[#d7e1e2] bg-[#f6f9f9] text-xs uppercase tracking-wide text-[#667b80]"><tr>{columns.map(c => <th className="px-4 py-3 font-semibold" key={String(c.key)}>{c.label}</th>)}</tr></thead><tbody className="divide-y divide-[#e6eeee]">{rows.map((row, i) => <tr className="hover:bg-[#f8fbfb]" key={String(row.id || i)}>{columns.map(c => <td className="px-4 py-3 text-[#234046]" key={String(c.key)}>{c.render ? c.render(row) : String(row[c.key] ?? "—")}</td>)}</tr>)}</tbody></table></div>{!rows.length && <div className="px-5 py-12 text-center text-sm text-[#667b80]">{empty}<p className="mt-1 text-xs">The API may be unavailable or there are no matching records.</p></div>}</div>;
}
