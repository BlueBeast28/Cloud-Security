export default function StatCard({title,value,icon:Icon}){return <article className="stat card"><div><p>{title}</p><strong>{value}</strong></div>{Icon&&<Icon size={24}/>}</article>}
