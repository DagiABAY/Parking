import { keyframes } from '@emotion/react';
import { Box } from '@mui/material';

// The barrier arm rests down, then lifts to horizontal-up once on mount -
// a small piece of storytelling: signing in opens the gate. Respects
// prefers-reduced-motion via the global override in theme.js.
const lift = keyframes`
  0%   { transform: rotate(0deg); }
  100% { transform: rotate(-78deg); }
`;

export default function BoomGateIllustration() {
  return (
    <Box
      component="svg"
      viewBox="0 0 360 280"
      sx={{ width: '100%', maxWidth: 320, height: 'auto', display: 'block' }}
      role="img"
      aria-label="Illustration of a parking boom gate lifting"
    >
      {/* ground line */}
      <line x1="20" y1="240" x2="340" y2="240" stroke="rgba(255,255,255,0.12)" strokeWidth="2" />

      {/* post */}
      <rect x="46" y="90" width="20" height="150" rx="4" fill="#1B2740" />
      <rect x="46" y="90" width="20" height="150" rx="4" fill="none" stroke="rgba(255,255,255,0.08)" />

      {/* control box */}
      <rect x="30" y="150" width="52" height="60" rx="6" fill="#16213A" stroke="rgba(255,255,255,0.08)" />
      <circle cx="56" cy="172" r="5" fill="#1E9E6B" />
      <rect x="42" y="186" width="28" height="4" rx="2" fill="rgba(255,255,255,0.15)" />
      <rect x="42" y="194" width="20" height="4" rx="2" fill="rgba(255,255,255,0.15)" />

      {/* barrier arm, pivoting around (56,102) */}
      <g style={{ transformOrigin: '56px 102px', animation: `${lift} 1.1s cubic-bezier(0.22, 1, 0.36, 1) 0.4s forwards` }}>
        <rect x="56" y="96" width="230" height="12" rx="6" fill="#F2A93C" />
        {/* stripes */}
        {[0, 1, 2, 3, 4, 5, 6].map((i) => (
          <rect key={i} x={70 + i * 32} y="96" width="14" height="12" fill="#111827" opacity="0.85" />
        ))}
        <circle cx="286" cy="102" r="7" fill="#F2A93C" />
      </g>

      {/* parked car silhouette, right side */}
      <g opacity="0.9">
        <rect x="230" y="205" width="90" height="32" rx="10" fill="#2451B0" />
        <rect x="248" y="188" width="54" height="24" rx="8" fill="#2451B0" />
        <circle cx="252" cy="238" r="10" fill="#0B1220" stroke="rgba(255,255,255,0.2)" />
        <circle cx="300" cy="238" r="10" fill="#0B1220" stroke="rgba(255,255,255,0.2)" />
      </g>
    </Box>
  );
}
