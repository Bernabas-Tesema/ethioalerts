export default function PageHeader({ title, description, action }: { title: string; description: string; action?: React.ReactNode }) {
  return <header className="mb-6 flex flex-wrap items-end justify-between gap-4"><div><p className="eyebrow">EthioAlert operations</p><h1 className="mt-1 text-2xl font-bold tracking-tight">{title}</h1><p className="mt-1 text-sm text-[#667b80]">{description}</p></div>{action}</header>;
}
