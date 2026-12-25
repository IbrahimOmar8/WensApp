import type { Adherence } from '../api/types';

interface Props {
  days: Adherence['days'];
  labels: { taken: string; skipped: string; missed: string; title: string };
}

const COLORS = { taken: '#2e9e4f', skipped: '#9aa5b1', missed: '#d64545' };

/** Stacked bars, one per day: taken at the bottom, then skipped, then missed. Plain SVG, so it prints. */
export function AdherenceChart({ days, labels }: Props) {
  if (days.length === 0) return null;
  const width = 640, height = 220, left = 32, bottom = 28, top = 12;
  const max = Math.max(1, ...days.map(d => d.counts.taken + d.counts.skipped + d.counts.missed));
  const plotH = height - top - bottom;
  const slot = (width - left) / days.length;
  const barW = Math.min(36, slot * 0.6);
  const y = (n: number) => (n / max) * plotH;
  const ticks = Array.from({ length: max + 1 }, (_, i) => i).filter(i => max <= 6 || i % Math.ceil(max / 6) === 0);

  return (
    <figure className="chart">
      <svg viewBox={`0 0 ${width} ${height}`} role="img" aria-label={labels.title}>
        {ticks.map(t => (
          <g key={t}>
            <line x1={left} x2={width} y1={height - bottom - y(t)} y2={height - bottom - y(t)} stroke="#e1e6ec" />
            <text x={left - 6} y={height - bottom - y(t) + 4} textAnchor="end" fontSize="11" fill="#55616e">{t}</text>
          </g>
        ))}
        {days.map((d, i) => {
          const x = left + i * slot + (slot - barW) / 2;
          let base = height - bottom;
          const seg = (key: 'taken' | 'skipped' | 'missed') => {
            const h = y(d.counts[key]);
            base -= h;
            return h > 0 ? <rect key={key} data-testid={`bar-${d.date}-${key}`} x={x} y={base} width={barW} height={h} fill={COLORS[key]} /> : null;
          };
          return (
            <g key={d.date}>
              {seg('taken')}{seg('skipped')}{seg('missed')}
              <text x={x + barW / 2} y={height - 10} textAnchor="middle" fontSize="11" fill="#55616e">{d.date.slice(5)}</text>
            </g>
          );
        })}
      </svg>
      <figcaption className="legend">
        {(['taken', 'skipped', 'missed'] as const).map(k => (
          <span key={k}><i style={{ background: COLORS[k] }} /> {labels[k]}</span>
        ))}
      </figcaption>
    </figure>
  );
}
