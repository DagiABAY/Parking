import { Box, Typography } from '@mui/material';
import { tokens } from '../../theme/theme';

const SIZE = 168;
const STROKE = 14;
const RADIUS = (SIZE - STROKE) / 2;
const CIRCUMFERENCE = 2 * Math.PI * RADIUS;

function colorForPercentage(pct) {
  if (pct >= 90) return tokens.danger;
  if (pct >= 70) return tokens.barrierAmber;
  return tokens.signalBlue;
}

/**
 * Ring progress indicator for lot occupancy. Continues the "physical
 * parking hardware" visual language started on the login screen (the
 * boom-gate stripe color reappears here as the mid-occupancy state).
 */
export default function OccupancyGauge({ percentage = 0 }) {
  const clamped = Math.min(100, Math.max(0, percentage));
  const offset = CIRCUMFERENCE - (clamped / 100) * CIRCUMFERENCE;
  const color = colorForPercentage(clamped);

  return (
    <Box sx={{ position: 'relative', width: SIZE, height: SIZE, mx: 'auto' }}>
      <Box
        component="svg"
        width={SIZE}
        height={SIZE}
        sx={{ transform: 'rotate(-90deg)' }}
      >
        <circle
          cx={SIZE / 2}
          cy={SIZE / 2}
          r={RADIUS}
          fill="none"
          stroke={tokens.divider}
          strokeWidth={STROKE}
        />
        <circle
          cx={SIZE / 2}
          cy={SIZE / 2}
          r={RADIUS}
          fill="none"
          stroke={color}
          strokeWidth={STROKE}
          strokeLinecap="round"
          strokeDasharray={CIRCUMFERENCE}
          strokeDashoffset={offset}
          style={{ transition: 'stroke-dashoffset 0.8s cubic-bezier(0.22, 1, 0.36, 1), stroke 0.3s ease' }}
        />
      </Box>

      <Box
        sx={{
          position: 'absolute',
          inset: 0,
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <Typography variant="h4" sx={{ fontSize: '1.8rem', lineHeight: 1 }}>
          {clamped}%
        </Typography>
        <Typography variant="caption" color="text.secondary" sx={{ mt: 0.5 }}>
          occupied
        </Typography>
      </Box>
    </Box>
  );
}
