import {label} from '../utils/formatters.js';export default function StatusBadge({status}){return <span className={'badge '+String(status).toLowerCase()}>{label(status)}</span>}
